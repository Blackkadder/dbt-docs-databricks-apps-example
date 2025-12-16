





with import as (
    select * from (
        select
            *,
            row_number() over (
                partition by ts_code,trade_date
                order by created_at desc
                ) as rn_created
        from "warehouse"."datasources"."tushare_daily_basic_index") as partitioned
    where partitioned.rn_created = 1
),

formatted as (
    select
        ts_code,
        
    
    to_date(trade_date, 'YYYYMMDD') as trade_date
,
        
        round(close::numeric, 2) as close,
        round(turnover_rate::numeric, 2) as turnover_rate,
        round(turnover_rate_f::numeric, 2) as turnover_rate_f,
        round(volume_ratio::numeric, 2) as volume_ratio,
        round(pe::numeric, 2) as pe,
        round(pe_ttm::numeric, 2) as pe_ttm,
        round(pb::numeric, 2) as pb,
        round(ps::numeric, 2) as ps,
        round(ps_ttm::numeric, 2) as ps_ttm,
        round(dv_ratio::numeric, 2) as dv_ratio,
        round(dv_ttm::numeric, 2) as dv_ttm,
        round(total_share::numeric, 2) as total_share,
        round(float_share::numeric, 2) as float_share,
        round(free_share::numeric, 2) as free_share,
        round(total_mv::numeric, 2) as total_mv,
        round(circ_mv::numeric, 2) as circ_mv,

        created_at
    from import
),

unit_converted as (
    select
        ts_code,
        trade_date,

        
        round(total_share*10000) as total_share
        ,
        round(float_share*10000) as float_share
        ,
        round(free_share*10000) as free_share
        ,
        round(total_mv*10000) as total_mv
        ,
        round(circ_mv*10000) as circ_mv
        

    from formatted
),

final as (
    select
        formatted.ts_code              as stock_code,
        formatted.trade_date           as trade_date,
        formatted.close                as close,
        formatted.turnover_rate        as turnover_rate,
        formatted.turnover_rate_f      as turnover_rate_free,
        formatted.volume_ratio         as volume_ratio,
        formatted.pe                   as pe,
        formatted.pe_ttm               as pe_ttm,
        formatted.pb                   as pb,
        formatted.ps                   as ps,
        formatted.ps_ttm               as ps_ttm,
        formatted.dv_ratio             as dividend_ratio,
        formatted.dv_ttm               as dividend_ratio_ttm,
        unit_converted.total_share     as total_share,
        unit_converted.float_share     as float_share,
        unit_converted.free_share      as free_share,
        unit_converted.total_mv        as total_market_capitalization,
        unit_converted.circ_mv         as circulating_market_capitalization,
        formatted.created_at           as created_at
    from formatted
    left join unit_converted
    on formatted.ts_code = unit_converted.ts_code
           and formatted.trade_date = unit_converted.trade_date
)

select * from final