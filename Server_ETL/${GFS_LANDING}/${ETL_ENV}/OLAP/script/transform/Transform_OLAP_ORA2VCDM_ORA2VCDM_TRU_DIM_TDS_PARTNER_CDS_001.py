from pyspark import SparkContext, SparkConf
from pyspark.sql.session import SparkSession
from pyspark.sql.types import DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *
from pyspark import sql
import sys
import os



spark = SparkSession.builder \
    .appName("oracle2s3") \
    .config("spark.hadoop.fs.s3a.impl", "org.apache.hadoop.fs.s3a.S3AFileSystem") \
    .config("spark.hadoop.fs.s3a.path.style.access","true") \
    .config("spark.hadoop.fs.s3a.access.key", "FS5RZIGMH94EHAKJ2TILHR2U102SJFESFS0KWAT6FHMHH6QQHT1S2PUI55TH5TOTXDQ0Q77QF3YS59XWYPHL7A4HN7CH24SDS0L") \
    .config("spark.hadoop.fs.s3a.secret.key", "V33AKYBDDT90BJVOUBK") \
	.config("spark.hadoop.fs.s3a.endpoint", "https://dataagora.dtacnetwork.co.th:9000") \
    .getOrCreate()
	 

# query = """
#         (select /*+ PARALLEL(2) */ ROW_NUMBER() OVER(ORDER BY TMN_KEY) AS ROW_NUM, P.*  from COMMONAPPO.DIM_TDS_PARTNER ) oracle_table
# """

query = """
        (
        select subs.*  
        from (SELECT /*+ parallel(4) */ MOD(COALESCE(PARTNER_SID,0),39)  AS PARTITION_COL, t1.* from CDSAPPO.DIM_TDS_PARTNER t1) subs
        ) oracle_table
"""


df_fct = spark.read.format('jdbc') \
    .option('driver', 'oracle.jdbc.OracleDriver') \
    .option('url','jdbc:oracle:thin:@//10.94.154.210:1521/TDMDBPR') \
    .option('dbtable',query) \
    .option('user','TEDWBI1APPR') \
    .option('password','WSR4Kr96aG8Q#2Cq7bPt') \
    .option("partitionColumn", "PARTITION_COL") \
    .option("lowerBound", "0") \
    .option("upperBound", "39") \
    .option("numPartitions", "40") \
    .option("fetchsize", 100000) \
    .load()

 
# df_fct.write.mode("overwrite").format("parquet").save("s3a://datamart-landing1/SRC_DB/TDMDBPR/CDSAPPO/TRU_DIM_TDS_PARTNER_CDS")
df_fct.repartition(400) \
        .write.mode("overwrite") \
        .option("compression", "snappy") \
        .parquet("s3a://datamart-landing1/SRC_DB/TDMDBPR/CDSAPPO/TRU_DIM_TDS_PARTNER_CDS")

