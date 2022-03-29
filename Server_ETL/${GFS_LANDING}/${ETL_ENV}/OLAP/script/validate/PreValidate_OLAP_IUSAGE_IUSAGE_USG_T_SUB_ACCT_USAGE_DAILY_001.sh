#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_001.sh 
# Parameter      : 
# Project        : AEP 
# Area           : IUSAGE
# Summary period : 
# Author         : Gun T. 
# Date Created   : 2020-12-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS vs. T2 - Postpaid NON_CHRG
#########################################################################################

CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

vSQL_VALIDATE="
select (case when t2_cti.used = t2_sb.used then concat_ws('|','Y',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string)))
else concat_ws('|','N',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string))) end) flag_yn
from
(
select '${CHECK_DATE}' as data_dt, sum(used) as used
from (
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_vce cti
inner join dtphto.DWO_CBS_CDR_orec dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
union all
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_vce cti
inner join dtphto.DWO_CBS_CDR_rec dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
) cti
group by 1
) t2_cti
join
(
select '${CHECK_DATE}' as data_dt, sum(chrg_dur_meas) as used
from dtphtb.dwb_ntwrk_vce_usg_sb_acct
where data_date_p='${CHECK_DATE}'
) t2_sb
on t2_cti.data_dt=t2_sb.data_dt;
"
f_checkresult=${PATH_LOG}/${AREA}/checkresult_${PROCESS_NAME}.out; > $f_checkresult
echo "File check result: $f_checkresult"
echo "Checking..."
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > $err_impala
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwr_chrg_tariff_info_vce,dwo_cbs_cdr_[orec,rec]|dwb_ntwrk_vce_usg_sb_acct|${CheckResult}" >> $f_checkresult
if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

vSQL_VALIDATE="
select (case when t2_cti.used = t2_sb.used then concat_ws('|','Y',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string)))
else concat_ws('|','N',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string))) end) flag_yn
from
(
select '${CHECK_DATE}' as data_dt, sum(used) as used
from (
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_dta cti
inner join dtphto.DWO_CBS_CDR_odata dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
union all
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_dta cti
inner join dtphto.DWO_CBS_CDR_data dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
) cti
group by 1
) t2_cti
join
(
select '${CHECK_DATE}' as data_dt, sum(chrg_dur_meas) as used
from dtphtb.dwb_ntwrk_dta_usg_sb_acct
where data_date_p='${CHECK_DATE}'
) t2_sb
on t2_cti.data_dt=t2_sb.data_dt;
"
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwr_chrg_tariff_info_dta,dwo_cbs_cdr_[odata,data]|dwb_ntwrk_dta_usg_sb_acct|${CheckResult}" >> $f_checkresult
if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

vSQL_VALIDATE="
select (case when t2_cti.used = t2_sb.used then concat_ws('|','Y',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string)))
else concat_ws('|','N',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string))) end) flag_yn
from
(
select '${CHECK_DATE}' as data_dt, sum(used) as used
from (
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_sms cti
inner join dtphto.DWO_CBS_CDR_osms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
union all
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_sms cti
inner join dtphto.DWO_CBS_CDR_sms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
) cti
group by 1
) t2_cti
join
(
select '${CHECK_DATE}' as data_dt, sum(chrg_dur_meas) as used
from dtphtb.dwb_ntwrk_sms_usg_sb_acct
where data_date_p='${CHECK_DATE}'
) t2_sb
on t2_cti.data_dt=t2_sb.data_dt;
"
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwr_chrg_tariff_info_sms,dwo_cbs_cdr_[osms,sms]|dwb_ntwrk_sms_usg_sb_acct|${CheckResult}" >> $f_checkresult
if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

vSQL_VALIDATE="
select (case when t2_cti.used = t2_sb.used then concat_ws('|','Y',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string)))
else concat_ws('|','N',concat_ws('=','t2_cti',cast(t2_cti.used as string)),concat_ws('=','t2_sb',cast(t2_sb.used as string))) end) flag_yn
from
(
select '${CHECK_DATE}' as data_dt, sum(used) as used
from (
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_mms cti
inner join dtphto.DWO_CBS_CDR_omms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
union all
select sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_mms cti
inner join dtphto.DWO_CBS_CDR_mms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${CHECK_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${CHECK_DATE}'
) cti
group by 1
) t2_cti
join
(
select '${CHECK_DATE}' as data_dt, sum(chrg_dur_meas) as used
from dtphtb.dwb_ntwrk_mms_usg_sb_acct
where data_date_p='${CHECK_DATE}'
) t2_sb
on t2_cti.data_dt=t2_sb.data_dt;
"
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwr_chrg_tariff_info_mms,dwo_cbs_cdr_[omms,mms]|dwb_ntwrk_mms_usg_sb_acct|${CheckResult}" >> $f_checkresult
if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

vSQL_VALIDATE="
select (case when t2_cti.chargeamt = t2_sb.chargeamt then concat_ws('|','Y',concat_ws('=','t2_cti',cast(t2_cti.chargeamt as string)),concat_ws('=','t2_sb',cast(t2_sb.chargeamt as string)))
else concat_ws('|','N',concat_ws('=','t2_cti',cast(t2_cti.chargeamt as string)),concat_ws('=','t2_sb',cast(t2_sb.chargeamt as string))) end) flag_yn
from
(
select '${CHECK_DATE}' as data_dt,
sum(
 case when cdr_type = 'mgr' then
	cast(case 
	   when ca.measureid = 101 and cf.feeid = 1 then (ccr.new_chargeamount/10000.0000) * (-1)
	   when ca.measureid = 101 and cf.feeid <> 1 then (ccr.new_chargeamount/10000.0000)
	   else new_chargeamount
	  end
	   as decimal(30,5))   
 else
    cast(case when ca.measureid =101 then (ccr.new_chargeamount/10000)
	      	  else ccr.new_chargeamount
          end   as decimal(30,5))
 end) as chargeamt
from
(
select 'content' cdr_type , feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype1 >0
UNION ALL                 
select 'content' cdr_type , feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype2 >0
UNION ALL                 
select 'content' cdr_type , feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype3 >0
UNION ALL                 
select 'content' cdr_type , feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype4 >0
UNION ALL                 
select 'content' cdr_type , feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype5 >0
UNION ALL                 
select 'content' cdr_type , feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype6 >0
UNION ALL                 
select 'content' cdr_type , feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype7 >0
UNION ALL                 
select 'content' cdr_type , feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype8 >0
UNION ALL                 
select 'content' cdr_type , feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype9 >0
UNION ALL                 
select 'content' cdr_type , feetype10 new_feetype, chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p='${CHECK_DATE}' and accounttype10 >0
UNION ALL
select 'ocontent' cdr_type, feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype1 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype2 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype3 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype4 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype5 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype6 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype7 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype8 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype9 >0
UNION ALL                 
select 'ocontent' cdr_type, feetype10 new_feetype, chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p='${CHECK_DATE}' and accounttype10 >0
UNION ALL
select 'mgr' cdr_type, feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype1 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype2 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype3 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype4 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype5 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype6 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype7 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype8 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype9 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select 'mgr' cdr_type, feetype10 new_feetype,chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p='${CHECK_DATE}' and accounttype10 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
)ccr
left outer join (select distinct accounttype, measureid from DTPHTB.dim_cbs_account_type) ca 
ON ccr.new_accounttype=ca.accounttype
left outer join (select distinct feeid, feeclass from DTPHTB.dim_cbs_feeid) cf 
ON cf.feeid = ccr.new_feetype
where ccr.resultcode=0
group by 1
) t2_cti
join
(
select '${CHECK_DATE}' as data_dt,sum(sb_acct_chrg) as chargeamt
from dtphtb.dwb_ntwrk_vas_usg_sb_acct as t1
where fle_dt ='${CHECK_DATE}'
) t2_sb
on t2_cti.data_dt=t2_sb.data_dt;
"
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
echo "dwo_cbs_cdr_[ocontent,content,mgr]|dwb_ntwrk_vas_usg_sb_acct|${CheckResult}" >> $f_checkresult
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
# Check Source T1-ODS.
##########################################################################################
#for Table in
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
for Table in DWB_NTWRK_VCE_USG_SB_ACCT DWB_NTWRK_SMS_USG_SB_ACCT DWB_NTWRK_MMS_USG_SB_ACCT DWB_NTWRK_VAS_USG_SB_ACCT DWB_NTWRK_DTA_USG_SB_ACCT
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
# Check Previous date run completed.
##########################################################################################
#for Table in IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY 
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#    CheckFlag="N"
#  fi
#done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi
