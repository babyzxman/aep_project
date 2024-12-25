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

dt= sys.argv[0]
from connection import dmtuser,dmtpass,dmturl
###################################
	 

query_acs = """
        (
        select subQ.*  
        from (
		SELECT MOD(CUST_KEY,9) AS PARTITION_COL 
		,CUST_KEY
        ,lower(rawtohex(standard_hash(concat(concat('240079#DataMonetiz@tion',lower(IDNT_NBR)),utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(lower(IDNT_NBR))) )) ,'SHA256'))) AS HASH_IDNT_NBR
		FROM TEDWACSAPPO.DIM_CUST WHERE IDNT_NBR IS NOT NULL AND LENGTH(IDNT_NBR) > 0
	     ) subQ
        ) oracle_table
"""
 
df_acs = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url','jdbc:oracle:thin:@//10.94.154.210:1530/TDWPRD') \
    .option('dbtable',query_acs) \
    .option('user','EDWDPAPPR') \
    .option('password','W7XagprJb#yKsFQM9SeU') \
    .option("partitionColumn", "PARTITION_COL") \
    .option("lowerBound", "0") \
    .option("upperBound", "9") \
    .option("numPartitions", "10") \
    .option("fetchsize", 100000) \
    .load()



df_acs.write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDWPRD/TEDWACSAPPO/TRU_DIM_CUST")