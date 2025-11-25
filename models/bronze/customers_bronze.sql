
-- Bronze: standardize & type cast
with src as (
  select * from {{ ref('customers') }}
)
select
  cast(customer_id as int) as customer_id,
  initcap(first_name) as first_name,
  initcap(last_name)  as last_name,
  cast(created_at as timestamp) as created_at,
  current_timestamp() as ingested_at
from src
