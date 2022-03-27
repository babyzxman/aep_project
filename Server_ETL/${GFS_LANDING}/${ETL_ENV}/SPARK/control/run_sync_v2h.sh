#!/bin/ksh

#
# use : ksh run_sync_v2h.sh source_vertica_table(with shema name) target_hadoop_table(with out schema name)
#
# sample: ksh run_sync_v2h.sh  DTPVTB.DWB_NTWRK_IC  DWB_NTWRK_IC
#
# target schema will be fixed to DTPV2HTB
#

source_table=${1}
target_table=${2}
condition=${3}
list_column=${4}


spark-submit --jars /gfs_landing1/dev/vertica/SparkConnector/lib/vertica-jdbc-9.2.1-0.jar,/gfs_landing1/dev/vertica/SparkConnector/lib/vertica-spark2.1_scala2.11.jar \
 /gfs_landing1/dtac/SPARK/pyspark/sync_v2h_v4.0.py ${source_table} ${target_table} ${condition} ${list_column}

echo "Target table --> DTPV2HTB.${target_table}"

