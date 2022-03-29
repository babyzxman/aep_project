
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



sql_file = sys.argv[1]


#df_sql_file = sc.textFile("file:///gfs_landing1/dtac/SPARK/pyspark/"+sql_file)


df_sql_file = sc.textFile("file:///gfs_landing1/dtac/OLAP/script/transform/Transform_OLAP_IIC_IC_USAGE_DAILY_001.sql")

df_sql_file.saveAsTextFile("test_read_sql_file")




