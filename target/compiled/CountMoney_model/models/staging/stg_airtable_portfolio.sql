

with portfolio as (
    select * from "warehouse"."datasources"."airtable_portfolio"
    where created_at = (select max(created_at) from "warehouse"."datasources"."airtable_portfolio")
),

formatted as (
    select
        code,
        asset_name,
        asset_type,
        
        round(position::numeric, 2) as position,
        round(cost::numeric, 2) as cost,
        sub_portfolio,
        order_date,
        created_at
    from portfolio
),

final as (
    select * from  formatted
)

select * from final