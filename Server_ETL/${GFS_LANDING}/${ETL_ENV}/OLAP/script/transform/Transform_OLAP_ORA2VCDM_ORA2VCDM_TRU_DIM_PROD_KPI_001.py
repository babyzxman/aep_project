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
from connection import dmtuser,dmtpass,dmturl
###################################
	 

query = """
        (
        select subs.*  
        from (SELECT /*+ parallel(4) */ MOD(COALESCE(PROD_KEY,0),39)  AS PARTITION_COL, t1.* from COMMONAPPO.DIM_PROD_KPI t1 
  	WHERE   t1.PAR_KEY = TO_NUMBER(TO_CHAR(SYSDATE, 'YYYYMMDD')) - 3
        ) subs
        ) oracle_table
"""

 
df_fct = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url',dmturl) \
    .option('dbtable',query) \
    .option('user',dmtuser) \
    .option('password',dmtpass) \
    .option("partitionColumn", "PARTITION_COL") \
    .option("lowerBound", "0") \
    .option("upperBound", "39") \
    .option("numPartitions", "40") \
    .option("fetchsize", 100000) \
    .load()


#df_fct.repartition(100) \
#         .write.mode("overwrite") \
#         .option("compression", "snappy") \
#         .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/COMMONAPPO/TRU_DIM_PROD_KPI")

df_fct.write.mode("overwrite").option("compression", "snappy")\
      .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/COMMONAPPO/TRU_DIM_PROD_KPI")
#df_fct.repartition(100) \
#        .write.mode("overwrite") \
#        .option("compression", "snappy") \
#        .parquet("hdfs:///user/aepuser/temp/TRU_DIM_PROD_KPI")
