#######################################################################
#  Script               :  Transform_OLAP_SSUB_SSUB_ALL_APP_IDX_LIFESTYLE_001.py
#  Project              :  Data Monetization
#  Process name         :  SSUB_SSUB_ALL_APP_IDX_LIFESTYLE
#  Team                 :  Data Monetization
#  Developer            :  Phuwasit Chokwiriyadit
#  SA                   :  Warnnaphorn Suksuganjana, Apipa Koksuntia
#  Description          :  SSUB MONTHLY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_STAGE}.ALL_APP_IDX_LIFESTYLE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Phuwasit C.            2024-09-05         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

from pyspark import SparkContext, SparkConf
from pyspark.sql.session import SparkSession
from pyspark.sql.types import DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *
import sys

app_name='all_app_idx_lifestyle_data_aggregation' #argv[0]
end_dt='${DATA_DATE}' #sys.argv[1]
start_dt = end_dt[:6] + '01'
mnth_id = end_dt[:6]

conf = SparkConf().setAppName(app_name)
sc = SparkContext.getOrCreate()
sc.setLogLevel('INFO')
spark = HiveContext(sc)

spark.setConf('hive.exec.dynamic.partition', 'true')
spark.setConf('spark.dynamicAllocation.enabled', 'false')
spark.setConf('hive.exec.dynamic.partition.mode', 'nonstrict')
spark.setConf('spark.sql.crossJoin.enabled' , 'true')
spark.setConf('spark.sql.debug.maxToStringFields',200)

raw_schema='analytics'
raw_schema_new='dtphta'
raw_schema_mst='dtphto'
write_schema_temp='dtphtt' #adhoc
write_schema_target='analytics'

#source
tb_app='{}.dtn_dna_cdr_hr'.format(raw_schema)
tb_profile='{}.snp_mnth_subr_profl'.format(raw_schema_new) #revise from vertica

#master (manual files)
tb_mst_app='{}.dim_lifestyle_app'.format(raw_schema_mst) #master_app
tb_mst_subcate='{}.dim_lifestyle_sub_ctgry'.format(raw_schema_mst) #master_subcate
tb_mst_cate='{}.dim_lifestyle_ctgry'.format(raw_schema_mst) #master_cate
tb_select_app='{}.dim_lifestyle_focus_app'.format(raw_schema_mst) #app_selected
tb_col_name='{}.dim_lifestyle_grp'.format(raw_schema_mst) #lstyle_column

#data_aggregation (Tier1)
tb_lstyle_dim_subr_profile='{}.lstyle_dim_subr_profile'.format(write_schema_temp)
tb_lstyle_dim_cdr_hr='{}.lstyle_dim_cdr_hr'.format(write_schema_temp)

#baseline (Tier2)
tb_lstyle_daily='{}.lstyle_daily'.format(write_schema_temp)
tb_lstyle_daily_z_score='{}.lstyle_daily_z_score'.format(write_schema_temp)

#index (Tier3)
tb_dim_root_lifestyle='{}.dim_root_lifestyle'.format(write_schema_target)
tb_lstyle_idx_app_selected='{}.lstyle_idx_app_selected'.format(write_schema_temp)
tb_lstyle_idx_cate='{}.lstyle_idx_cate'.format(write_schema_temp)
tb_lstyle_idx_subcate='{}.lstyle_idx_subcate'.format(write_schema_temp)

#target (Tier4)
tb_dim_root_lifestyle_app='{}.dim_root_lifestyle_app'.format(write_schema_target)
tb_dim_root_lifestyle_ctgry='{}.dim_root_lifestyle_ctgry'.format(write_schema_target) #LSTYLE_IDX_MNTH
tb_dim_root_lifestyle_ctgry_interest='{}.dim_root_lifestyle_ctgry_interest'.format(write_schema_target) #LSTYLE_FNL_LSTYLE

#temp for this table only (drop after process)
tb_lstyle_daily_temp='{}.lstyle_daily_temp_{}'.format(write_schema_temp, mnth_id) #temp with mnth_id


#ALL_APP_IDX_LIFESTYLE
spark.sql('''drop table if exists {tb_lstyle_daily_temp}'''.format(tb_lstyle_daily_temp=tb_lstyle_daily_temp))
spark.sql('''
create table {tb_lstyle_daily_temp} stored as parquet as
select 
        a.*,
        b.app_ctgry_cd as app_cate_id,
        b.app_sub_ctgry_cd as app_subcate_id,
        case when data_mou > usg_minimum_mins or data_mb > usg_minimum_mb then 1 else 0 end include_flg
from (
        select 
                a.mnth_id,
                a.date_id,
                b.subr_id,
                b.curr_sbscrpn_id,
                b.acct_type_cd,
                trim(c.app_nm) as app_nm,
                trim(c.app_ctgry_nm) as app_cate,
                trim(c.app_sub_ctgry_nm) as app_subcate,
                max(
                        case
                                when c.app_cd is not null then 1
                                else 0
                        end
                ) as selected_app,
                sum(a.data_mb) data_mb,
                sum(a.data_mb_download) data_mb_download,
                sum(a.data_mou) data_mou
        from {tb_lstyle_dim_cdr_hr} a 
        inner join {tb_lstyle_dim_subr_profile} b       
                on a.resource_nbr = b.resource_nbr
        inner join {tb_mst_app} c --master_app.csv
                on a.app_nm = trim(c.app_cd)
        group by 1,2,3,4,5,6,7,8
        ) a
left join {tb_mst_subcate} b --master_subcate.csv
        on a.app_cate = trim(b.app_ctgry_nm) --on a.app_cate = b.app_cate
        and a.app_subcate = trim(b.app_sub_ctgry_nm) --and a.app_subcate = b.app_subcate
'''.format(tb_lstyle_daily_temp=tb_lstyle_daily_temp, tb_lstyle_dim_cdr_hr=tb_lstyle_dim_cdr_hr, tb_lstyle_dim_subr_profile=tb_lstyle_dim_subr_profile, tb_mst_app=tb_mst_app, tb_mst_subcate=tb_mst_subcate))

spark.sql('''
select 
        mnth_id,
        subr_id,
        curr_sbscrpn_id,
        acct_type_cd,
        app_nm,
        app_cate_id,
        app_subcate_id,
        selected_app,
        sum(data_mb) data_mb,
        sum(data_mou) data_mou,
        count(distinct date_id) ndays
from {tb_lstyle_daily_temp} 
group by 1,2,3,4,5,6,7,8
'''.format(tb_lstyle_daily_temp=tb_lstyle_daily_temp)).createOrReplaceTempView('monthly_app')

spark.sql('''
select
       mnth_id,
       acct_type_cd,
       app_nm,
       percentile_approx(data_mb, 0.5) med_data_mb,
       percentile_approx(data_mou, 0.5) med_data_mou       
from {tb_lstyle_daily_temp}  
where app_cate_id is not null
  and app_subcate_id is not null
  and data_mou > 0
  and include_flg = 1
group by 1,2,3
'''.format(tb_lstyle_daily_temp=tb_lstyle_daily_temp)).createOrReplaceTempView('median_app')

spark.sql('''
select 
       mnth_id,
       acct_type_cd,
       app_nm,
       percentile_approx(abs(diff_data_mb), 0.5) mad_data_mb,
       percentile_approx(abs(diff_data_mou), 0.5) mad_data_mou
from (
       select 
              a.mnth_id,
              a.subr_id,
              a.curr_sbscrpn_id,
              a.acct_type_cd,
              a.app_nm,
              a.data_mb - b.med_data_mb diff_data_mb,
              a.data_mou - b.med_data_mou diff_data_mou
       from {tb_lstyle_daily_temp} a 
       inner join median_app b 
              on a.app_nm = b.app_nm 
             and a.acct_type_cd = b.acct_type_cd
       where a.app_cate_id is not null
         and a.app_subcate_id is not null
         and a.data_mou > 0
         and a.include_flg = 1
) a
group by 1,2,3
'''.format(tb_lstyle_daily_temp=tb_lstyle_daily_temp)).createOrReplaceTempView('mad_app')

spark.sql('''
select 
       a.*,
       (0.6745 * (a.data_mb - b.med_data_mb)) / c.mad_data_mb z_data_mb,
       (0.6745 * (a.data_mou - b.med_data_mou)) / c.mad_data_mou z_data_mou
from {tb_lstyle_daily_temp} a 
left join median_app b 
       on a.app_nm = b.app_nm 
      and a.acct_type_cd = b.acct_type_cd
left join mad_app c 
       on a.app_nm = c.app_nm 
      and a.acct_type_cd = c.acct_type_cd
where a.data_mou > 0
  and a.include_flg = 1
'''.format(tb_lstyle_daily_temp=tb_lstyle_daily_temp)).createOrReplaceTempView('daily_z_score_app')

spark.sql('''
select 
       mnth_id,
       acct_type_cd,
       app_nm,
       percentile_approx(ndays, 0.5) med_ndays,
       percentile_approx(data_mb, 0.5) med_data_mb,
       percentile_approx(data_mou, 0.5) med_data_mou,
       avg(ndays) as avg_ndays,
       avg(data_mb) as avg_data_mb,
       avg(data_mou) as avg_data_mou
from (
       select 
              mnth_id,
              subr_id,
              curr_sbscrpn_id,
              acct_type_cd,
              app_nm,
              sum(data_mb) data_mb,
              sum(data_mou) data_mou,
              count(distinct date_id) ndays 
       from daily_z_score_app
       where (z_data_mb between -3 and 3)
       and (z_data_mou between-3 and 3)
       group by 1,2,3,4,5
       ) a
group by 1,2,3
''').createOrReplaceTempView('median_base_app')

spark.sql('''
select 
       a.*,
       case when ndays_idx_1 >= 10 then 10 else ndays_idx_1 end ndays_idx,
       case when data_mb_idx_1 >= 10 then 10 else data_mb_idx_1 end data_mb_idx,
       case when data_mou_idx_1 >= 10 then 10 else data_mou_idx_1 end data_mou_idx
from (
       select 
              a.*,
              case when b.avg_ndays > 0 then a.ndays / b.avg_ndays else 0 end ndays_idx_1,
              case when b.avg_data_mb > 0 then a.data_mb / b.avg_data_mb else 0 end data_mb_idx_1,
              case when b.avg_data_mou > 0 then a.data_mou / b.avg_data_mou else 0 end data_mou_idx_1
       from monthly_app a 
       left join median_base_app b 
              on a.app_nm = b.app_nm 
             and a.acct_type_cd = b.acct_type_cd 
             and a.mnth_id = b.mnth_id
       ) a 
''').createOrReplaceTempView('temp_prep_idx_app')

spark.sql('''
INSERT OVERWRITE TABLE {tb_dim_root_lifestyle} PARTITION (par_key)
select 
       a.mnth_id as key_mth,
       a.subr_id as root_id,
       a.curr_sbscrpn_id as ref_prod_key,
       'DTN' as src,
       a.acct_type_cd as post_ind,
       a.app_nm as app_nm,
       a.app_cate_id as app_ctgry_cd,
       a.app_subcate_id as app_sub_ctgry_cd,
       a.ndays as no_of_day,
       a.data_mb as tot_data_mb,
       a.data_mou as tot_data_mou,
       a.data_mb_idx as data_mb_score,
       a.data_mou_idx as data_mou_score,
       a.ndays_idx as no_of_day_score,
       (a.data_mb_idx * b.mb_weight) + (a.data_mou_idx * b.dur_weight) + (a.ndays_idx * b.freq_weight) as app_score,
       trim(b.app_ctgry_nm) as app_ctgry_nm,
       trim(b.app_sub_ctgry_nm) as app_sub_ctgry_nm,
       current_timestamp() as loaddate,
       a.mnth_id as par_key
from temp_prep_idx_app a 
left join {tb_mst_subcate} b --master_subcate.csv
       on a.app_cate_id = b.app_ctgry_cd
      and a.app_subcate_id = b.app_sub_ctgry_cd
'''.format(tb_dim_root_lifestyle=tb_dim_root_lifestyle, tb_mst_subcate=tb_mst_subcate))

spark.sql('''drop table {tb_lstyle_daily_temp}'''.format(tb_lstyle_daily_temp=tb_lstyle_daily_temp))