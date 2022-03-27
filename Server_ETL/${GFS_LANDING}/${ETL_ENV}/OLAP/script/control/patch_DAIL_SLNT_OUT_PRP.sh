#!/bin/bash
. /usr/home/aepuser/setpath.sh

data_dt=$1
process_dt=`date +%Y%m%d_%H%M%S`
f_log=/gfs_landing1/dtac/OLAP/log/patch_DAIL_SLNT_OUT_PRP_${data_dt}_${process_dt}.log
f_sql=/gfs_landing1/dtac/OLAP/log/patch_DAIL_SLNT_OUT_PRP.sql
echo "
insert into DTPVTA.DAIL_SLNT_OUT_PRP_NEW
(   DAY_ID,
    ACCT_ID,
    SBSCRPN_ID,
    ACCS_METH_ID,
    LAST_CALL_DT,
    LAST_CALL_FREE_NUMB_DT,
    LAST_CALL_VC_DT,
    LAST_CALL_VAS_DT,
    LAST_CALL_SMS_DOM_DT,
    LAST_CALL_SMS_INTER_DT,
    LAST_CALL_MMS_DOM_DT,
    LAST_CALL_MMS_INTER_DT,
    LAST_CALL_GPRS_DT,
    LAST_CALL_IR_DT,
    LAST_CALL_IDD_DT,
    EDW_ACCS_METH_ID
)
select
    A.DAY_ID,
    A.ACCT_ID,
    A.SBSCRPN_ID,
    A.ACCS_METH_ID,
    A.LAST_CALL_DT,
    A.LAST_CALL_FREE_NUMB_DT,
    A.LAST_CALL_VC_DT,
    A.LAST_CALL_VAS_DT,
    A.LAST_CALL_SMS_DOM_DT,
    A.LAST_CALL_SMS_INTER_DT,
    A.LAST_CALL_MMS_DOM_DT,
    A.LAST_CALL_MMS_INTER_DT,
    A.LAST_CALL_GPRS_DT,
    A.LAST_CALL_IR_DT,
    A.LAST_CALL_IDD_DT,
    A.EDW_ACCS_METH_ID
from DTPVTA.DAIL_SLNT_OUT_PRP A
left join DTPVTA.SBSCRPN_LOGIC B
on A.SBSCRPN_ID = B.CURR_SBSCRPN_ID
where A.day_id = CAST('${data_dt}' AS date)
and coalesce(B.SBSCRPN_END_DT,'1999-12-31 23:59:59') >= add_months('2020-07-01', -15);

commit;
" > $f_sql
vsql -f $f_sql > $f_log
