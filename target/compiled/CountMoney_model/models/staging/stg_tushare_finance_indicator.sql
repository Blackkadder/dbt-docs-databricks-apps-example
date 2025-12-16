

with import as (
    --输入按created_time去重
    select * from (
        select
            *,
            row_number() over (
                partition by ts_code,end_date,update_flag
                order by created_at desc
                ) as rn_created,
            row_number() over (
                partition by ts_code,end_date
                order by update_flag desc
                ) as rn_update
        from "warehouse"."datasources"."tushare_fina_indicator") as partitioned
    where partitioned.rn_created = 1 and partitioned.rn_update = 1
),

formatted as (
    select
     ts_code,
     
    
    to_date(ann_date, 'YYYYMMDD') as ann_date
,
     
    
    to_date(end_date, 'YYYYMMDD') as end_date
,

     
     round(extra_item::numeric, 2) as extra_item,
     round(profit_dedt::numeric, 2) as profit_dedt,

     update_flag,
     created_at
    from import
),

final as (
    select
        ts_code as stock_code,
        ann_date,
        end_date,
        extra_item as extraordinary_items,
        profit_dedt as net_income_exclude_extra_item,
        update_flag,
        created_at
    from formatted
)

select * from final