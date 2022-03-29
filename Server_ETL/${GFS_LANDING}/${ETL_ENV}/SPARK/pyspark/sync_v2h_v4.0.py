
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



source = sys.argv[1]
target = 'dtpv2htb.'+sys.argv[2]

source_schema = source.split('.')[0]
source_table = source.split('.')[1]

opt={}
opt['db']='aepproddb'
opt['user']='aepvuser'
opt['password']='@Mar_2020'
opt['host']='10.94.166.101'
opt['dbschema']=source_schema
opt['table']=source_table


if len(sys.argv)==4:
	condition = sys.argv[3]
	if len(sys.argv)==5:
		df=spark.read.load(format="com.vertica.spark.datasource.DefaultSource", **opt).filter(condition).select(tuple(sys.argv[4].split(',')))
	else:
		df=spark.read.load(format="com.vertica.spark.datasource.DefaultSource", **opt).filter(condition)
else:
	df=spark.read.load(format="com.vertica.spark.datasource.DefaultSource", **opt)

df.registerTempTable("tempv")

spark.sql("drop table if exists "+target)

create_str=str(df.printSchema).replace('<bound method DataFrame.printSchema of DataFrame[','create table '+target+'(' ).replace(':',' ').replace(' date,',' string,').replace(']>',')')
spark.sql(create_str)
spark.sql('insert into '+target+' select * from tempv')


