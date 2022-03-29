#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_SUSAGE_SUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE_001.sh 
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
  echo "usage: ksh PostValidate_OLAP_SUSAGE_SUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

DATA_DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

SQL_VALIDATE="
refresh dtphtc.usg_a_non_chrg_usage_daily_pre;
refresh dtphto.dwo_md_usage_ivr;
refresh dtphto.dwo_md_usage_free;
refresh dtphto.dwo_md_usage_data;

select
concat_ws('|',cast(v2.data_dt as string),cast((v1.cnt-v2.cnt) as string)) str
from
(
 select x.data_dt, count(*) as cnt
 from (
 select data_dt, subr_numb
 from (
 select file_date_p as data_dt, subr_numb,
        row_number() over(partition by el_file_prefix, subr_numb, dial_digt, call_strt_date, call_strt_time
        order by rcrd_type, imsi_numb, imei_numb, artm_type, appl_id, orgt_swid, orgt_cell_id, term_cell_id, md_durn, durn, drop_call_flag, pin_flag, drtn, cdr_clse_resn, cdr_stts, rattype, file_sequence, file_rcrd_seqn asc) as row_num
 from dtphto.dwo_md_usage_data
 where file_date_p='${DATA_DT}'
 and RATING_GROUP <> '2' AND (ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (ARTM_TYPE = 0 AND RATING_GROUP IN ('7','95')))) a
 where row_num=1
 union all
 select  data_dt, subr_numb
 from (
 select file_date_p as data_dt,subr_numb,
        row_number() over(partition by el_file_prefix, subr_numb, dial_digit, call_strt_date, call_strt_time
        order by rcrd_type, imsi_numb, imei_numb, artm_type, appl_id, orgt_swid, orgt_cell_id, term_swid, term_cell_id, md_durn,
        durn, drop_call_flag, pin_flag, drtn, call_frwd_resn, cdr_clse_resn, term_oper, term_area, cdr_stts, file_sequence, file_rcrd_seqn asc) as row_num  
 from dtphto.dwo_md_usage_free
 where cast(el_file_prefix as string) not in ('125','126','120','121')
   and file_date_p='${DATA_DT}' ) b
 where row_num=1
  union all
 select  data_dt, subr_numb
 from (
 select file_date_p as data_dt,subr_numb,
        row_number() over(partition by el_file_prefix, subr_numb, dial_digit, call_strt_date, call_strt_time
                order by rcrd_type, imsi_numb, imei_numb, artm_type, appl_id, orgt_swid, orgt_cell_id, term_swid, term_cell_id, md_durn,
                durn, drop_call_flag, pin_flag, drtn, call_frwd_resn, cdr_clse_resn, term_oper, term_area, cdr_stts, file_sequence, file_rcrd_seqn asc) as row_num
 from dtphto.dwo_md_usage_free
 where cast(el_file_prefix as string) in ('125','126','120','121')
   and file_date_p='${DATA_DT}' ) c
 where row_num=1
 union all
 select  data_dt, subr_numb
 from (
 select file_date_p as data_dt,subr_numb,
        row_number() over(partition by el_file_prefix, subr_numb, dial_digit, call_strt_date, call_strt_time
        order by rcrd_type ,subr_numb,imsi_numb ,imei_numb ,artm_type ,appl_id ,orgt_swid ,orgt_cell_id ,term_swid ,term_cell_id ,dial_digit
        ,call_strt_date,call_strt_time ,in_srvc_id ,in_trff_id ,scp_numb ,md_durn ,actl_prce ,curr_blnc_amnt ,bons_blnc_amt ,acct_id ,
        cdr_seqn_numb ,dcc_flag ,cdr_stts ,el_file_prefix,file_sequence ,file_rcrd_seqn asc) as row_num
 from dtphto.dwo_md_usage_ivr
 where file_date_p='${DATA_DT}'
  and EL_FILE_PREFIX IN ('080','081')
  and cast(el_file_prefix as string) not in ('125','126','120','121')
       ) d
 where row_num=1
   ) x
group by 1) v1
inner join
(select data_dt, count(*) as cnt
from dtphtc.usg_a_non_chrg_usage_daily_pre
where data_dt='${DATA_DT}'
group by 1) v2
on v1.data_dt=v2.data_dt;
"

err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > ${err_impala}
CheckResult=$( impala --quiet -q "${SQL_VALIDATE}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
diff_cnt=`echo $CheckResult |cut -f2 -d'|'`

echo "### Query ### ${SQL_VALIDATE}"
echo "### Check result: ${CheckResult}" 
echo "### Record Diff: ${diff_cnt}" 

if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
elif [ "${CheckResult}" == "" ];
then 
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
   exit 1
else
   if [ "${diff_cnt}" == "0" ]; 
   then
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: PostValidate completed."
   else
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
      exit 1
   fi
fi
