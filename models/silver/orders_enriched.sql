
-- Silver: join bronze tables and filter cancelled/refunded orders
with o as (
  select * from {{ ref('orders_bronze') }}
  where status not in ('REFUNDED','CANCELLED')
),
c as (
  select * from {{ ref('customers_bronze') }}
)
select
  o.order_id,
  o.order_date,
  o.amount,
  c.customer_id,
  c.first_name,
  c.last_name
from o
join c using (customer_id)
