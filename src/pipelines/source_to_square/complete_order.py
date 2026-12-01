"""Complete one verified Lovable POS order in Square Sandbox."""

from hashlib import sha256

from src.clients.square.orders import pay_order, retrieve_order
from src.clients.square.payments import (
    EXTERNAL_PAYMENT_DETAILS,
    approve_external_payment,
    list_order_payments,
)


def payment_key(operation, order_id):
    key = f"ccf-{operation}-{order_id}-v1"
    if len(key) <= 45:
        return key
    order_digest = sha256(order_id.encode("utf-8")).hexdigest()[:30]
    return f"ccf-{operation}-{order_digest}-v1"


def require_completed_order(order):
    if (
        order["state"] != "COMPLETED"
        or order.get("net_amount_due_money") != {"amount": 0, "currency": "CAD"}
    ):
        raise RuntimeError("Square 주문 완료 상태와 잔액을 확인할 수 없습니다.")


def validate_payment_method(payment_method):
    if payment_method not in EXTERNAL_PAYMENT_DETAILS:
        raise ValueError(f"지원하지 않는 결제 방식입니다: {payment_method}")


def validate_order_for_completion(order):
    """Verify the Square state and balance before any payment operation."""
    if order["state"] == "COMPLETED":
        require_completed_order(order)
        return

    if order["state"] != "OPEN" or order.get("fulfillments"):
        raise ValueError("Fulfillment가 없는 OPEN 주문만 완료 처리할 수 있습니다.")

    total = order["total_money"]
    if (
        total["currency"] != "CAD"
        or type(total["amount"]) is not int
        or total["amount"] <= 0
        or order.get("net_amount_due_money") != total
        or order.get("tenders")
    ):
        raise ValueError("주문에 기존 수납이 있거나 미결제 CAD 잔액이 총액과 다릅니다.")


def validate_approved_payment(payment, order, payment_method):
    details = payment.get("external_details") or {}
    expected_details = EXTERNAL_PAYMENT_DETAILS[payment_method]
    total = order["total_money"]
    if (
        payment.get("status") != "APPROVED"
        or payment.get("source_type") != "EXTERNAL"
        or any(details.get(field) != value for field, value in expected_details.items())
        or payment.get("order_id") != order["id"]
        or payment.get("location_id") != order["location_id"]
        or payment.get("amount_money") != total
        or payment.get("total_money") != total
        or not payment.get("id")
    ):
        raise ValueError("기존 외부 결제의 상태 또는 주문·금액 연결을 확인해주세요.")


def find_approved_payment(order, payment_method):
    payments = list_order_payments(order)
    if len(payments) > 1:
        raise ValueError("기존 결제가 여러 건입니다. Square에서 먼저 확인해주세요.")
    if payments:
        validate_approved_payment(payments[0], order, payment_method)
        return payments[0]
    return None


def inspect_order_completion(order, payment_method):
    validate_payment_method(payment_method)
    validate_order_for_completion(order)
    if order["state"] == "COMPLETED":
        return "COMPLETED"
    if find_approved_payment(order, payment_method) is not None:
        return "APPROVED_PAYMENT"
    return "PAYMENT_REQUIRED"


def complete_order(order, payment_method):
    validate_payment_method(payment_method)
    validate_order_for_completion(order)
    if order["state"] == "COMPLETED":
        return

    order_id = order["id"]
    payment = find_approved_payment(order, payment_method)
    if payment is None:
        payment = approve_external_payment(order, payment_key("ext", order_id), payment_method)
        validate_approved_payment(payment, order, payment_method)

    pay_order(order_id, payment["id"], payment_key("pay", order_id))
    completed_order = retrieve_order(order_id)
    require_completed_order(completed_order)

    validate_unchanged_order(order, completed_order)


def validate_unchanged_order(original_order, current_order):
    unchanged_fields = (
        "id", "reference_id", "location_id", "customer_id", "total_money",
        "total_tax_money", "line_items",
    )
    if any(current_order.get(field) != original_order.get(field) for field in unchanged_fields):
        raise ValueError("Square 주문 ID, 매핑, 주문항목 또는 금액이 변경되었습니다.")


def complete_cash_order(order):
    """Keep the existing CASH entry point compatible."""
    complete_order(order, "CASH")
