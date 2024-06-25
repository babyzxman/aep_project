from pyspark import SparkContext, SparkConf
from pyspark.sql import *
import sys
import os

sys.path.append('/gfs_landing1/dtac/OLAP/spark_engine_test/utils')
import connectionS3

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
from connection import dmturl,dmtuser,dmtpass
###################################

query = """
        (
        select subs.*  
        from (SELECT /*+ parallel(2) */ MOD(COALESCE(AREA_SID,0),9)  AS PARTITION_COL, t1.* from CDSAPPO.DIM_TDS_AREA_CCAATT t1) subs
        ) oracle_table
"""

df_dimCca = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url',dmturl) \
    .option('dbtable',query) \
    .option('user',dmtuser) \
    .option('password',dmtpass) \
    .option("fetchsize", 100000) \
    .load()


df_dimCca.write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/CDSAPPO/TRU_DIM_TDS_AREA_CCAATT_CDS")
