from pyspark import SparkContext, SparkConf
from pyspark.sql import *
import sys
import os

sys.path.append('/gfs_landing1/dtac/OLAP/spark_engine/utils')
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
from connection import dmtuser,dmtpass,dmturl
###################################
	 

query = """
        (
        select  subs.*  
        from    (
                SELECT  /*+ parallel(2) */ MOD(COALESCE(BC_ACCT_NBR,0),9)  AS PARTITION_COL, t1.* 
                FROM    DDAACSAPPO.FCT_ARM_BCKT_M t1 
                WHERE   AS_OF_MTH_KEY = TO_NUMBER(TO_CHAR(add_months(trunc(sysdate,'mm'),-1), 'YYYYMM'))
        ) subs
        ) oracle_table
"""

 
df_Agg = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url',dmturl) \
    .option('dbtable',query) \
    .option('user',dmtuser) \
    .option('password',dmtpass) \
    .option("partitionColumn", "PARTITION_COL") \
    .option("lowerBound", "0") \
    .option("upperBound", "9") \
    .option("numPartitions", "10") \
    .option("fetchsize", 100000) \
    .load()


df_Agg.repartition(100) \
        .write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/DDAACSAPPO/FCT_ARM_BCKT_M")
