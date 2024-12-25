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
from connection import prduser,prdpass,prdurl
###################################
	 

query = """
        (
        select subs.*  
        from    (
                SELECT /*+ parallel(4) */ MOD(COALESCE(CUST_ACCT_KEY,0),99)  AS PARTITION_COL, t1.* 
                from TEDWACSAPPO.FCT_PYMT t1
                ) subs
        ) oracle_table
"""

df_fct = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url',prdurl) \
    .option('dbtable',query) \
    .option('user',prduser) \
    .option('password',prdpass) \
    .option("partitionColumn", "PARTITION_COL") \
    .option("lowerBound", "0") \
    .option("upperBound", "99") \
    .option("numPartitions", "100") \
    .option("fetchsize", 100000) \
    .load()


df_fct.write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/TEDWACSAPPO/TRU_FCT_PYMT")

