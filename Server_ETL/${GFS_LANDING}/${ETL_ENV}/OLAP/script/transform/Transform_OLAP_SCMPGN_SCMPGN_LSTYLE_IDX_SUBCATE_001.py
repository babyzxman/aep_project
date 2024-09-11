#######################################################################
#  Script               :  Transform_OLAP_SCMPGN_SCMPGN_LSTYLE_IDX_SUBCATE_001.py
#  Project              :  Data Monetization
#  Process name         :  SCMPGN_SCMPGN_LSTYLE_IDX_SUBCATE
#  Team                 :  Data Monetization
#  Developer            :  Phuwasit Chokwiriyadit
#  SA                   :  Warnnaphorn Suksuganjana, Apipa Koksuntia
#  Description          :  SCMPGN MONTHLY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_STAGE}.LSTYLE_IDX_SUBCATE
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

app_name='lstyle_idx_subcate_data_aggregation' #argv[0]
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
write_schema_temp='dtphtt' #adhoc
write_schema_target='analytics'

#source
tb_app='{}.dtn_dna_cdr_hr'.format(raw_schema)
tb_profile='{}.eom_subr_profile'.format(raw_schema)

#master (manual files)
tb_mst_app='{}.ing_lstyle_mast_app'.format(write_schema_temp) #master_app
tb_mst_subcate='{}.ing_lstyle_mast_subcate'.format(write_schema_temp) #master_subcate
tb_mst_cate='{}.ing_lstyle_mast_cate'.format(write_schema_temp) #master_cate
tb_select_app='{}.ing_lstyle_selected_app'.format(write_schema_temp) #app_selected
tb_col_name='{}.ing_lstyle_idx_columns'.format(write_schema_temp) #lstyle_column

#data_aggregation (Tier1)
tb_lstyle_dim_subr_profile='{}.lstyle_dim_subr_profile'.format(write_schema_temp)
tb_lstyle_dim_cdr_hr='{}.lstyle_dim_cdr_hr'.format(write_schema_temp)

#baseline (Tier2)
tb_lstyle_daily='{}.lstyle_daily'.format(write_schema_temp)
tb_lstyle_daily_z_score='{}.lstyle_daily_z_score'.format(write_schema_temp)

#index (Tier3)
tb_all_app_idx_lifestyle='{}.all_app_idx_lifestyle'.format(write_schema_target)
tb_lstyle_idx_app_selected='{}.lstyle_idx_app_selected'.format(write_schema_temp)
tb_lstyle_idx_cate='{}.lstyle_idx_cate'.format(write_schema_temp)
tb_lstyle_idx_subcate='{}.lstyle_idx_subcate'.format(write_schema_temp)

#target (Tier4)
tb_app_idx_lifestyle='{}.app_idx_lifestyle'.format(write_schema_target)
tb_idx_table_lifestyle='{}.idx_table_lifestyle'.format(write_schema_target) #LSTYLE_IDX_MNTH
tb_interest_lifestyle='{}.interest_lifestyle'.format(write_schema_target) #LSTYLE_FNL_LSTYLE


#LSTYLE_IDX_SUBCATE
spark.sql('''drop table if exists {tb_lstyle_idx_subcate}'''.format(tb_lstyle_idx_subcate=tb_lstyle_idx_subcate))
spark.sql('''
create table if not exists {tb_lstyle_idx_subcate} stored as parquet as
with subcate_monthly as (
       		select
              	mnth_id,
              	subr_id,
              	a.acct_type_cd,
              	a.app_cate_id,
              	a.app_subcate_id,
              	sum(data_mb) as data_mb,
              	sum(data_mou) as data_mou,
              	count(distinct date_id) as ndays
            from {tb_lstyle_daily} a
            group by 1,2,3,4,5
),temp_median_subcate as (
            select
                    mnth_id,
                    subr_id,
                    acct_type_cd,
                    app_cate_id,
                    app_subcate_id,
                    sum(data_mb) data_mb,
                    sum(data_mou) data_mou,
                    count(distinct date_id) ndays
            from {tb_lstyle_daily_z_score}
            where z_data_mb between -3 and 3
            and z_data_mou between -3 and 3
            group by 1,2,3,4,5
), median_base_subcate as (
            select
                    a.mnth_id,
                    a.acct_type_cd,
                    a.app_cate_id,
                    a.app_subcate_id,
                    coalesce(a.med_ndays, b.default_freq) med_ndays,
                    coalesce(a.med_data_mb, b.default_mb) med_data_mb,
                    coalesce(a.med_data_mou, b.default_dur) med_data_mou,
                    coalesce(a.avg_ndays, b.default_freq) avg_ndays,
                    coalesce(a.avg_data_mb, b.default_mb) avg_data_mb,
                    coalesce(a.avg_data_mou, b.default_dur) avg_data_mou
            from (
                    select
                            mnth_id,
                            acct_type_cd,
                            app_cate_id,
                            app_subcate_id,
                            percentile_approx(ndays, 0.5) med_ndays,
                            percentile_approx(data_mb, 0.5) med_data_mb,
                            percentile_approx(data_mou, 0.5) med_data_mou,
                            avg(ndays) avg_ndays,
                            avg(data_mb) avg_data_mb,
                            avg(data_mou) avg_data_mou
                    from temp_median_subcate
                    group by 1,2,3,4
            ) a
            left join {tb_mst_subcate} b
                    on a.app_cate_id = b.app_cate_id
                    and a.app_subcate_id = b.app_subcate_id
), temp_idx_subcate as (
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
                    from subcate_monthly a
                    left join median_base_subcate b
                            on a.app_cate_id = b.app_cate_id
                            and a.app_subcate_id = b.app_subcate_id
                            and a.acct_type_cd = b.acct_type_cd
                            and a.mnth_id = b.mnth_id
                            --and a.source = b.source
                    ) a
)
select
    a.mnth_id,
    a.subr_id,
    a.acct_type_cd,
    a.app_cate_id,
    a.app_subcate_id,
    a.ndays,
    a.data_mb,
    a.data_mou,
    a.data_mb_idx,
    a.data_mou_idx,
    a.ndays_idx,
    (a.data_mb_idx * b.w_mb) + (a.data_mou_idx * b.w_dur) + (a.ndays_idx * b.w_freq) idx,
    b.app_cate,
    b.app_subcate
from temp_idx_subcate a
left join {tb_mst_subcate} b
    on a.app_cate_id = b.app_cate_id
    and a.app_subcate_id = b.app_subcate_id
'''.format(tb_lstyle_idx_subcate=tb_lstyle_idx_subcate, tb_lstyle_daily=tb_lstyle_daily, tb_lstyle_daily_z_score=tb_lstyle_daily_z_score, tb_mst_subcate=tb_mst_subcate))