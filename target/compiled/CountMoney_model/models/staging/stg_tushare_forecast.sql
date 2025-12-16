

with import as (
    --输入按created_time去重
    select * from (
        select
            *,
            row_number() over (
                partition by ts_code,end_date
                order by created_at desc
                ) as rn
        from "warehouse"."datasources"."tushare_forecast") as partitioned
    where partitioned.rn = 1
),

formatted as (
    select
        ts_code,
        
    
    to_date(ann_date, 'YYYYMMDD') as ann_date
,
        
    
    to_date(end_date, 'YYYYMMDD') as end_date
,
        type,
        
        round(p_change_min::numeric, 2) as p_change_min,
        round(p_change_max::numeric, 2) as p_change_max,
        round(net_profit_min::numeric, 2) as net_profit_min,
        round(net_profit_max::numeric, 2) as net_profit_max,
        round(last_parent_net::numeric, 2) as last_parent_net,
        summary,
        change_reason,
        created_at
    from import
),

unit_coverted as (
    select
        ts_code,
        end_date,
        
    
    round(p_change_min / 100, 4) as p_change_min
,
        
    
    round(p_change_max / 100, 4) as p_change_max
,
        
    
    case
        when 'ten_thousand' = 'ten_thousand' then round(net_profit_min * 10000)
        when 'ten_thousand' = 'one_hundred_thousand' then round(net_profit_min * 100000000)
    end as net_profit_min
,
        
    
    case
        when 'ten_thousand' = 'ten_thousand' then round(net_profit_max * 10000)
        when 'ten_thousand' = 'one_hundred_thousand' then round(net_profit_max * 100000000)
    end as net_profit_max
,
        
    
    case
        when 'ten_thousand' = 'ten_thousand' then round(last_parent_net * 10000)
        when 'ten_thousand' = 'one_hundred_thousand' then round(last_parent_net * 100000000)
    end as last_parent_net

    from formatted
),

final as (
    select
        formatted.ts_code               as stock_code,
        formatted.ann_date              as ann_date,
        formatted.end_date              as end_date,
        formatted.type                  as trend,
        unit_coverted.p_change_min      as net_income_change_min,
        unit_coverted.p_change_max      as net_income_change_max,
        unit_coverted.net_profit_min    as net_income_min,
        unit_coverted.net_profit_max    as net_income_max,
        unit_coverted.last_parent_net   as net_income_stockholder_last_year,
        formatted.summary               as summary,
        formatted.change_reason         as change_reason
    from formatted
    left join unit_coverted
    on formatted.ts_code = unit_coverted.ts_code and formatted.end_date = unit_coverted.end_date
)

select * from final