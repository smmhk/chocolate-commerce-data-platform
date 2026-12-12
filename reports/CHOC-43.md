# CHOC-43 · POS 주문 1건 반영 보고서

**상태: 로컬 모의 검증 완료 / 실연동 승인 대기**

질문: 특정 Square 주문이 처음 반영되면서 BigQuery raw와 dbt staging에 각각 정확히 한 번 나타나는가?

| 테스트 주문 | 관찰 단계 | raw 행 | staging 행 | 해석 |
|---|---|---:|---:|---|
| DEMO-43 | 모의 적재 전 | 0 | 0 | 대상 없음 |
| DEMO-43 | 모의 적재 후 | 1 | 1 | 두 계층에 한 행씩 |
| DEMO-43 | 중복 주입 후 | 2 | 2 | 정확히 한 번 조건 실패 |

**증거 범위.** 로컬 SQLite 메모리 테이블에 예시 행을 직접 추가하고, dbt 참조 두 곳을 로컬 테이블명으로 치환한 조회 SQL을 실행했다. 이는 조회와 중복 판별을 위한 리허설이다. Square 원천 조회, 실제 Kestra 실행, BigQuery 조회, dbt 빌드 및 Data Studio 연결은 대기 중이다.

**실행 승인 요청.** Square Sandbox에 실제로 존재하는 테스트 주문 키 하나를 선택한다. 실행 전 Square 원천 1건과 BigQuery raw/staging 0건을 확인한다. 이미 적재된 키라면 중단하고 다른 키를 선택한다. 해당 주문을 처리하는 기존 V1 flow와 갱신 범위를 확인한 뒤 담당자 승인으로 한 번 실행한다. 실행 ID·상태와 시각, 전후 쿼리 결과, 실제 모델 리비전을 함께 기록한다. 성공 기준은 동일 주문의 raw/staging 각각 1건이며, 다른 실행과의 혼동을 배제하기 위해 해당 적재의 pipeline_run_id도 확인한다.

**개선 일감 초안.** 주문별 전후 집계 결과에 적재 식별자를 함께 보존한다. 모의 결과에서 행 수만으로는 어느 실행이 주문을 반영했는지 구분할 수 없었다. V1 staging이 제공하는 pipeline_run_id와 Kestra 실행 ID의 관계를 먼저 확인하고, 두 기록을 함께 열어 동일 실행을 추적할 수 있으면 완료한다.

[검토할 SQL](../chocolate_dbt/analyses/trace_square_order.sql) · [Jira CHOC-43](https://smmhk21.atlassian.net/browse/CHOC-43)
