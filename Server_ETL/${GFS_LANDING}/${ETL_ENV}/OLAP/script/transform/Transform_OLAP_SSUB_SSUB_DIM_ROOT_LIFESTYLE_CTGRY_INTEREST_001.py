#######################################################################
#  Script               :  Transform_OLAP_SSUB_SSUB_INTEREST_LIFESTYLE_001.py
#  Project              :  Data Monetization
#  Process name         :  SSUB_SSUB_INTEREST_LIFESTYLE
#  Team                 :  Data Monetization
#  Developer            :  Phuwasit Chokwiriyadit
#  SA                   :  Warnnaphorn Suksuganjana, Apipa Koksuntia
#  Description          :  SSUB MONTHLY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_STAGE}.INTEREST_LIFESTYLE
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

app_name='interest_lifestyle_data_aggregation' #argv[0]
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


#INTEREST_LIFESTYLE
spark.sql('''
with temp_final as ( 
   select
          mnth_id,
          subr_id,
          curr_sbscrpn_id,
          cal_index,
          interest,
          idx,
          ndays
   from (
          select 
                 a.mnth_id,
                 a.subr_id,
                 a.curr_sbscrpn_id,
                 trim(b.interest_app_ctgry_nm) as cal_index,
                 trim(b.interest_app_grp_nm) as interest,
                 a.idx,
                 a.ndays,
                 row_number() over (partition by a.subr_id, a.curr_sbscrpn_id, trim(b.interest_app_ctgry_nm) order by idx desc) row_no
          from {tb_lstyle_idx_subcate} a 
          inner join {tb_mst_subcate} b
                  on a.app_cate_id = b.app_ctgry_cd 
                 and a.app_subcate_id = b.app_sub_ctgry_cd
                 and b.interest_app_ctgry_nm <> ''
          where a.mnth_id = {mnth_id} --current month
            and trim(b.interest_app_ctgry_nm) <> ''
            and a.idx > 0
   ) a 
   where row_no = 1

   union all 

   select 
          a.mnth_id,
          a.subr_id,
          a.curr_sbscrpn_id,
          trim(b.interest_app_ctgry_nm) as cal_index,
          trim(b.interest_app_grp_nm) as interest,
          a.idx,
          a.ndays
   from {tb_lstyle_idx_cate} a 
   inner join {tb_mst_cate} b 
           on a.app_cate_id = b.app_ctgry_cd 
          and b.interest_app_ctgry_nm <> ''
   where a.mnth_id = {mnth_id} --current month
     and trim(b.interest_app_ctgry_nm) <> ''
     and a.idx > 0
),
idf as ( 
    select 
            a.mnth_id,
            a.cal_index,
            a.sub,
            log10(b.ttl_sub / a.sub) idf
    from (
            select 
                    mnth_id,
                    cal_index,
                    1 key,
                    count(distinct subr_id) sub
            from temp_final a
            where a.mnth_id = {mnth_id} --current month
            and idx > 1.5
            group by 1,2,3
            ) a
    left join (
            select 
                    1 key,
                    count(distinct subr_id) ttl_sub
            from {tb_lstyle_daily}
            group by 1
    ) b  
    on a.key = b.key 
),
find_final_idf as (
    select 
            a.mnth_id,
            a.subr_id,
            a.curr_sbscrpn_id,
            a.interest,
            a.idx * greatest(least(b.idf,1),0.3) final_idx
    from temp_final a
    inner join idf b
            on a.cal_index = b.cal_index
            and a.mnth_id = b.mnth_id
),
find_interest as (
    select 
            mnth_id,
            subr_id,
            curr_sbscrpn_id,
            interest,
            row_number() over (partition by subr_id, curr_sbscrpn_id order by final_idx desc) row_no
    from (
            select       
                    mnth_id,
                    subr_id,
                    curr_sbscrpn_id,
                    interest,
                    final_idx,
                    row_number() over (partition by subr_id, curr_sbscrpn_id, interest order by final_idx desc) row_no
            from find_final_idf
            ) a
    where row_no = 1
)
INSERT OVERWRITE TABLE {tb_dim_root_lifestyle_ctgry_interest} PARTITION (par_key)
select 
    mnth_id as key_mth,
    subr_id as root_id,
    curr_sbscrpn_id as ref_prod_key,
    'DTN' src,
    max(case when row_no = 1 then interest end) interest_rank1,
    max(case when row_no = 2 then interest end) interest_rank2,
    max(case when row_no = 3 then interest end) interest_rank3,
    max(case when row_no = 4 then interest end) interest_rank4,
    max(case when row_no = 5 then interest end) interest_rank5,
    current_timestamp() as loaddate,
    mnth_id as par_key
from find_interest
group by 1,2,3,4
'''.format(tb_dim_root_lifestyle_ctgry_interest=tb_dim_root_lifestyle_ctgry_interest, tb_lstyle_idx_cate=tb_lstyle_idx_cate, tb_lstyle_idx_subcate=tb_lstyle_idx_subcate, tb_mst_cate = tb_mst_cate, tb_mst_subcate=tb_mst_subcate, tb_lstyle_daily=tb_lstyle_daily, mnth_id=mnth_id))