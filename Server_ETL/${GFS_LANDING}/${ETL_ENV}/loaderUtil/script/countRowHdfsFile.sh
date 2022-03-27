#!/bin/bash

HDFS_PATH="${1}";
echo "Count Row Hdfs File|$(hadoop fs -cat ${HDFS_PATH} | wc -l)"
