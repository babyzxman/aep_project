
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

yyyy=sys.argv[1][0:4]
mm=sys.argv[1][4:6]
dd=sys.argv[1][6:8]
end_date = yyyy+'-'+mm+'-'+dd
start_date = yyyy+'-'+mm+'-01'

target = 'DTPVTT.TEMP_BS_USG_OUTG_TXN_MNTH'

df=spark.sql("""
SELECT  CHRGD_SBSCRPN_ID
		, DOM_OUTG_VC_SHORT_CNT
		, DOM_OUTG_VC_NORM_CNT
		, DOM_OUTG_VC_LONG_CNT
		,TUMBON_UNQ_WKND_CNT + TUMBON_UNQ_WKDY_CNT AS TUMBON_UNQ_CNT
		,TUMBON_ACTIVE_DAY_WKND_CNT +  TUMBON_ACTIVE_DAY_WKDY_CNT AS TUMBON_ACTIVE_DAY_CNT
	    ,TUMBON_UNQ_WKND_CNT
	    ,TUMBON_ACTIVE_DAY_WKND_CNT
	    ,TUMBON_UNQ_WKDY_CNT
	    ,TUMBON_ACTIVE_DAY_WKDY_CNT
FROM ( 
SELECT  CHRGD_SBSCRPN_ID
	    ,SUM(DOM_OUTG_VC_SHORT_CNT) AS DOM_OUTG_VC_SHORT_CNT
	    ,SUM(DOM_OUTG_VC_NORM_CNT) AS DOM_OUTG_VC_NORM_CNT
	    ,SUM(DOM_OUTG_VC_LONG_CNT) AS DOM_OUTG_VC_LONG_CNT
  	    ,COUNT( DISTINCT CASE WHEN (WKND_FLG = 1) AND (CELL_SITE_ID IS NOT NULL) THEN  (TRIM(NTWK_ACTY_START_DT) || '') || COALESCE(TUMBON, 'N/A_N/A_N/A') ELSE NULL END) AS TUMBON_UNQ_WKND_CNT
	    ,COUNT( DISTINCT CASE WHEN (WKND_FLG = 1) AND (CELL_SITE_ID IS NOT NULL) THEN  NTWK_ACTY_START_DT ELSE NULL END ) AS TUMBON_ACTIVE_DAY_WKND_CNT
	    ,COUNT( DISTINCT CASE WHEN (WKND_FLG = 0) AND (CELL_SITE_ID IS NOT NULL) THEN  (NTWK_ACTY_START_DT || '') || COALESCE(TUMBON, 'N/A_N/A_N/A') ELSE NULL END )AS TUMBON_UNQ_WKDY_CNT
	    ,COUNT( DISTINCT CASE WHEN (WKND_FLG = 0) AND (CELL_SITE_ID IS NOT NULL) THEN  NTWK_ACTY_START_DT ELSE NULL END )AS TUMBON_ACTIVE_DAY_WKDY_CNT
FROM 
(  
select    
	NTWK_ACTY_START_DT
	,cdr.CHRGD_SBSCRPN_ID AS CHRGD_SBSCRPN_ID
	,cdr.ORIGNG_CELL_SITE_ID AS CELL_SITE_ID
        ,WKND_FLG
	,DOM_OUTG_VC_SHORT_CNT
	,DOM_OUTG_VC_NORM_CNT
	,DOM_OUTG_VC_LONG_CNT
    	,concat_ws('_', COALESCE(MCS.TUMBON_EN,'N/A'), COALESCE(MCS.AMPHUR_EN, 'N/A') , COALESCE(MCS.PROVINCE_EN, 'N/A') )as TUMBON
from   DTPHTC.USG_A_USAGE_DAILY_MINING  cdr 
LEFT OUTER JOIN DTPHTA.MAST_CELL_SITE AS MCS
	ON cdr.ORIGNG_CELL_SITE_ID = MCS.CELL_ID
 where call_type_grp in  ('Voice', 'DATA')
 and call_nation in ('Domestic', 'International')
 and TXN_FLG = 1
 and month_id = '{}'
 and data_dt >= '{}'
 ) AS FOO
 GROUP BY  CHRGD_SBSCRPN_ID
 ) AS BAA
""".format(end_date,start_date))

target_schema = target.split('.')[0]
target_table = target.split('.')[1]


opt_out={}
opt_out['db']='aepproddb'
opt_out['user']='aepuser'
opt_out['password']='M@r_2020'
opt_out['host']='10.94.166.101'
opt_out['dbschema']=target_schema
opt_out['table']=target_table
opt_out['hdfs_url']='hdfs://dtacprodnamenode/user/aepuser/temp'
opt_out['web_hdfs_url']='webhdfs://dtacprodnamenode/user/aepuser/temp'
opt_out['KerberosHostName']='rs-aep-edw-401'

df.write.format("com.vertica.spark.datasource.DefaultSource").options(**opt_out). mode("overwrite").save()


