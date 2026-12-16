-- Demo mart for the Week 6 videos (V6.4 and V6.5). Not part of Homework 6.
-- Goes in models/marts/ of your dbt project. One row per purchase day.
select
    {{ date_key('order_purchase_timestamp') }} as purchase_date_key,
    count(*) as orders,
    count_if(order_status = 'canceled') as canceled_orders
from {{ ref('stg_orders') }}
group by 1
