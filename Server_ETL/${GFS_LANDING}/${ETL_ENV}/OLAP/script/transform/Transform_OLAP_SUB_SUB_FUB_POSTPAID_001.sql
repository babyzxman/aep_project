/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_FUB_POSTPAID.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.SUB_FUB_POSTPAID
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Anon Y.            11-10-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
   ---- VOL_SUB_FUB_POSTPAID -----
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE VOL_SUB_FUB_POSTPAID  ON COMMIT PRESERVE ROWS AS 
SELECT  SL.SUBR_ID AS SUBR_ID
        ,OSYL.MSISDN AS MSISDN
        ,SL.ACCT_ID AS ACCT_ID
        ,OSYL.SENDDATE AS SENDDATE
        ,OSYL.ACCOUNT_TYPE AS ACCOUNT_TYPE
        ,CASE WHEN EXTRACT(DAY FROM OSYL.SENDDATE::DATE) <= BILL.BILL_DAY_ID
            THEN ADD_MONTHS((OSYL.SENDDATE::DATE - EXTRACT(DAY FROM OSYL.SENDDATE::DATE) + BILL.BILL_DAY_ID),-1)::DATE+1
            ELSE ((OSYL.SENDDATE::DATE - EXTRACT(DAY FROM OSYL.SENDDATE::DATE) + BILL.BILL_DAY_ID))::DATE +1 END AS BILL_START_DATE
        ,CASE WHEN EXTRACT(DAY FROM OSYL.SENDDATE::DATE) <= BILL.BILL_DAY_ID
        THEN ((OSYL.SENDDATE::DATE - EXTRACT(DAY FROM OSYL.SENDDATE::DATE) + BILL.BILL_DAY_ID))::DATE
ELSE ADD_MONTHS((OSYL.SENDDATE::DATE - EXTRACT(DAY FROM OSYL.SENDDATE::DATE) + BILL.BILL_DAY_ID),+1)::DATE  END AS BILL_END_DATE
FROM DTPVTA.IM_CBS_CDR_OSYLOWBAL AS OSYL
INNER  JOIN DTPVTA.SBSCRPN_LOGIC AS SL
ON     OSYL.MSISDN = SL.MSISDN
AND    OSYL.SENDDATE BETWEEN SL.SBSCRPN_START_DT AND SL.SBSCRPN_END_DT
INNER  JOIN DTPVTB.DWR_ACCT_BILL_DAY_HIST  AS BILL
ON     SL.ACCT_ID = BILL.ACCT_ID
AND    '${DATE_DATE} 23:59:59' BETWEEN BILL.RCRD_STRT_DT AND BILL.RCRD_END_DT
WHERE  OSYL.ACCOUNT_TYPE IN ('9251','9252','9465','9471','9369','9264','9253','9257','9371','9381','9255','9256')
AND    OSYL.FILE_DATE = DATE' ${DATE_DATE}';


/* -------------------------------------------------------------
 --INSERT TABLE => SUB_FUB_POSTPAID
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(   SUBR_ID
    ,MSISDN
    ,ACCT_ID
    ,SENDDATE
    ,ACCOUNT_TYPE
    ,BILL_START_DATE
    ,BILL_END_DATE
    ,BUSINESS_DATE
)
SELECT  SFP.SUBR_ID AS SUBR_ID
        ,SFP.MSISDN AS MSISDN
        ,SFP.ACCT_ID AS ACCT_ID 
        ,SFP.SENDDATE AS SENDDATE
        ,SFP.ACCOUNT_TYPE AS ACCOUNT_TYPE
        ,SFP.BILL_START_DATE AS BILL_START_DATE
        ,SFP.BILL_END_DATE AS BILL_END_DATE
-- processing columns.
       ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM VOL_SUB_FUB_POSTPAID SFP ; 
