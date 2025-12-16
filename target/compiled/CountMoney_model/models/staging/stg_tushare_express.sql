

with import as (
    --输入按created_time去重
    select * from (
        select
            *,
            row_number() over (
                partition by ts_code,end_date
                order by created_at desc
                ) as rn
        from "warehouse"."datasources"."tushare_express") as partitioned
    where partitioned.rn = 1
),

formatted as (
    select
        ts_code,
        
    
    to_date(ann_date, 'YYYYMMDD') as ann_date
,
        
    
    to_date(end_date, 'YYYYMMDD') as end_date
,

        
        round(revenue::numeric, 2) as revenue,
        round(operate_profit::numeric, 2) as operate_profit,
        round(total_profit::numeric, 2) as total_profit,
        round(n_income::numeric, 2) as n_income,
        round(total_assets::numeric, 2) as total_assets,
        round(total_hldr_eqy_exc_min_int::numeric, 2) as total_hldr_eqy_exc_min_int,
        round(diluted_roe::numeric, 2) as diluted_roe,
        round(yoy_net_profit::numeric, 2) as yoy_net_profit,
        perf_summary,
        created_at
    from import
),

unit_coverted as (
    select
        ts_code,
        end_date,
        
    
    round(diluted_roe / 100, 4) as diluted_roe

    from formatted
),

final as (
    select
        formatted.ts_code                       as stock_code,
        formatted.ann_date                      as ann_date,
        formatted.end_date                      as end_date,
        formatted.revenue                       as total_revenue,
        formatted.operate_profit                as operate_profit,
        formatted.n_income                      as net_income,
        formatted.total_assets                  as total_assets,
        formatted.total_hldr_eqy_exc_min_int    as total_hldr_eqy_exc_min_int,
        unit_coverted.diluted_roe               as diluted_roe,
        formatted.yoy_net_profit                as net_income_yoy,
        formatted.perf_summary                  as perf_summary
    from formatted
    left join unit_coverted
    on formatted.ts_code = unit_coverted.ts_code and formatted.end_date = unit_coverted.end_date
)

select * from final