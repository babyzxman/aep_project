#!/bin/sh

 sourcesystem=$1
 feedname=$2
 hdfspath="/user/aepsrv1/prod/feeds/${sourcesystem}/${feedname}"

 hadoop fs -test -d $hdfspath
 if [ $? != 0 ]
 then
     echo "mkdir ${hdfspath}"
     hadoop fs -mkdir $hdfspath
 else
     echo "Directory already present in HDFS"
 fi

hadoop fs -chmod 777 ${hdfspath}
