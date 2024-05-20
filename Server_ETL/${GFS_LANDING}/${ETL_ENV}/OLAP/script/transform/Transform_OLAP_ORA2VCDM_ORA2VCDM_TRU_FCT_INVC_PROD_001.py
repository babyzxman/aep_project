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
    .getOrCreate()

#dt= sys.argv[0]
from connection import dmtuser,dmtpass,dmturl
###################################
	 

query = """
        (
        select  subs.*  
        from    (
                SELECT  /*+ parallel(2) */ MOD(COALESCE(t1.INVC_KEY,0),9)  AS PARTITION_COL, t1.* 
                from    COMMONAPPO.FCT_INVC_PROD t1
                WHERE   (t1.UPD_TM  >= trunc(sysdate)-3 OR t1.PPN_TM >= trunc(sysdate)-3)
                ) subs
        ) oracle_table
"""

 
 
df_fct = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url','jdbc:oracle:thin:@//10.94.154.210:1521/TDMDBPR') \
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

 
# df_fct.write.mode("overwrite").format("parquet").save("s3a://datamart-landing1/SRC_DB/TDMDBPR/COMMONAPPO/TRU_FCT_INVC_PROD")
df_fct.repartition(400) \
        .write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/COMMONAPPO/TRU_FCT_INVC_PROD")
