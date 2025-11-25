
-- Gold: aggregate revenue per customer
with e as (
  select * from {{ ref('orders_enriched') }}
)
select
  customer_id,
  any_value(first_name) as first_name,
  any_value(last_name)  as last_name,
  count(*) as order_count,
  sum(amount) as total_amount
from e
group by customer_id
order by total_amount desc
