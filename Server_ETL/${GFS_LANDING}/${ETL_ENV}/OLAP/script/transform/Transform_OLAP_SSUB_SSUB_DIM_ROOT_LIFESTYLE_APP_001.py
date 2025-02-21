#######################################################################
#  Script               :  Transform_OLAP_SSUB_SSUB_APP_IDX_LIFESTYLE_001.py
#  Project              :  Data Monetization
#  Process name         :  SSUB_SSUB_APP_IDX_LIFESTYLE
#  Team                 :  Data Monetization
#  Developer            :  Phuwasit Chokwiriyadit
#  SA                   :  Warnnaphorn Suksuganjana, Apipa Koksuntia
#  Description          :  SSUB MONTHLY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_STAGE}.APP_IDX_LIFESTYLE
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

app_name='app_idx_lifestyle_data_aggregation' #argv[0]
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


#APP_IDX_LIFESTYLE
spark.sql('''
INSERT OVERWRITE TABLE {tb_dim_root_lifestyle_app} PARTITION (par_key)
select  
       mnth_id as key_mth,
       subr_id as root_id,
       curr_sbscrpn_id as ref_prod_key,
       'DTN' src,
       acct_type_cd as post_ind,
       max(case when column_nm = 'AGODA' then idx else 0 end) app_agoda_score,
       max(case when column_nm = 'AIRASIA' then idx else 0 end) app_airasia_score,
       max(case when column_nm = 'AIRBNB' then idx else 0 end) app_airbnb_score,
       max(case when column_nm = 'AIRPAY' then idx else 0 end) app_airpay_score,
       max(case when column_nm = 'AIS' then idx else 0 end) app_ais_score,
       max(case when column_nm = 'ALIPAY' then idx else 0 end) app_alipay_score,
       max(case when column_nm = 'BANGKOKBANK' then idx else 0 end) app_bangkokbank_score,
       max(case when column_nm = 'BEETALK' then idx else 0 end) app_beetalk_score,
       max(case when column_nm = 'BOOKING' then idx else 0 end) app_booking_score,
       max(case when column_nm = 'BURGERKING' then idx else 0 end) app_burgerking_score,
       max(case when column_nm = 'CALLOFDUTY' then idx else 0 end) app_callofduty_score,
       max(case when column_nm = 'CITIBANK' then idx else 0 end) app_citibank_score,
       max(case when column_nm = 'COURSERA' then idx else 0 end) app_coursera_score,
       max(case when column_nm = 'DTAC' then idx else 0 end) app_dtac_score,
       max(case when column_nm = 'EATIGO' then idx else 0 end) app_eatigo_score,
       max(case when column_nm = 'FACEBOOK' then idx else 0 end) app_facebook_score,
       max(case when column_nm = 'FACETIME' then idx else 0 end) app_facetime_score,
       max(case when column_nm = 'MESSENGER' then idx else 0 end) app_messenger_score,
       max(case when column_nm = 'FREEFIRE' then idx else 0 end) app_freefire_score,
       max(case when column_nm = 'GRAB' then idx else 0 end) app_grab_score,
       max(case when column_nm = 'GSB' then idx else 0 end) app_gsb_score,
       max(case when column_nm = 'IKEA' then idx else 0 end) app_ikea_score,
       max(case when column_nm = 'INSTAGRAM' then idx else 0 end) app_instagram_score,
       max(case when column_nm = 'IQIYI' then idx else 0 end) app_iqiyi_score,
       max(case when column_nm = 'JD CENTRAL' THEN idx else 0 end) app_jd_central_score,
       max(case when column_nm = 'JOBSDB' then idx else 0 end) app_jobsdb_score,
       max(case when column_nm = 'JOOX' then idx else 0 end) app_joox_score,
       max(case when column_nm = 'KASIKORNBANK' then idx else 0 end) app_kasikornbank_score,
       max(case when column_nm = 'KFC' then idx else 0 end) app_kfc_score,
       max(case when column_nm = 'KHAOSOD' then idx else 0 end) app_khaosod_score,
       max(case when column_nm = 'KIATNAKINBANK' then idx else 0 end) app_kiatnakinbank_score,
       max(case when column_nm = 'KRUNGSRI' then idx else 0 end) app_krungsri_score,
       max(case when column_nm = 'KTB' then idx else 0 end) app_ktb_score,
       max(case when column_nm = 'LALAMOVE' then idx else 0 end) app_lalamove_score,
       max(case when column_nm = 'LAZADA' then idx else 0 end) app_lazada_score,
       max(case when column_nm = 'LINE' then idx else 0 end) app_line_score,
       max(case when column_nm = 'LINETV' then idx else 0 end) app_linetv_score,
       max(case when column_nm = 'LINEMAN' then idx else 0 end) app_lineman_score,
       max(case when column_nm = 'LINKEDIN' then idx else 0 end) app_linkedin_score,
       max(case when column_nm = 'MCDONALD' then idx else 0 end) app_mcdonald_score,
       max(case when column_nm = 'MOBILELEGENDS' then idx else 0 end) app_mobilelegends_score,
       max(case when column_nm = 'MORCHANA' then idx else 0 end) app_morchana_score,
       max(case when column_nm = 'MYAIS' then idx else 0 end) app_myais_score,
       max(case when column_nm = 'NETFLIX' then idx else 0 end) app_netflix_score,
       max(case when column_nm = 'NIKE' then idx else 0 end) app_nike_score,
       max(case when column_nm = 'OFFICE' then idx else 0 end) app_office_score,
       max(case when column_nm = 'ONE31' then idx else 0 end) app_one31_score,
       max(case when column_nm = 'PANTIP' then idx else 0 end) app_pantip_score,
       max(case when column_nm = 'PAOTANG' then idx else 0 end) app_paotang_score,
       max(case when column_nm = 'THEPIZZACOMPANY' then idx else 0 end) app_thepizzacompany_score,
       max(case when column_nm = 'PUBG' then idx else 0 end) app_pubg_score,
       max(case when column_nm = 'QQ' then idx else 0 end) app_qq_score,
       max(case when column_nm = 'RAGNAROK' then idx else 0 end) app_ragnarok_score,
       max(case when column_nm = 'ROV' then idx else 0 end) app_rov_score,
       max(case when column_nm = 'SCB' then idx else 0 end) app_scb_score,
       max(case when column_nm = 'SETTRADE' then idx else 0 end) app_settrade_score,
       max(case when column_nm = 'SHOPEE' then idx else 0 end) app_shopee_score,
       max(case when column_nm = 'SKOOTAR' then idx else 0 end) app_skootar_score,
       max(case when column_nm = 'SPEEDDRIFTERS' then idx else 0 end) app_speeddrifters_score,
       max(case when column_nm = 'SPOTIFY' then idx else 0 end) app_spotify_score,
       max(case when column_nm = 'TAOBAO' then idx else 0 end) app_taobao_score,
       max(case when column_nm = 'THAIRATH' then idx else 0 end) app_thairath_score,
       max(case when column_nm = 'THEASIANPARENT' then idx else 0 end) app_theasianparent_score,
       max(case when column_nm = 'TIKTOK' then idx else 0 end) app_tiktok_score,
       max(case when column_nm = 'TINDER' then idx else 0 end) app_tinder_score,
       max(case when column_nm = 'TRUEISERVICE' then idx else 0 end) app_trueiservice_score,
       max(case when column_nm = 'TRUEID' then idx else 0 end) app_trueid_score,
       max(case when column_nm = 'TRUEMONEY' then idx else 0 end) app_truemoney_score,
       max(case when column_nm = 'TTB' then idx else 0 end) app_ttb_score,
       max(case when column_nm = 'TWITCH' then idx else 0 end) app_twitch_score,
       max(case when column_nm = 'TWITTER' then idx else 0 end) app_twitter_score,
       max(case when column_nm = 'VIU' then idx else 0 end) app_viu_score,
       max(case when column_nm = 'WECHAT' then idx else 0 end) app_wechat_score,
       max(case when column_nm = 'WETV' then idx else 0 end) app_wetv_score,
       max(case when column_nm = 'WHATSAPP' then idx else 0 end) app_whatsapp_score,
       max(case when column_nm = 'WONGNAI' then idx else 0 end) app_wongnai_score,
       max(case when column_nm = 'YOUTUBE' then idx else 0 end) app_youtube_score,
       current_timestamp() as loaddate,
       mnth_id as par_key
from (
       select 
              a.key_mth as mnth_id,
              a.root_id as subr_id,
              a.ref_prod_key as curr_sbscrpn_id,
              a.post_ind as acct_type_cd,
              trim(b.app_ctgry_nm) as column_nm,
              a.app_score as idx
       from {tb_lstyle_idx_app_selected} a 
       inner join {tb_col_name} b --lstyle_column.csv
               on trim(a.app_nm)=trim(b.app_ctgry_nm) and trim(b.level)='app' --on a.app_nm = b.column_nm
              --and b.level = 'app'
       where a.key_mth = {mnth_id} --current month
) a
group by 1,2,3,4,5
'''.format(tb_dim_root_lifestyle_app=tb_dim_root_lifestyle_app, tb_lstyle_idx_app_selected=tb_lstyle_idx_app_selected, tb_col_name=tb_col_name, mnth_id=mnth_id))