from pyspark import SparkContext, SparkConf
from pyspark.sql import functions as F
from pyspark.sql import *
from pyspark.sql.functions import regexp_replace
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
    .getOrCreate()

## Register Function Encrypt Data
spark.udf.registerJavaFunction("secureprotect", "com.dtac.aep.pyspark.udf.SecureProtect")
## Register Function Decrypt Data
spark.udf.registerJavaFunction("secureaccess", "com.dtac.aep.pyspark.udf.SecureAccess")

#dt= sys.argv[0]
from connection import dmtuser,dmtpass,dmturl
###################################

columns_to_encrypt = ["REF_RESRE_NBR"]

query = """
        (
        select subs.*  
        from (SELECT /*+ parallel(2) */ MOD(COALESCE(PROD_KEY,0),9)  AS PARTITION_COL, t1.REF_RESRE_NBR from COMMONAPPO.DIM_PROD_MOL t1 ) subs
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
    .option("upperBound", "9") \
    .option("numPartitions", "10") \
    .option("fetchsize", 100000) \
    .load()

for col_name in columns_to_encrypt:
    df_fct = df_fct.withColumn(col_name, regexp_replace(col_name, r"^0", "66"))
    df_fct = df_fct.withColumn(col_name+"_ENCRYPT", F.expr("secureprotect('AlphaNumeric',{col})".format(col=col_name)))

df_fct.repartition(100) \
        .write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/COMMONAPPO/DIM_MSISDN_ENCRYPT")