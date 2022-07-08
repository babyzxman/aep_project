from pyspark import SparkContext, SparkConf
from pyspark.sql.session import SparkSession
from pyspark.sql.types import DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *
import sys

app_name = sys.argv[1]

conf = SparkConf().setAppName(app_name)
sc = SparkContext().getOrCreate(conf)
sc.setLogLevel("ERROR")

spark = HiveContext(sc)
spark.setConf("hive.exec.dynamic.partition", "true")
spark.setConf("hive.exec.dynamic.partition.mode", "nonstrict")
spark.setConf("spark.sql.session.timeZone", "UTC")
spark.setConf("spark.sql.autoBroadcastJoinThreshold", 100000000)
# spark.setConf("spark.sql.shuffle.partitions", 10)


execute_sql =  sys.argv[1]

spark.sql(execute_sql).show(1)


