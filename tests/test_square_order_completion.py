import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

from src.clients.square import payments
from src.pipelines.source_to_square import complete_order, sync_orders


class SquareOrderCompletionTests(unittest.TestCase):
    def setUp(self):
        network_guard = patch(
            "requests.sessions.Session.request",
            side_effect=AssertionError("Tests must not contact external APIs"),
        )
        network_guard.start()
        self.addCleanup(network_guard.stop)
        self.money = {"amount": 7150, "currency": "CAD"}
        self.order = {
            "id": "square-order",
            "reference_id": "CCF-000002",
            "location_id": "location",
            "state": "OPEN",
            "total_money": self.money,
            "net_amount_due_money": self.money,
            "line_items": [{"uid": "line", "catalog_object_id": "variation"}],
        }
        self.completed_order = {
            **self.order,
            "state": "COMPLETED",
            "net_amount_due_money": {"amount": 0, "currency": "CAD"},
        }
        self.payment = {
            "id": "payment",
            "order_id": self.order["id"],
            "location_id": self.order["location_id"],
            "amount_money": self.money,
            "total_money": self.money,
            "status": "APPROVED",
            "source_type": "EXTERNAL",
            "external_details": {"type": "OTHER", "source": "Lovable POS simulated cash"},
        }

    @patch.object(complete_order, "approve_external_payment")
    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "list_order_payments")
    def test_completed_order_skips_payment_operations(self, list_payments, pay, approve):
        complete_order.complete_cash_order(self.completed_order)
        list_payments.assert_not_called()
        pay.assert_not_called()
        approve.assert_not_called()

    @patch.object(complete_order, "retrieve_order")
    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "approve_external_payment")
    @patch.object(complete_order, "list_order_payments")
    def test_resume_after_create_timeout(self, list_payments, approve, pay, retrieve):
        list_payments.side_effect = [[], [self.payment]]
        approve.side_effect = TimeoutError
        retrieve.return_value = self.completed_order

        with self.assertRaises(TimeoutError):
            complete_order.complete_cash_order(self.order)
        pay.assert_not_called()

        complete_order.complete_cash_order(self.order)
        approve.assert_called_once_with(self.order, "ccf-ext-square-order-v1", "CASH")
        pay.assert_called_once_with("square-order", "payment", "ccf-pay-square-order-v1")
        retrieve.assert_called_once_with("square-order")

    @patch.object(complete_order, "retrieve_order")
    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "approve_external_payment")
    @patch.object(complete_order, "list_order_payments", return_value=[])
    def test_new_payment_requires_completed_order_on_retrieval(
        self, list_payments, approve, pay, retrieve
    ):
        approve.return_value = self.payment
        retrieve.return_value = self.order
        with self.assertRaisesRegex(RuntimeError, "완료 상태"):
            complete_order.complete_cash_order(self.order)
        list_payments.assert_called_once_with(self.order)
        pay.assert_called_once_with("square-order", "payment", "ccf-pay-square-order-v1")

    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "approve_external_payment")
    @patch.object(complete_order, "list_order_payments")
    def test_wrong_amount_blocks_payment(self, list_payments, approve, pay):
        list_payments.return_value = [{**self.payment, "amount_money": {"amount": 7151, "currency": "CAD"}}]
        with self.assertRaisesRegex(ValueError, "금액 연결"):
            complete_order.complete_cash_order(self.order)
        approve.assert_not_called()
        pay.assert_not_called()

    @patch.object(complete_order, "retrieve_order")
    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "list_order_payments", return_value=[])
    @patch.object(payments, "sandbox_request")
    def test_each_method_uses_external_payment_and_square_total(
        self, request, list_payments, pay, retrieve
    ):
        methods = (
            ("CASH", "OTHER", "Lovable POS simulated cash"),
            ("DEBIT_CARD", "CARD", "Lovable POS simulated debit card"),
            ("CREDIT_CARD", "CARD", "Lovable POS simulated credit card"),
        )
        for method, external_type, source in methods:
            with self.subTest(method=method):
                request.reset_mock()
                pay.reset_mock()
                details = {"type": external_type, "source": source}
                request.return_value = {"payment": {**self.payment, "external_details": details}}
                retrieve.return_value = self.completed_order

                complete_order.complete_order(self.order, method)
                complete_order.complete_order(self.completed_order, method)

                request.assert_called_once_with("POST", "/payments", json={
                    "source_id": "EXTERNAL",
                    "idempotency_key": "ccf-ext-square-order-v1",
                    "order_id": self.order["id"],
                    "location_id": self.order["location_id"],
                    "amount_money": self.money,
                    "autocomplete": False,
                    "external_details": details,
                })
                pay.assert_called_once_with("square-order", "payment", "ccf-pay-square-order-v1")

    @patch.object(complete_order, "retrieve_order")
    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "approve_external_payment")
    @patch.object(complete_order, "list_order_payments")
    def test_retry_after_pay_failure_reuses_approved_payment(
        self, list_payments, approve, pay, retrieve
    ):
        payment = {
            **self.payment,
            "external_details": {"type": "CARD", "source": "Lovable POS simulated debit card"},
        }
        approve.return_value = payment
        list_payments.side_effect = [[], [payment]]
        pay.side_effect = [TimeoutError, None]
        retrieve.return_value = self.completed_order

        with self.assertRaises(TimeoutError):
            complete_order.complete_order(self.order, "DEBIT_CARD")
        retrieve.assert_not_called()

        complete_order.complete_order(self.order, "DEBIT_CARD")
        approve.assert_called_once_with(self.order, "ccf-ext-square-order-v1", "DEBIT_CARD")
        self.assertEqual(pay.call_count, 2)
        self.assertEqual(pay.call_args_list[0], pay.call_args_list[1])
        retrieve.assert_called_once_with("square-order")

    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "approve_external_payment")
    @patch.object(complete_order, "list_order_payments")
    def test_unexpected_order_state_blocks_payment_lookup(self, list_payments, approve, pay):
        with self.assertRaises(ValueError):
            complete_order.complete_order({**self.order, "state": "CANCELED"}, "CASH")
        list_payments.assert_not_called()
        approve.assert_not_called()
        pay.assert_not_called()

    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "approve_external_payment")
    @patch.object(complete_order, "list_order_payments")
    def test_unexpected_payments_block_writes(self, list_payments, approve, pay):
        for existing_payments in (
            [{**self.payment, "status": "COMPLETED"}],
            [{**self.payment, "source_type": "CARD"}],
            [{**self.payment, "external_details": {"type": "CARD", "source": "other"}}],
            [self.payment, self.payment],
        ):
            with self.subTest(existing_payments=existing_payments):
                list_payments.return_value = existing_payments
                with self.assertRaises(ValueError):
                    complete_order.complete_order(self.order, "CASH")
        approve.assert_not_called()
        pay.assert_not_called()

    @patch.object(complete_order, "retrieve_order")
    @patch.object(complete_order, "pay_order")
    @patch.object(complete_order, "list_order_payments")
    def test_post_payment_verification_rejects_changed_order(self, list_payments, pay, retrieve):
        list_payments.return_value = [self.payment]
        for changed_field, changed_value in (
            ("id", "different-order"),
            ("customer_id", "different-customer"),
            ("line_items", []),
            ("total_money", {"amount": 7151, "currency": "CAD"}),
        ):
            with self.subTest(field=changed_field):
                retrieve.return_value = {**self.completed_order, changed_field: changed_value}
                with self.assertRaisesRegex(ValueError, "변경되었습니다"):
                    complete_order.complete_order(self.order, "CASH")

    def test_sync_retrieves_existing_successful_cash_order(self):
        import pandas as pd

        line = {
            "uid": "line",
            "catalog_object_id": "variation",
            "quantity": "1",
            "base_price_money": self.money,
        }
        completed_order = {
            **self.completed_order,
            "total_tax_money": {"amount": 0, "currency": "CAD"},
            "line_items": [line],
        }
        frames = [
            pd.DataFrame([{
                "order_id": "CCF-000002", "channel": "RETAIL",
                "order_status": "COMPLETED", "payment_method": "CASH",
                "square_sync_status": "SUCCESS", "square_order_id": "square-order",
                "square_location_id": "location", "store_id": "store",
                "customer_id": "", "tax_amount": "0", "total_amount": "71.50",
            }]),
            pd.DataFrame([{
                "id": "line", "order_id": "CCF-000002", "sku": "SKU-1",
                "square_line_item_uid": "line", "square_catalog_object_id": "variation",
            }]),
            pd.DataFrame([{"store_id": "store", "square_location_id": "location"}]),
            pd.DataFrame(),
            pd.DataFrame([{"sku": "SKU-1", "square_catalog_object_id": "variation"}]),
        ]

        with TemporaryDirectory() as directory:
            root = Path(directory)
            with (
                patch.object(sync_orders, "get_online_source_dir", return_value=root),
                patch.object(sync_orders, "PROCESSED_DATA_DIR", root / "processed"),
                patch.object(sync_orders, "read_csv", side_effect=frames),
                patch.object(sync_orders, "transform_order", return_value={
                    "order": {"location_id": "location", "line_items": [line]},
                }),
                patch.object(sync_orders, "retrieve_order", return_value=completed_order) as retrieve,
                patch.object(sync_orders, "create_order") as create,
                patch.object(sync_orders, "save_csv") as save,
                patch.object(complete_order, "list_order_payments") as list_payments,
            ):
                sync_orders.run_order_pipeline()

        retrieve.assert_called_once_with("square-order")
        create.assert_not_called()
        save.assert_not_called()
        list_payments.assert_not_called()

    def test_existing_card_pipeline_inspects_completes_and_retries_without_csv_changes(self):
        line = {
            "uid": "line",
            "catalog_object_id": "variation",
            "quantity": "1",
            "base_price_money": self.money,
        }
        order = {
            **self.order,
            "total_tax_money": {"amount": 0, "currency": "CAD"},
            "line_items": [line],
        }
        completed_order = {
            **order,
            "state": "COMPLETED",
            "net_amount_due_money": {"amount": 0, "currency": "CAD"},
        }
        payment = {
            **self.payment,
            "external_details": {"type": "CARD", "source": "Lovable POS simulated credit card"},
        }
        # CSV tax and total are one cent higher than Square.
        csv_contents = {
            "orders_export.csv": (
                "order_id;channel;order_status;payment_method;store_id;customer_id;"
                "square_order_id;square_location_id;square_sync_status;discount_type;"
                "discount_amount;shipping_amount;subtotal;tax_rate;tax_amount;total_amount\n"
                "CCF-000002;RETAIL;COMPLETED;CREDIT_CARD;store;;square-order;"
                "location;SUCCESS;NONE;0;0;71.50;0.0001;0.01;71.51\n"
            ),
            "order_items_export.csv": (
                "id;order_id;store_id;sku;quantity;unit_price;line_total;discount_amount;"
                "square_line_item_uid;square_catalog_object_id\n"
                "line;CCF-000002;store;SKU-1;1;71.50;71.50;0;line;variation\n"
            ),
            "stores_export.csv": "store_id;square_location_id\nstore;location\n",
            "customers_export.csv": "id;square_customer_id\n",
            "products_export.csv": "sku;square_catalog_object_id\nSKU-1;variation\n",
        }
        with TemporaryDirectory() as directory:
            root = Path(directory)
            for filename, contents in csv_contents.items():
                (root / filename).write_bytes(contents.encode("utf-8"))

            with (
                patch.object(sync_orders, "get_online_source_dir", return_value=root),
                patch.object(sync_orders, "PROCESSED_DATA_DIR", root / "processed"),
                patch.object(sync_orders, "create_order") as create,
                patch.object(sync_orders, "retrieve_order", side_effect=[order, order, order, completed_order]),
                patch.object(complete_order, "retrieve_order", return_value=completed_order),
                patch.object(complete_order, "list_order_payments", return_value=[]),
                patch.object(complete_order, "approve_external_payment", return_value=payment) as approve,
                patch.object(complete_order, "pay_order") as pay,
            ):
                with self.assertRaisesRegex(ValueError, "매핑이 없는"):
                    sync_orders.run_order_pipeline("complete", ("unknown-source-order",))

                with self.assertLogs(sync_orders.LOGGER, level="INFO") as logs:
                    sync_orders.run_order_pipeline("inspect")
                self.assertTrue(any("state=OPEN payment_state=PAYMENT_REQUIRED" in line for line in logs.output))
                approve.assert_not_called()
                pay.assert_not_called()

                order_ids = ("CCF-000002",)
                sync_orders.run_order_pipeline("complete", order_ids)
                sync_orders.run_order_pipeline("complete", order_ids)
                approve.assert_called_once_with(order, "ccf-ext-square-order-v1", "CREDIT_CARD")
                pay.assert_called_once_with("square-order", "payment", "ccf-pay-square-order-v1")
                create.assert_not_called()

            self.assertEqual({path.name for path in root.iterdir()}, set(csv_contents))
            for filename, contents in csv_contents.items():
                self.assertEqual((root / filename).read_bytes(), contents.encode("utf-8"))
