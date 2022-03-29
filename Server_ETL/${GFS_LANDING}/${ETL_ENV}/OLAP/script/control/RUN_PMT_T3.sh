# AD-HOC RUN 2020-10-01 - 2020-11-03

for BD in 20201201 20201202 20201203 20201204 20201205 20201206 20201207 20201208 20201209 20201210 20201211 20201212 20201213 20201214 20201215 20201216 
do
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_OB_DAIL_INV_PMT_TRNS.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_DAIL_PMT.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_DAIL_PMT_CHNL.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_OB_DAIL_DSHOP_RFLL.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_DAIL_PMT_ALLC.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_DAIL_PMT_ALLC_COLLCT.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_CORP_DAIL_PMT_TXN.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_CORP_CHEQ_INFO.sh ${BD} &
	ksh /gfs_landing1/dtac/OLAP/script/control/PMT_DAIL_PMT_COLLCT.sh ${BD} &
	wait    
  if [ $? -ne 0 ] 
  then
    exit 8
  else
    echo "${BD} has failed" >> RERUN_PMT_T3_20201201_20201216.log
  fi

done

