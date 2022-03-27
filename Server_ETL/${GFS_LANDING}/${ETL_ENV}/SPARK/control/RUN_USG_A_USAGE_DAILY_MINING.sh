#!/bin/ksh

#
# use : ksh run_sync_v2h.sh source_vertica_table(with shema name) target_hadoop_table(with out schema name)
#
# sample: ksh run_sync_v2h.sh  DTPVTB.DWB_NTWRK_IC  DWB_NTWRK_IC
#
# target schema will be fixed to DTPV2HTB
#

business_date=${1}


spark-submit --jars /gfs_landing1/dev/vertica/SparkConnector/lib/vertica-jdbc-9.2.1-0.jar,/gfs_landing1/dev/vertica/SparkConnector/lib/vertica-spark2.1_scala2.11.jar \
--master yarn \
--deploy-mode cluster \
--conf spark.sql.parquet.int96TimestampConversion=false \
 --num-executors 10 \
 --executor-memory 70g \
 --executor-cores 7 \
 --driver-memory 70g \
 /gfs_landing1/dtac/SPARK/pyspark/USG_A_USAGE_DAILY_MINING.py ${business_date}





