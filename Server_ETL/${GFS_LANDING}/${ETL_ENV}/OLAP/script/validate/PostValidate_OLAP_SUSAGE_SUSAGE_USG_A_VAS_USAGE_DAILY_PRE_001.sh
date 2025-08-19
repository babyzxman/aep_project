#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_SUSAGE_SUSAGE_USG_A_VAS_USAGE_DAILY_PRE_001.sh 
# Parameter      :
# Project        :
# Area           : SUsage
# Summary period :
# Author         : Ugrite H.
# Date Created   : 2021-08-31
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PostValidate_OLAP_SUSAGE_SUSAGE_USG_A_VAS_USAGE_DAILY_PRE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

DATA_DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

SQL_VALIDATE="
refresh dtphtc.usg_a_vas_usage_daily_pre;
refresh dtphto.dwo_cbs_cdr_content;
refresh dtphto.dwo_cbs_cdr_mgr;
refresh dtphto.dwo_phx_cbs_cdr_com;
refresh dtphto.dwo_phx_cbs_cdr_adj;

select
concat_ws('|',cast(v2.data_dt as string),cast((v1.cnt-v2.cnt) as string),cast(cast((v1.amt-v2.amt)as int) as string)) str
from
(
 select x.data_dt, count(*) as cnt, sum(x.amt) as amt
 from (
 select file_date_p as data_dt,
    (CASE WHEN ACCOUNTTYPE1 IN (2000,2200) THEN  (CHARGEAMOUNT1/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE2 IN (2000,2200)  THEN  (CHARGEAMOUNT2/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE3 IN (2000,2200)  THEN  (CHARGEAMOUNT3/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE4 IN (2000,2200)  THEN  (CHARGEAMOUNT4/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE5 IN (2000,2200)  THEN  (CHARGEAMOUNT5/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE6 IN (2000,2200)  THEN  (CHARGEAMOUNT6/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE7 IN (2000,2200)  THEN  (CHARGEAMOUNT7/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE8 IN (2000,2200)  THEN  (CHARGEAMOUNT8/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE9 IN (2000,2200)  THEN  (CHARGEAMOUNT9/10000.0000) ELSE 0 END +
    CASE WHEN ACCOUNTTYPE10 IN (2000,2200)  THEN  (CHARGEAMOUNT10/10000.0000) ELSE 0 END
    ) as amt
 from dtphto.dwo_cbs_cdr_content
 where resultcode=0
 and file_date_p='${DATA_DT}'
 union all
 select file_date_p as data_dt,
    (CASE WHEN ACCOUNTTYPE1 IN (2000,2200) THEN  (CHARGEAMOUNT1/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE2 IN (2000,2200)  THEN  (CHARGEAMOUNT2/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE3 IN (2000,2200)  THEN  (CHARGEAMOUNT3/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE4 IN (2000,2200)  THEN  (CHARGEAMOUNT4/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE5 IN (2000,2200)  THEN  (CHARGEAMOUNT5/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE6 IN (2000,2200)  THEN  (CHARGEAMOUNT6/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE7 IN (2000,2200)  THEN  (CHARGEAMOUNT7/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE8 IN (2000,2200)  THEN  (CHARGEAMOUNT8/10000.0000) ELSE 0 END +
     CASE WHEN ACCOUNTTYPE9 IN (2000,2200)  THEN  (CHARGEAMOUNT9/10000.0000) ELSE 0 END +
    CASE WHEN ACCOUNTTYPE10 IN (2000,2200)  THEN  (CHARGEAMOUNT10/10000.0000) ELSE 0 END
    ) * (-1) as amt
 from dtphto.dwo_cbs_cdr_mgr
 where resultcode=0
   and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
   and file_date_p='${DATA_DT}' 
 union all
 select file_date_p as data_dt,
 (  case when BALANCE_TYPE_01  in (2000,2200)  then  (CHG_BALANCE_01/10000.0000) else 0 end  +
    case when BALANCE_TYPE_02  in (2000,2200)  then  (CHG_BALANCE_02/10000.0000) else 0 end  +
    case when BALANCE_TYPE_03  in (2000,2200)  then  (CHG_BALANCE_03/10000.0000) else 0 end  +
    case when BALANCE_TYPE_04  in (2000,2200)  then  (CHG_BALANCE_04/10000.0000) else 0 end  +
    case when BALANCE_TYPE_05  in (2000,2200)  then  (CHG_BALANCE_05/10000.0000) else 0 end  +
    case when BALANCE_TYPE_06  in (2000,2200)  then  (CHG_BALANCE_06/10000.0000) else 0 end  +
    case when BALANCE_TYPE_07  in (2000,2200)  then  (CHG_BALANCE_07/10000.0000) else 0 end  +
    case when BALANCE_TYPE_08  in (2000,2200)  then  (CHG_BALANCE_08/10000.0000) else 0 end  +
    case when BALANCE_TYPE_09  in (2000,2200)  then  (CHG_BALANCE_09/10000.0000) else 0 end  +
    case when BALANCE_TYPE_10  in (2000,2200)  then  (CHG_BALANCE_10/10000.0000) else 0 end
  ) as amt
  from dtphto.dwo_phx_cbs_cdr_com
  where file_date_p =  '${DATA_DT}'
	and PAYTYPE = '0'
	and NOT(SUBSTR(TRANSACTIONID,1,3) = 'BML' AND SUBSTR(TRANSACTIONID,4,1) <> '1')
	and result_code=0
 union all
 select file_date_p as data_dt,
 (  case when BALANCE_TYPE_01  in (2000,2200) and oper_type_01 in (2,3) then (CHG_BALANCE_01/10000.0000) * -1 else (CHG_BALANCE_01/10000.0000) end  +
    case when BALANCE_TYPE_02  in (2000,2200) and oper_type_02 in (2,3) then (CHG_BALANCE_02/10000.0000) * -1 else (CHG_BALANCE_02/10000.0000) end  +
    case when BALANCE_TYPE_03  in (2000,2200) and oper_type_03 in (2,3) then (CHG_BALANCE_03/10000.0000) * -1 else (CHG_BALANCE_03/10000.0000) end  +
    case when BALANCE_TYPE_04  in (2000,2200) and oper_type_04 in (2,3) then (CHG_BALANCE_04/10000.0000) * -1 else (CHG_BALANCE_04/10000.0000) end  +
    case when BALANCE_TYPE_05  in (2000,2200) and oper_type_05 in (2,3) then (CHG_BALANCE_05/10000.0000) * -1 else (CHG_BALANCE_05/10000.0000) end  +
    case when BALANCE_TYPE_06  in (2000,2200) and oper_type_06 in (2,3) then (CHG_BALANCE_06/10000.0000) * -1 else (CHG_BALANCE_06/10000.0000) end  +
    case when BALANCE_TYPE_07  in (2000,2200) and oper_type_07 in (2,3) then (CHG_BALANCE_07/10000.0000) * -1 else (CHG_BALANCE_07/10000.0000) end  +
    case when BALANCE_TYPE_08  in (2000,2200) and oper_type_08 in (2,3) then (CHG_BALANCE_08/10000.0000) * -1 else (CHG_BALANCE_08/10000.0000) end  +
    case when BALANCE_TYPE_09  in (2000,2200) and oper_type_09 in (2,3) then (CHG_BALANCE_09/10000.0000) * -1 else (CHG_BALANCE_08/10000.0000) end  +
    case when BALANCE_TYPE_10  in (2000,2200) and oper_type_10 in (2,3) then (CHG_BALANCE_10/10000.0000) * -1 else (CHG_BALANCE_10/10000.0000) end
  )as amt
 from dtphto.dwo_phx_cbs_cdr_adj
 where file_date_p =  '${DATA_DT}'
	and result_code=0
	and PAYTYPE = '0'
	and ADJUSTTYPE <> '1' and cast(reason_code as int) >= 4000 --usageservicetype = 3906
	and cast(reason_code as int) in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
   ) x
group by 1) v1
inner join
(select data_dt, count(*) as cnt, sum(ntwk_acty_chrg_amt) as amt
from dtphtc.usg_a_vas_usage_daily_pre
where data_dt='${DATA_DT}'
group by 1) v2
on v1.data_dt=v2.data_dt;
"

err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > ${err_impala}
CheckResult=$( impala --quiet -q "${SQL_VALIDATE}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
diff_cnt=`echo $CheckResult |cut -f2 -d'|'`
diff_amt=`echo $CheckResult |cut -f3 -d'|'`

echo "### Query ### ${SQL_VALIDATE}"
echo "### Check result: ${CheckResult}" 
echo "### Record Diff: ${diff_cnt}" 
echo "### Amount Diff: ${diff_amt}" 

if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
elif [ "${CheckResult}" == "" ];
then 
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
   exit 1
else
   if [ "${diff_cnt}" == "0" ] && [ "${diff_amt}" == "0" ]; 
   then
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: PostValidate completed."
   else
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
      exit 1
   fi
fi
