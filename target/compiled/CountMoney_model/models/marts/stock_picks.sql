with
stock as (
    select * from "warehouse"."finance"."stg_tushare_stock_basic"
),

daily_index as (
    select * from "warehouse"."finance"."int_daily_basic_index_latest"
),

balance as (
    select * from "warehouse"."finance"."int_balance_sheet_latest"
),

income as (
    select * from "warehouse"."finance"."int_income_statement_latest"
),

income_pivoted as (
    select * from "warehouse"."finance"."int_income_pivoted_to_stock"
),

qi_a_index_defence as (
    select
        balance.stock_code,
        balance.end_date,
        
    
    (case
        when (COALESCE(lt_borr, 0) + COALESCE(bond_payable, 0)) =0 then null
        else
            round(
                (COALESCE(total_cur_assets, 0) - COALESCE(total_cur_liab, 0)) /
                (COALESCE(lt_borr, 0) + COALESCE(bond_payable, 0)),
                2)
    end
    )
 as insolvent_index,
        
    
    (case
        when (COALESCE(total_hldr_eqy_exc_min_int, 0) - COALESCE(oth_eqt_tools_p_shr, 0) - COALESCE(oth_eqt_tools, 0)) =0 then null
        else
            round(
                (COALESCE(goodwill, 0) + COALESCE(r_and_d, 0) + COALESCE(intan_assets, 0)) /
                (COALESCE(total_hldr_eqy_exc_min_int, 0) - COALESCE(oth_eqt_tools_p_shr, 0) - COALESCE(oth_eqt_tools, 0)) ,
                3)
    end
    )
 as impairment_goodwill_index,
        
    
    (case
        when total_cur_liab is null then null
        else
            round(
                COALESCE(total_cur_assets, 0) / total_cur_liab ,
                2)
    end
    )
 as current_ratio,
        
    
    (case
        when total_revenue_ttm = 0 then null
        when total_revenue_ttm is null then null
        else
            round(
                (COALESCE(accounts_receiv, 0) + COALESCE(notes_receiv, 0) +
                 COALESCE(oth_receiv, 0) + COALESCE(lt_rec, 0)) /
                total_revenue_ttm,
                3)
    end
    )
 as receivables_index,
        net_income_ttm,
        net_income_exclude_minority as net_income_latest,
        round((total_revenue - total_revenue_last_year)) as total_revenue_yoy,
        round((net_income_exclude_minority - net_income_last_year)) as net_income_yoy

    from balance
    left join income_pivoted
    on balance.stock_code = income_pivoted.stock_code and balance.end_date = income_pivoted.last_end_date
    left join income
    on balance.stock_code = income.stock_code and balance.end_date = income.end_date
),

growth_joined as (
    select
        income.stock_code,
        income.end_date,
        (net_income_exclude_minority - coalesce(extraordinary_items,0)) as net_income_pure,
        (net_income_last_year - coalesce(extraordinary_items_last_year,0)) as net_income_pure_last_year,
        total_revenue,
        total_revenue_last_year
    from income
    left join income_pivoted
        on income.stock_code = income_pivoted.stock_code
),

growth as (
    select
        stock_code,
        end_date,
        
    
    (case
        when net_income_pure_last_year is null then null
        when net_income_pure_last_year = 0 then null
        else
            round(
                (COALESCE(net_income_pure, 0) - net_income_pure_last_year) /
                net_income_pure_last_year,
                4)
    end
    )
 as net_income_yoy_ratio,
        
    
    (case
        when total_revenue_last_year is null then null
        when total_revenue_last_year = 0 then null
        else
            round(
                (COALESCE(total_revenue, 0) - total_revenue_last_year) /
                total_revenue_last_year,
                4)
    end
    )
 as total_revenue_yoy_ratio
    from growth_joined
),

peg as (
    select
        growth.stock_code,
        growth.end_date,
        
    
    (case
        when net_income_yoy_ratio is null then null
        when net_income_yoy_ratio = 0 then null
        when pe_ttm is null then null
        else
            round(
                pe_ttm / (net_income_yoy_ratio * 100),
                3)
    end
    )
 as peg_by_net_income,
        
    
    (case
        when total_revenue_yoy_ratio is null then null
        when total_revenue_yoy_ratio = 0 then null
        when pe_ttm is null then null
        else
            round(
                pe_ttm / (total_revenue_yoy_ratio * 100),
                3)
    end
    )
 as peg_by_revenue
    from growth
    left join daily_index
        on growth.stock_code = daily_index.stock_code
),

final as (
    select
        stock.stock_code,
        stock.stock_name,
        stock.industry,
        qi_a_index_defence.end_date,
        qi_a_index_defence.insolvent_index,
        qi_a_index_defence.impairment_goodwill_index,
        qi_a_index_defence.current_ratio,
        qi_a_index_defence.receivables_index,
        qi_a_index_defence.net_income_ttm,
        qi_a_index_defence.net_income_latest,
        qi_a_index_defence.total_revenue_yoy,
        qi_a_index_defence.net_income_yoy,
        growth.total_revenue_yoy_ratio,
        growth.net_income_yoy_ratio,
        peg.peg_by_net_income,
        peg.peg_by_revenue,
        daily_index.close,
        daily_index.pe_ttm,
        daily_index.dividend_ratio,
        daily_index.dividend_ratio_ttm,
        daily_index.total_market_capitalization
    from stock
    left join qi_a_index_defence
        on stock.stock_code = qi_a_index_defence.stock_code
    left join daily_index
        on stock.stock_code = daily_index.stock_code
    left join growth
        on stock.stock_code = growth.stock_code
    left join peg
        on stock.stock_code = peg.stock_code
)

select * from final