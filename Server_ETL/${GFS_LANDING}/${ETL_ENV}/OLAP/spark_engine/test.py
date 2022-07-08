from pyspark import SparkConf
from pyspark.context import SparkContext
from pyspark.sql.types import DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *
import sys

app_name = sys.argv[1]

conf = SparkConf().setAppName(app_name)
spark = SparkSession.builder.appName(app_name).getOrCreate()
sc = spark.sparkContext
sc.setLogLevel("ERROR")

# spark.conf.set("spark.sql.shuffle.partitions", 10)
spark.conf.set("hive.exec.dynamic.partition", "true")
spark.conf.set("hive.exec.dynamic.partition.mode", "nonstrict")
spark.conf.set("spark.sql.session.timeZone", "UTC")
spark.conf.set("spark.sql.autoBroadcastJoinThreshold", 100000000)

sql_file =  sys.argv[1]

sql_raw =  open(sql_file, "r").read()

sql_list = sql_raw.split(';')

for sql in sql_list:
	execute_sql = sql.strip()
	if not (execute_sql == '' or execute_sql.lower().startswith('invalidate')):
		spark.sql(execute_sql)


