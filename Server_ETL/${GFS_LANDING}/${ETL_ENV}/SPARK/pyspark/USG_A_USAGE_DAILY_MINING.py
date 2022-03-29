
from pyspark import SparkContext, SparkConf
from pyspark.sql.session import SparkSession
from pyspark.sql.types import DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *

import sys

app_name = sys.argv[0]

conf = SparkConf().setAppName(app_name)
sc = SparkContext().getOrCreate(conf)

spark = HiveContext(sc)
spark.setConf("hive.exec.dynamic.partition", "true")
spark.setConf("hive.exec.dynamic.partition.mode", "nonstrict")
spark.setConf("spark.sql.session.timeZone", "UTC")
spark.setConf("spark.driver.extraJavaOptions","-Duser.timezone=GMT") 
spark.setConf("spark.executor.extraJavaOptions","-Duser.timezone=GMT") 

yyyy=sys.argv[1][0:4]
mm=sys.argv[1][4:6]
dd=sys.argv[1][6:8]
data_date = yyyy+'-'+mm+'-'+dd

target = 'DTPVTT.TEMP_BS_USG_OUTG_TXN_MNTH'

df=spark.sql("""
INSERT OVERWRITE TABLE DTPHTC.USG_A_USAGE_DAILY_MINING PARTITION(DATA_DT='{}')
SELECT      Month_ID 
	   ,Week_ID 
           ,NTWK_ACTY_START_DT
           ,CHRGD_SBSCRPN_ID
	   ,origng_srvc_num_val
	   ,origng_hm_ntwk_opr_id
	   ,trmng_accs_meth_id
	   ,trmng_sbscrpn_id
	   ,trmng_hm_ntwk_opr_id
	   ,ORIGNG_CELL_SITE_ID
	   ,WKND_FLG
	   ,CALL_NATION
	   ,CALL_TYPE_GRP
	   ,NTWK_ACTY_PATH_TYPE_CD
	   ,ntwk_acty_dirctn_cd
	   ,TXN_FLG
	   ,SNA_FLG   
	   ,MAX(NTWK_ACTY_START_DTTM) - interval 7 hours AS LST_CALL_DTTM
	   ,SUM(NCALL) AS NCALL
	   ,SUM(NTWK_ACTY_CHRG_DEBT_AMT) AS NTWK_ACTY_CHRG_DEBT_AMT
	   ,SUM(NTWK_ACTY_CHRG_AMT_MAIN) AS NTWK_ACTY_CHRG_AMT_MAIN
	   ,SUM(DUR_MEAS) AS DUR_MEAS
	   ,SUM(MOU)      AS MOU
	   ,SUM(DURN)     AS SUM_DURN
           ,SUM(TTL_DATA_VOL_NUM) AS TTL_DATA_VOL_NUM
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 1 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_1_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 2 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_2_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 3 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_3_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 4 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_4_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 5 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_5_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 6 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_6_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 7 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_7_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 8 THEN DURN ELSE 0 END) AS OUTG_VC_PERD_8_ACTL_DUR
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 1 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_1_CNT
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 2 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_2_CNT
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 3 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_3_CNT
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 4 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_4_CNT
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 5 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_5_CNT
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 6 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_6_CNT
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 7 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_7_CNT
	   ,SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PERIOD = 8 THEN NCALL ELSE 0 END) AS OUTG_VC_PERD_8_CNT
	   ,SUM(CASE WHEN CALL_NATION = 'Domestic' AND CALL_TYPE_GRP = 'Voice' AND MOU <= 1 			     THEN 1 ELSE 0 END) AS DOM_OUTG_VC_SHORT_CNT
	   ,SUM(CASE WHEN CALL_NATION = 'Domestic' AND CALL_TYPE_GRP = 'Voice' AND MOU  > 1  AND MOU <= 3  THEN 1 ELSE 0 END) AS DOM_OUTG_VC_NORM_CNT
	   ,SUM(CASE WHEN CALL_NATION = 'Domestic' AND CALL_TYPE_GRP = 'Voice' AND MOU  > 3 			     THEN 1 ELSE 0 END) AS DOM_OUTG_VC_LONG_CNT

FROM (select
      to_date(last_day(ntwk_acty_start_dttm)) as month_id
	 ,to_date(date_add(ntwk_acty_start_dttm , 7 - dayofweek(ntwk_acty_start_dttm)))  as Week_ID
	 ,NTWK_ACTY_START_DT
	 ,NTWK_ACTY_START_DTTM
	 ,CHRGD_SBSCRPN_ID
	 ,origng_srvc_num_val
	 ,origng_hm_ntwk_opr_id
	 ,trmng_accs_meth_id
	 ,trmng_sbscrpn_id
	 ,trmng_hm_ntwk_opr_id
	 ,ORIGNG_CELL_SITE_ID
	 ,CALL_NATION
	 ,CALL_TYPE_GRP
	 ,NTWK_ACTY_PATH_TYPE_CD
	 ,ntwk_acty_dirctn_cd
	 ,CASE WHEN USG_SRVC_PROD_NM NOT IN 
				('Voice Free Call', 
				 'Voice Special No.', 
				 'TOT Short No.', 
				 'DTAC Short No.(Local Call)', 
				 'DTAC Short No.(Flat Rate)', 
				 'Free Short Number', 'USSD', 
				 'E-Refill 1850', 
				 'Voice mail', 
				 'dtac Special No.', 
				 'Voice-Other') THEN 1 ELSE 0 END AS TXN_FLG
	 ,CASE WHEN CALL_TYPE_GRP <> 'MMS'  
				AND BLL_CYCL_ID IS NOT NULL 
				AND NTWK_ACTY_DIRCTN_CD <> 3  
		        AND USG_SRVC_PROD_NM NOT IN 
				('Voice Free Call', 
				 'Voice Special No.', 
				 'TOT Short No.', 
				 'DTAC Short No.(Local Call)', 
				 'DTAC Short No.(Flat Rate)', 
				 'Free Short Number', 
				 'SMS Special No.', 
				 'SMS - Special No.', 
				 'USSD', 'E-Refill 1850', 
				 'SMS to App.', 'SMS from App.', 
				 'Voice mail', 
				 'dtac Special No.', 
				 'SMS-Other', 
				 'Voice-Other', 
				 'SMS IDD Delivery Report', 
				 'SMS at site')
		THEN 1 ELSE 0    END  AS SNA_FLG
	 ,CASE WHEN dayofweek(NTWK_ACTY_START_DTTM) IN (1, 7) THEN 1 ELSE 0 END  AS WKND_FLG
         ,CASE WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 9 AND 11 THEN 1
		   WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 12 AND 14 THEN 2
		   WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 15 AND 17 THEN 3
		   WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 18 AND 20 THEN 4
		   WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 21 AND 23 THEN 5
		   WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 0 AND 2 THEN 6
		   WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 3 AND 5 THEN 7
		   WHEN HOUR(NTWK_ACTY_START_DTTM) BETWEEN 6 AND 8 THEN 8
		   END AS PERIOD	
	 ,NCALL
	 ,NTWK_ACTY_CHRG_DEBT_AMT
	 ,NTWK_ACTY_CHRG_AMT_MAIN
	 ,DUR_MEAS
	 ,CASE WHEN  DUR_UOM_CD = 'Items'  THEN DUR_MEAS 
	  	   ELSE  CEIL(COALESCE(DUR_MEAS,0) / 60.0000) END AS MOU
	 ,CASE WHEN DUR_UOM_CD = 'Second' THEN DUR_MEAS/60 WHEN DUR_UOM_CD = 'Items' THEN DUR_MEAS ELSE 0 END AS DURN
	 ,TTL_DATA_VOL_NUM
from DTPHTC.USG_A_USAGE_DAILY 
where data_dt = '{}'
and CALL_TYPE_GRP IN ('Voice', 'SMS', 'MMS' ,'DATA')
and CALL_NATION IN ('Domestic', 'International')
and coalesce(adjustment_flag,0) = 0
and coalesce(ntwrk_acty_rerated_ind,0) = 0
and CHRGD_SBSCRPN_ID is not null 
-- and ntwk_acty_dirctn_cd <> '2'
 ) CDR
 GROUP BY 
    Month_ID
   ,Week_ID
   ,NTWK_ACTY_START_DT
   ,CHRGD_SBSCRPN_ID
   ,origng_srvc_num_val
   ,origng_hm_ntwk_opr_id
   ,trmng_accs_meth_id
   ,trmng_sbscrpn_id
   ,trmng_hm_ntwk_opr_id
   ,ORIGNG_CELL_SITE_ID
   ,WKND_FLG
   ,CALL_NATION
   ,CALL_TYPE_GRP
   ,NTWK_ACTY_PATH_TYPE_CD
   ,ntwk_acty_dirctn_cd 	
   ,TXN_FLG
   ,SNA_FLG   
""".format(data_date,data_date))

target_schema = target.split('.')[0]
target_table = target.split('.')[1]


opt_out={}
opt_out['db']='aepproddb'
opt_out['user']='aepvuser'
opt_out['password']='@Mar_2020'
opt_out['host']='10.94.166.101'
opt_out['dbschema']=target_schema
opt_out['table']=target_table
opt_out['hdfs_url']='hdfs://dtacprodnamenode/user/aepuser/temp'
opt_out['web_hdfs_url']='webhdfs://dtacprodnamenode/user/aepuser/temp'


#df.write.format("com.vertica.spark.datasource.DefaultSource").options(**opt_out). mode("overwrite").save()


