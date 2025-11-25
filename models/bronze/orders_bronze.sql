
-- Bronze: type cast + basic hygiene
with src as (
  select * from {{ ref('orders') }}
)
select
  cast(order_id as int) as order_id,
  cast(customer_id as int) as customer_id,
  to_date(order_date)    as order_date,
  cast(amount as number(10,2)) as amount,
  upper(status) as status,
  current_timestamp() as ingested_at
from src
