#######################################################################
#  Script               :  Transform_OLAP_SCMPGN_SCMPGN_LSTYLE_DAILY_Z_SCORE_001.py
#  Project              :  Data Monetization
#  Process name         :  SCMPGN_SCMPGN_LSTYLE_DAILY_Z_SCORE
#  Team                 :  Data Monetization
#  Developer            :  Phuwasit Chokwiriyadit
#  SA                   :  Warnnaphorn Suksuganjana, Apipa Koksuntia
#  Description          :  SCMPGN MONTHLY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_STAGE}.LSTYLE_DAILY_Z_SCORE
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

app_name='lstyle_daily_z_score_data_aggregation' #argv[0]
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


#LSTYLE_DAILY_Z_SCORE
spark.sql('''drop table if exists {tb_lstyle_daily_z_score}'''.format(tb_lstyle_daily_z_score=tb_lstyle_daily_z_score))
spark.sql('''
create table if not exists {tb_lstyle_daily_z_score} stored as parquet as
with median as ( 
       select 
              mnth_id,
              acct_type_cd,
              app_cate_id,
              app_subcate_id,
              percentile_approx(data_mb, 0.5) med_data_mb,
              percentile_approx(data_mou, 0.5) med_data_mou
       from {tb_lstyle_daily} 
       where app_cate_id is not null
         and app_subcate_id is not null
         and data_mou > 0
         and include_flg = 1
       group by 1,2,3,4
),
mad as ( 
       select 
              mnth_id,
              acct_type_cd,
              app_cate_id,
              app_subcate_id,
              percentile_approx(abs(diff_data_mb), 0.5) as mad_data_mb,
              percentile_approx(abs(diff_data_mou), 0.5) as mad_data_mou
       from ( 
              select 
                     a.mnth_id,
                     a.subr_id,
                     a.acct_type_cd,
                     a.app_cate_id,
                     a.app_subcate_id,
                     a.data_mb - b.med_data_mb diff_data_mb,
                     a.data_mou - b.med_data_mou diff_data_mou
              from {tb_lstyle_daily} a
              inner join median b
                      on a.app_cate_id = b.app_cate_id
                     and a.app_subcate_id = b.app_subcate_id
                     and a.acct_type_cd = b.acct_type_cd
              where a.app_cate_id is not null
                and a.app_subcate_id is not null
                and a.data_mou > 0
                and a.include_flg = 1
       ) a
       group by 1,2,3,4
) 
select a.*,
       (0.6745 * (a.data_mb - b.med_data_mb)) / c.mad_data_mb z_data_mb,
       (0.6745 * (a.data_mou - b.med_data_mou)) / c.mad_data_mou z_data_mou
from {tb_lstyle_daily} a 
left join median b 
       on a.app_cate_id = b.app_cate_id
      and a.app_subcate_id = b.app_subcate_id
      and a.acct_type_cd = b.acct_type_cd
left join mad c 
       on a.app_cate_id = c.app_cate_id
      and a.app_subcate_id = c.app_subcate_id
      and a.acct_type_cd = c.acct_type_cd
where a.data_mou > 0
  and a.include_flg = 1
'''.format(tb_lstyle_daily_z_score=tb_lstyle_daily_z_score, tb_lstyle_daily=tb_lstyle_daily))