with
performance as (
    select * from "warehouse"."finance"."int_performance"
),

metrics as (
    select
        stock_code,
        
    
    (case
        when net_income_last_year_quarterly is null then null
        when net_income_last_year_quarterly = 0 then null
        else
            round(
                (COALESCE(net_income_quarterly_min, 0) - net_income_last_year_quarterly) /
                net_income_last_year_quarterly,
                4)
    end
    )
 as growth_net_income_quarterly_ratio_min,
        
    
    (case
        when net_income_last_year_quarterly is null then null
        when net_income_last_year_quarterly = 0 then null
        else
            round(
                (COALESCE(net_income_quarterly_max, 0) - net_income_last_year_quarterly) /
                net_income_last_year_quarterly,
                4)
    end
    )
 as growth_net_income_quarterly_ratio_max,
        (net_income_min + net_income_last_3quarter) as net_income_ttm_min,
        (net_income_max + net_income_last_3quarter) as net_income_ttm_max,
        round(total_market_capitalization / (net_income_min + net_income_last_3quarter) ,2) as pe_ttm_max,
        round(total_market_capitalization / (net_income_max + net_income_last_3quarter) ,2) as pe_ttm_min
    from performance
),

peg as (
    select
        stock_code,
        
    
    (case
        when growth_net_income_quarterly_ratio_min is null then null
        when growth_net_income_quarterly_ratio_min = 0 then null
        when pe_ttm_max is null then null
        else
            round(
                pe_ttm_max / (growth_net_income_quarterly_ratio_min * 100),
                4)
    end
    )
 as peg_max,
        
    
    (case
        when growth_net_income_quarterly_ratio_max is null then null
        when growth_net_income_quarterly_ratio_max = 0 then null
        when pe_ttm_min is null then null
        else
            round(
                pe_ttm_min / (growth_net_income_quarterly_ratio_max * 100),
                4)
    end
    )
 as peg_min
    from metrics
),

final as (
    select
        performance.stock_code                          as stock_code                           ,
        performance.stock_name                          as stock_name                           ,
        performance.ann_date                            as ann_date                             ,
        performance.end_date                            as end_date                             ,
        performance.trend                               as trend                                ,
        metrics.growth_net_income_quarterly_ratio_min   as growth_net_income_quarterly_ratio_min,
        metrics.growth_net_income_quarterly_ratio_max   as growth_net_income_quarterly_ratio_max,
        metrics.net_income_ttm_min                      as net_income_ttm_min                   ,
        metrics.net_income_ttm_max                      as net_income_ttm_max                   ,
        metrics.pe_ttm_min                              as pe_ttm_min                           ,
        metrics.pe_ttm_max                              as pe_ttm_max                           ,
        peg.peg_min                                     as peg_min                              ,
        peg.peg_max                                     as peg_max                              ,
        performance.industry                            as industry                             ,
        performance.summary                             as summary                              ,
        performance.change_reason                       as change_reason                        
    from performance
    left join metrics using(stock_code)
    left join peg using(stock_code)
)

select * from final