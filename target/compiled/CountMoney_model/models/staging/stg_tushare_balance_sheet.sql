

with
import as (
    --输入按created_time去重
    select * from (
        select
            *,
            row_number() over (
                partition by statement_id
                order by created_at desc
                ) as rn_created_at
        from "warehouse"."datasources"."tushare_balance_sheet") as t
    where t.rn_created_at = 1
),

error_cleaned as (
    select * from import
),

formatted as (
    select
        statement_id,
        ts_code,
        
    
    to_date(ann_date, 'YYYYMMDD') as ann_date
,
        
    
    to_date(f_ann_date, 'YYYYMMDD') as f_ann_date
,
        
    
    to_date(end_date, 'YYYYMMDD') as end_date
,
        
    
    case
        when comp_type = '1' then '一般工商业'
        when comp_type = '2' then '银行'
        when comp_type = '3' then '保险'
        when comp_type = '4' then '证券'
    end as company_type
,
        
    
    case
        when report_type = '1' then '合并报表'
        when report_type = '2' then '单季合并'
        when report_type = '3' then '调整单季合并报表'
        when report_type = '4' then '调整合并报表'
        when report_type = '5' then '调整前合并报表'
        when report_type = '6' then '母公司报表'
        when report_type = '7' then '母公司单季报表'
        when report_type = '8' then '母公司调整单季表'
        when report_type = '9' then '母公司调整表'
        when report_type = '10' then '母公司调整前报表'
        when report_type = '11' then '母公司调整前合并报表'
        when report_type = '12' then '母公司调整前报表'
    end as report_type
,
        
    
    case
        when end_type = '1' then '一季度'
        when end_type = '2' then '二季度'
        when end_type = '3' then '三季度'
        when end_type = '4' then '四季度'
    end as statement_period
,

        
        round(accounts_receiv::numeric, 2) as accounts_receiv,
        round(notes_receiv::numeric, 2) as notes_receiv,
        round(oth_receiv::numeric, 2) as oth_receiv,
        round(lt_rec::numeric, 2) as lt_rec,
        round(total_cur_assets::numeric, 2) as total_cur_assets,
        round(total_cur_liab::numeric, 2) as total_cur_liab,
        round(goodwill::numeric, 2) as goodwill,
        round(r_and_d::numeric, 2) as r_and_d,
        round(intan_assets::numeric, 2) as intan_assets,
        round(total_hldr_eqy_exc_min_int::numeric, 2) as total_hldr_eqy_exc_min_int,
        round(oth_eqt_tools_p_shr::numeric, 2) as oth_eqt_tools_p_shr,
        round(oth_eqt_tools::numeric, 2) as oth_eqt_tools,
        round(lt_borr::numeric, 2) as lt_borr,
        round(bond_payable::numeric, 2) as bond_payable,

        update_flag,
        created_at
    from error_cleaned
),

final as (
    select
        statement_id,
        ts_code as stock_code,
        ann_date,
        f_ann_date,
        end_date,
        company_type,
        report_type,
        statement_period,

        
        accounts_receiv,
        notes_receiv,
        oth_receiv,
        lt_rec,
        total_cur_assets,
        total_cur_liab,
        goodwill,
        r_and_d,
        intan_assets,
        total_hldr_eqy_exc_min_int,
        oth_eqt_tools_p_shr,
        oth_eqt_tools,
        lt_borr,
        bond_payable,

        update_flag,
        created_at
    from formatted
)

select * from final