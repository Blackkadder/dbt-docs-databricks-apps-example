

with import as (
    --输入按created_time去重
    select * from (
        select
            *,
            row_number() over (
                partition by statement_id
                order by created_at desc
                ) as rn
        from "warehouse"."datasources"."tushare_income_statement") as partitioned
    where partitioned.rn = 1
),

error_cleaned as (
    select * from import
    where rn = 1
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

     
     round(total_revenue::numeric, 2) as total_revenue,
     round(n_income::numeric, 2) as n_income,
     round(n_income_attr_p::numeric, 2) as n_income_attr_p,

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
        total_revenue,
        n_income as net_income,
        n_income_attr_p as net_income_exclude_minority,
        update_flag,
        created_at
    from formatted
)

select * from final