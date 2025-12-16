with
preview as (
    select * from "warehouse"."finance"."int_preview"
),

metrics as (
    select
        stock_code,
        
    
    (case
        when net_income_last_year_quarterly is null then null
        when net_income_last_year_quarterly = 0 then null
        else
            round(
                (COALESCE(net_income_quarterly, 0) - net_income_last_year_quarterly) /
                net_income_last_year_quarterly,
                4)
    end
    )
 as growth_net_income_quarterly_ratio,
        
    
    (case
        when total_revenue_last_year_quarterly is null then null
        when total_revenue_last_year_quarterly = 0 then null
        else
            round(
                (COALESCE(total_revenue_quarterly, 0) - total_revenue_last_year_quarterly) /
                total_revenue_last_year_quarterly,
                4)
    end
    )
 as growth_total_revenue_quarterly_ratio,
        (net_income + net_income_last_3quarter) as net_income_ttm,
        (total_revenue + total_revenue_last_3quarter) as total_revenue_ttm,
        round(total_market_capitalization / (net_income + net_income_last_3quarter) ,2) as pe_ttm
    from preview
),

peg as (
    select
        stock_code,
        
    
    (case
        when growth_net_income_quarterly_ratio is null then null
        when growth_net_income_quarterly_ratio = 0 then null
        when pe_ttm is null then null
        else
            round(
                pe_ttm / (growth_net_income_quarterly_ratio * 100),
                4)
    end
    )
 as peg_by_revenue,
        
    
    (case
        when growth_net_income_quarterly_ratio is null then null
        when growth_net_income_quarterly_ratio = 0 then null
        when pe_ttm is null then null
        else
            round(
                pe_ttm / (growth_net_income_quarterly_ratio * 100),
                4)
    end
    )
 as peg_by_net_income
    from metrics
),

final as (
    select
        preview.stock_code                                 as stock_code                           ,
        preview.stock_name                                 as stock_name                           ,
        preview.ann_date                                   as ann_date                             ,
        preview.end_date                                   as end_date                             ,
        metrics.growth_net_income_quarterly_ratio          as growth_net_income_quarterly_ratio,
        metrics.growth_total_revenue_quarterly_ratio       as growth_total_revenue_quarterly_ratio,
        metrics.net_income_ttm                             as net_income_ttm                   ,
        metrics.total_revenue_ttm                          as total_revenue_ttm                   ,
        metrics.pe_ttm                                     as pe_ttm                           ,
        peg.peg_by_revenue                                 as peg_by_revenue                              ,
        peg.peg_by_net_income                              as peg_by_net_income                              ,
        preview.diluted_roe                                as diluted_roe,
        preview.industry                                   as industry                             ,
        preview.perf_summary                               as perf_summary
    from preview
    left join metrics using(stock_code)
    left join peg using(stock_code)
)

select * from final