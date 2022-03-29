#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE_001.sh
# Parameter      :
# Project        :
# Area           : IUsage
# Summary period :
# Author         : Thanyalak S.
# Date Created   : 2021-01-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
##########################################################################################
# CHECK SOURCE T1-ODS vs. T2 - Prepaid NON_CHRG
#########################################################################################

CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

vSQL_VALIDATE="
select
 (case when t2.cnt = ods.cnt then concat_ws('|','Y',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string))) 
       else concat_ws('|','Y',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string))) end) flag_yn
from(select data_dt						
, count(*) cnt						
from 						
(						
select file_date_p as data_dt						
      ,case when muf.el_file_prefix in ('120','121','125', '126', '991', '992', '035', '175', '176') then 'Prepaid' else 'Postpaid' 
	end     as chrgd_subs_typ					
from dtphto.dwo_md_usage_free muf						
WHERE file_date_p = '${CHECK_DATE}'						
and cast(el_file_prefix as string) not in ('125','126','120','121')						
union all						
select file_date_p as data_dt						
    ,'Postpaid'  as chrgd_subs_typ						
from dtphto.dwo_md_ousage_free muf						
WHERE file_date_p = '${CHECK_DATE}'						
and  cast(el_file_prefix as string) not in ('125','126','120','121')						
union all						
select file_date_p as data_dt						
,case when ivr.EL_FILE_PREFIX IN ('080','081') then 'Prepaid'						
else 'Postpaid' end as CHRGD_SUBS_TYP						
from dtphto.DWO_MD_USAGE_IVR ivr						
WHERE file_date_p = '${CHECK_DATE}'						
and cast(el_file_prefix as string) not in ('125','126','120','121')						
) v						
where chrgd_subs_typ='Prepaid'						
group by 1) AS ods									
join
(
select data_date_p as data_dt		
, count(*) cnt
from DTPHTB.DWB_NTWRK_RW_WRLSS_VCE_USG		
WHERE data_date_p = '${CHECK_DATE}'	
and CHRGD_SUBS_TYP = 'Prepaid'		
group by 1		
) AS t2
where t2.data_dt = ods.data_dt;
"
f_checkresult=${PATH_LOG}/${AREA}/checkresult_${PROCESS_NAME}.out; > $f_checkresult
echo "File check result: $f_checkresult"
echo "Checking..."
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > $err_impala
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwo_md_usage_free,ousage_free,ivr|DWB_NTWRK_RW_WRLSS_VCE_USG|${CheckResult}" >> $f_checkresult
if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

vSQL_VALIDATE="
select
 (case when t2.cnt = ods.cnt then concat_ws('|','Y',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string)))
       else concat_ws('|','N',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string))) end) flag_yn
from(
select data_dt
, count(*) cnt
from
(
select V.data_dt, V.chrgd_subs_typ
from (
select file_date_p as data_dt
       ,case when muf.el_file_prefix IN ('120','121','125', '126', '991', '992', '035', '175', '176')then 'Prepaid' else 'Postpaid'
        end as chrgd_subs_typ
	   ,ROW_NUMBER() OVER(PARTITION BY EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGIT, CALL_STRT_DATE, CALL_STRT_TIME  ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_SWID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CALL_FRWD_RESN, CDR_CLSE_RESN, TERM_OPER, TERM_AREA, CDR_STTS, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
from dtphto.dwo_md_usage_free muf
WHERE file_date_p = '${CHECK_DATE}'
and cast(el_file_prefix as string) in ('125','126','120','121')
) V
where V.row_num = 1
union all
select file_date_p as data_dt
        ,'Postpaid'  as chrgd_subs_typ
from dtphto.dwo_md_ousage_free muf
WHERE file_date_p = '${CHECK_DATE}'
and  cast(el_file_prefix as string) in ('125','126','120','121')
) v
where chrgd_subs_typ='Prepaid'
group by 1
) AS ods
join
(
select data_date_p as data_dt
, count(*) cnt
from DTPHTB.DWB_NTWRK_RW_WRLSS_SMS_USG
WHERE data_date_p = '${CHECK_DATE}'
and CHRGD_SUBS_TYP = 'Prepaid'
group by 1
) AS t2
where t2.data_dt = ods.data_dt;
"
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwo_md_usage_free,ousage_free|DWB_NTWRK_RW_WRLSS_SMS_USG|${CheckResult}" >> $f_checkresult
if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

vSQL_VALIDATE="
select
 (case when t2.cnt = ods.cnt then concat_ws('|','Y',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string)))
       else concat_ws('|','N',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string))) end) flag_yn
from(
	select data_dt								
, count(*) cnt								
from(								
select								
ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME								
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num 								
,file_date_p as data_dt								
,case when muf.el_file_prefix in ('134','139') then 'Prepaid'								
	 else 'Postpaid' 							
	 end   as chrgd_subs_typ							
from dtphto.dwo_md_usage_data muf								
WHERE file_date_p = '${CHECK_DATE}'							
and muf.RATING_GROUP <> '2'								
AND (muf.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (muf.ARTM_TYPE = 0 AND muf.RATING_GROUP IN ('7','95')))								
union all								
select 								
ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME								
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num								
,file_date_p as data_dt								
,'Postpaid'   as chrgd_subs_typ								
from dtphto.dwo_md_ousage_data mud								
WHERE file_date_p = '${CHECK_DATE}'							
and mud.RATING_GROUP <> '2'								
AND (mud.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (mud.ARTM_TYPE = 0 AND mud.RATING_GROUP IN ('7','95')))								
) v								
where chrgd_subs_typ='Prepaid'								
and row_num=1								
group by 1								
) AS ods
join
(select data_date_p as data_dt			
, count(*) cnt			
from DTPHTB.DWB_NTWRK_RW_WRLSS_DTA_USG			
WHERE data_date_p = '${CHECK_DATE}'			
and CHRGD_SUBS_TYP = 'Prepaid'			
group by 1						
) AS t2
where t2.data_dt = ods.data_dt;
"

CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwo_md_usage_data,ousage_data|DWB_NTWRK_RW_WRLSS_DTA_USG|${CheckResult}" >> $f_checkresult
if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

if [ ! -s $f_checkresult ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: file $f_checkresult does not exists."
   exit 1
fi

i=0
for str in `cat $f_checkresult`; do
src1=$(echo $str |cut -f1 -d'|')
src2=$(echo $str |cut -f2 -d'|')
CheckFlag=$(echo $str |cut -f3 -d'|')
msg=$(echo $str |cut -f4,5 -d'|')
  if [ "${CheckFlag}" == "Y" ];
  then
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate source $src1 = $src2 (${DATA_DATE}) ... completed. $msg"
  elif [ "${CheckFlag}" == "N" ];
  then
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate source $src1 != $src2 (${DATA_DATE}). $msg"
      i=`expr $i + 1`
  fi
done

if [ $i -gt 0 ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate fail !!"
   exit 1
else
   echo "i=${i}"
fi

##########################################################################################
# CHECK SOURCE T1-ODS.
##########################################################################################
#for Table in
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi
##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
for Table in DWB_NTWRK_RW_WRLSS_DTA_USG DWB_NTWRK_RW_WRLSS_VCE_USG DWL_PRIMARY_MSISDN_LKP DWB_NTWRK_RW_WRLSS_SMS_USG
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

##########################################################################################
# CHECK PREVIOUS DATE RUN COMPLETED.
##########################################################################################
#for Table in IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#    CheckFlag="N"
#  fi
#done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
