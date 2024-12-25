from pyspark import SparkContext, SparkConf
from pyspark.sql import *
import sys
import os

sys.path.append('/gfs_landing1/dtac/OLAP/spark_engine/utils')
import connectionS3

# spark=SparkSession.builder \
#     .appName("ORACLE2S3") \
#     .config("spark.hadoop.fs.s3a.impl", "org.apache.hadoop.fs.s3a.S3AFileSystem") \
#     .config("spark.hadoop.fs.s3a.path.style.access","true") \
#     .config("spark.hadoop.fs.s3a.access.key",os.environ.get("ACCESS_KEY")) \
#     .config("spark.hadoop.fs.s3a.secret.key",os.environ.get("SECRET_KEY")) \
#     .config("spark.hadoop.fs.s3a.endpoint", "https://dataagora.dtacnetwork.co.th:9000") \
#     .config("spark.hadoop.fs.s3a.buffer.dir", "/spark5/tmp/hadoop-aepuser/s3a/") \
#     .config("spark.hadoop.fs.s3a.connection.establish.timeout","30") \
#     .config("spark.hadoop.fs.s3a.connection.request.timeout","60") \
#     .config("spark.hadoop.fs.s3a.connection.timeout","300") \
#     .config("spark.hadoop.fs.s3a.fast.upload", "true") \
#     .getOrCreate()

spark=SparkSession.builder \
    .appName("ORACLE2S3") \
    .config("spark.hadoop.fs.s3a.impl", "org.apache.hadoop.fs.s3a.S3AFileSystem") \
    .config("spark.hadoop.fs.s3a.path.style.access","true") \
    .config("spark.hadoop.fs.s3a.access.key",os.environ.get("ACCESS_KEY")) \
    .config("spark.hadoop.fs.s3a.secret.key",os.environ.get("SECRET_KEY")) \
    .config("spark.hadoop.fs.s3a.endpoint", "https://dataagora.dtacnetwork.co.th:9000") \
    .config("spark.hadoop.fs.s3a.buffer.dir", "/spark5/tmp/hadoop-aepuser/s3a/") \
    .getOrCreate()

#dt= sys.argv[0]
from connection import dmtuser,dmtpass,dmturl,prduser,prdpass,prdurl
###################################
	 

query_com = """
        (
        select subQ.*  
        from (SELECT /*+ parallel(2) */ MOD(COALESCE(CUST_KEY,0),9)  AS PARTITION_COL, t1.* from COMMONAPPO.DIM_CUST t1) subQ
        ) oracle_table
"""

 
df_com = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url',dmturl) \
    .option('dbtable',query_com) \
    .option('user',dmtuser) \
    .option('password',dmtpass) \
    .option("partitionColumn", "PARTITION_COL") \
    .option("lowerBound", "0") \
    .option("upperBound", "9") \
    .option("numPartitions", "10") \
    .option("fetchsize", 100000) \
    .load()

df_com.repartition(100) \
        .write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/COMMONAPPO/TRU_DIM_CUST")


query_acs = """
        (
        select subQ.*  
        from (
		SELECT MOD(CUST_KEY,9) AS PARTITION_COL 
		, CUST_KEY,lower(rawtohex(standard_hash(concat(concat('240079#DataMonetiz@tion',lower(IDNT_NBR)),utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(lower(IDNT_NBR))) )) ,'SHA256'))) AS HASH_IDNT_NBR
		FROM TEDWACSAPPO.DIM_CUST WHERE IDNT_NBR IS NOT NULL AND LENGTH(IDNT_NBR) > 0
	     ) subQ
        ) oracle_table
"""

df_acs = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url',prdurl) \
    .option('dbtable',query_acs) \
    .option('user',prduser) \
    .option('password',prdpass) \
    .option("partitionColumn", "PARTITION_COL") \
    .option("lowerBound", "0") \
    .option("upperBound", "9") \
    .option("numPartitions", "10") \
    .option("fetchsize", 100000) \
    .load()

#query_acs = """
#        (
#        select subQ.*  
#        from (SELECT /*+ parallel(2) */ MOD(COALESCE(CUST_KEY,0),9)  AS PARTITION_COL2, t1.CUST_KEY,,rawtohex(standard_hash(concat(concat('240079#DataMonetiz@tion',lower(IDNT_NBR)),utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(lower(IDNT_NBR))) )) ,'SHA256')) AS HASH_IDNT_NBR from TEDWACSAPPO.DIM_CUST t1) subQ
#        ) oracle_table
#"""
# 
#df_acs = spark.read.format('jdbc') \
#    .option('driver', 'oracle.jdbc.OracleDriver') \
#    .option('url','jdbc:oracle:thin:@//10.94.154.210:1530/TDWPRD') \
#    .option('dbtable',query_acs) \
#    .option('user','TEDWBI1APPR') \
#    .option('password','Bor!Mar#062020') \
#    .option("partitionColumn", "PARTITION_COL2") \
#    .option("lowerBound", "0") \
#    .option("upperBound", "9") \
#    .option("numPartitions", "10") \
#    .option("fetchsize", 100000) \
#    .load()
#    
## Perform a join operation
#joined_df = df_acs.join(df_com,'CUST_KEY','inner')
#df_custtrue = joined_df.select('PARTITION_COL',df_acs.CUST_KEY,'CUST_ID','CUST_NBR','CUST_TYP_CD','RLTN_CUST_KEY','CUST_CTGRY','GD','BLK_LIST','BLK_STAT','BILL_CYCLE','IDNT_NBR','IDNT_TYP','IDNT_EXP_DATE','BRTH_DATE','CUST_TITLE','CUST_FULL_NAME','CUST_STAT','GNDR','MRTL','TRUE_CARD_NO','TRUE_CARD_STAT','TRUE_CARD_EXP_DT','TRUE_CARD_UPD_DT','CORP_CUST_ID','BUS_ID','SGMNT','BU','ADDR_KEY','START_DT','END_DT','PPN_TM','UPD_TM','AE_EMP_CD','AE_EMP_NM','SYN_DATE','CUST_SIZE','IDNT_TYP_CD','CORP_CUST_GD','CUST_NATION','CUST_ANNL_INCM','SRC_TYP','HASH_IDNT_NBR')   

df_acs.write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/TEDWACSAPPO/TRU_DIM_CUST")