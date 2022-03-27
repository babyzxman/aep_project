#!/bin/bash

for BD in 20210101 20210102 20210103 20210104 20210105 20210106 20210107 20210108 20210109 20210110 20210111 



do
  ksh FIN_DAIL_VAS_REG.sh "${BD}" &
  wait
  if [ $? -ne 0 ]
  then
         exit 8
  else
  echo "${BD} has failed" >> RUN_FIN_DAIL_VAS_REG.log
  fi

done
