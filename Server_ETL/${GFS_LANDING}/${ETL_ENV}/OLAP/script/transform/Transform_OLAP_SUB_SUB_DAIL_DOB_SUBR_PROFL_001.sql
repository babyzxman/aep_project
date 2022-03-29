/*#######################################################################
# Script                :  Transform_OLAP_SUB_SUB_DAIL_DOB_SUBR_PROFL_001.sql
# Project               :  DTAC - AEP
# Process name          :  DAIL_DOB_SUBR_PROFL
# Team                  :  BI
# Developer             :  Naruebej H.
# SA                    :  Porntip Soponchai <PorntipS@dtac.co.th>
# Description           :  Represent DOB Telenor subscription
# --------------------------------------------------------------------
# Purpose               :  SQL Script for load semantic table DAIL_DOB_SUBR_PROFL
# Target Table          :  ${DB_AGG}.DAIL_DOB_SUBR_PROFL
# ---------------------------------------------------------------------
# DATABASE VARIABLES AND SUBSTITUTE VALUES
#          VERTICA      =  ${DB_RUNNING}
#          PROCESS NAME =  ${JOB_NAME}
#          BUSINESSDATE =  ${DATE_DATE}
#          DTPVTT       =  ${DB_STAGE}
#          DTPVTO       =  ${DB_ODS}
#          DTPVTA       =  ${DB_AGG}
#          DTPVTC       =  ${DB_TRG}
#          DTPVTC       =  ${DB_COMMON}
#          DTPVTB       =  ${DB_BASE}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Naruebej H.           2022-03-23         Initial Version
# ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS DTPVTT.TMP_TELENOR_DIGITAL_DOB ;

CREATE TABLE IF NOT EXISTS DTPVTT.TMP_TELENOR_DIGITAL_DOB AS (
SELECT
  sbscrpn_id ,
  CAST(to_char(usag_dt::date,'YYYYMM') AS INT) as USAG_MONTH ,
  usag_dt::DATE ,
  usg_srvc_prod_id ,
  sum(defnd_val_txn_amt) AS val_txn_amt
from DTPVTA.dail_subr_usag_bonus
where usag_dt::DATE between '2022-03-22'::DATE - 365 /* days */ and '2022-03-22'::DATE
  and USG_SRVC_PROD_ID = any(array['1810','1812','1814'])
group by 1,2,3,4
) SEGMENTED BY HASH (sbscrpn_id) ALL NODES;

DROP TABLE IF EXISTS DTPVTT.TMP_SUB_D_PROFILE_SUBSCRIPTION_DAILY ;

CREATE TABLE IF NOT EXISTS DTPVTT.TMP_SUB_D_PROFILE_SUBSCRIPTION_DAILY AS (
SELECT
SUBR_ID,
SBSCRPN_ID ,
DAY_ID 
FROM DTPVTC.SUB_D_PROFILE_SUBSCRIPTION_DAILY
WHERE DAY_ID = DATE '2022-03-22'
AND   SBSCRPN_STAT_CD IN ('A','S')
AND   MSISDN IS NOT NULL
)
SEGMENTED BY HASH (sbscrpn_id) ALL NODES;


CREATE LOCAL TEMPORARY TABLE TMP_TELENOR_DIGITAL_DOB_FLAG1
ON COMMIT PRESERVE ROWS AS
select CAST(to_char(A.DAY_ID::date,'YYYYMM') AS INT) as MNTH_ID,
A.DAY_ID,
A.SUBR_ID,
A.SBSCRPN_ID ,
case WHEN M0.sbscrpn_id is not null  THEN 'Y' else 'N' end as M0,
case WHEN M3.sbscrpn_id is not null  THEN 'Y' else 'N' end as M3,
case WHEN M12.sbscrpn_id is not null  THEN 'Y' else 'N' end as M12
--case WHEN D30.sbscrpn_id is not null  THEN 1 else 0 end as DOB_TELENOR_ACTV_30D_FLG,
--M1.val_txn_amt as DOB_TELENOR_REV_SNP_MONTHLY
FROM DTPVTT.TMP_SUB_D_PROFILE_SUBSCRIPTION_DAILY A
LEFT JOIN DTPVTT.TMP_TELENOR_DIGITAL_DOB M0
ON A.SBSCRPN_ID = M0.sbscrpn_id
and CAST(to_char(A.DAY_ID::date,'YYYYMM') AS INT) = M0.USAG_MONTH
left join DTPVTT.TMP_TELENOR_DIGITAL_DOB M3
on A.SBSCRPN_ID = M3.sbscrpn_id
and CAST(to_char(M3.usag_dt::date,'YYYYMM') AS INT) BETWEEN  CAST(to_char(ADD_MONTHS(A.DAY_ID::date,-4),'YYYYMM') AS INT) and  CAST(to_char(ADD_MONTHS(A.DAY_ID::date,-1),'YYYYMM') AS INT)
left join DTPVTT.TMP_TELENOR_DIGITAL_DOB M12
on A.SBSCRPN_ID = M12.sbscrpn_id
and CAST(to_char(M12.usag_dt::date,'YYYYMM') AS INT) BETWEEN  CAST(to_char(ADD_MONTHS(A.DAY_ID::date,-13),'YYYYMM') AS INT) and  CAST(to_char(ADD_MONTHS(A.DAY_ID::date,-1),'YYYYMM') AS INT)
group by 1,2,3,4,5,6,7
SEGMENTED BY HASH (SBSCRPN_ID) ALL NODES;


CREATE LOCAL TEMPORARY TABLE TMP_TELENOR_DIGITAL_DOB_FLAG2
ON COMMIT PRESERVE ROWS AS
SELECT A.MNTH_ID,
A.DAY_ID,
A.SUBR_ID,
A.SBSCRPN_ID,
A.M0,
A.M3,
A.M12,
case WHEN D30.sbscrpn_id is not null  THEN 1 else 0 end as DOB_TELENOR_ACTV_30D_FLG,
SUM(D30.val_txn_amt) as DOB_TELENOR_REV_LAST_30D
FROM TMP_TELENOR_DIGITAL_DOB_FLAG1 A
left join DTPVTT.TMP_TELENOR_DIGITAL_DOB D30
on A.SBSCRPN_ID = D30.sbscrpn_id
and D30.usag_dt::date between A.DAY_ID::date -30 and A.DAY_ID
--left join DTPVTT.TMP_TELENOR_DIGITAL_DOB M1
--on A.SBSCRPN_ID = M1.sbscrpn_id
--and CAST(to_char(m1.usag_dt::date,'YYYYMM') AS INT) = CAST(to_char(ADD_MONTHS(A.DAY_ID::date,-1),'YYYYMM') AS INT)
group by 1,2,3,4,5,6,7,8
SEGMENTED BY HASH (SBSCRPN_ID) ALL NODES;


----------- FLAG_DOB_TELENOR_SEGMENT --------------
CREATE LOCAL TEMPORARY TABLE TMP_DAIL_DOB_SUBR_PROFL
ON COMMIT PRESERVE ROWS AS
select A.MNTH_ID ,
A.DAY_ID,
A.SUBR_ID,
A.SBSCRPN_ID ,
DOB_TELENOR_ACTV_30D_FLG ,
                case WHEN M0 = 'Y' and M3 = 'N' and M12 = 'N' then 'New-DOB'
            when M0 = 'N' and M3 = 'N' and M12 = 'Y' then 'Silent-DOB'
            when M0 = 'Y' OR M12 = 'Y' then 'Existing-DOB'
            else 'Non-DOB' end as DOB_TELENOR_SEGMENT ,
COALESCE(DOB_TELENOR_REV_LAST_30D,0) AS DOB_TELENOR_REV_LAST_30D
from TMP_TELENOR_DIGITAL_DOB_FLAG2  A
group by 1,2,3,4,5,6,7
order by 2,1;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    MNTH_ID
   ,DAY_ID
   ,SUBR_ID
   ,SBSCRPN_ID
   ,DOB_TELENOR_ACTV_30D_FLG
   ,DOB_TELENOR_SEGMENT
   ,DOB_TELENOR_REV_LAST_30D
   ,BUSINESS_DATE
)
SELECT
    MNTH_ID
   ,DAY_ID
   ,SUBR_ID
   ,SBSCRPN_ID
   ,DOB_TELENOR_ACTV_30D_FLG
   ,DOB_TELENOR_SEGMENT
   ,DOB_TELENOR_REV_LAST_30D
   ,DATE'${DATE_DATE}' BUSINESS_DATE
FROM TMP_DAIL_DOB_SUBR_PROFL
;

