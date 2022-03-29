/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_MNTH_USSD_COUPON_REDEMP_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_MNTH_USSD_COUPON_REDEMP
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Piyawan Chanchotiyan
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.MNTH_USSD_COUPON_REDEMP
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
#  1.0		Kanokwan R.           15-10-2020	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE TEMP_MNTH_USSD_COUPON_REDEMP ON COMMIT PRESERVE ROWS AS 
SELECT '${MONTH_LDATE}'::DATE AS MNTH_ID
      ,COUPON.SUBR_ID AS SUBR_ID
      ,MAX(COUPON.BLUE_MEMBER_FLAG) AS BLUE_MEMBER_FLAG
      ,CASE WHEN SUM(COUPON.NTRN_SUCC) > 0 THEN 1 ELSE 0 END AS MNTH_REDEMP_FLAG
      ,SUM(COUPON.NTRN_SUCC) AS NUMBER_OF_REDEMP_TXN

FROM ${DB_TRG}.SUB_A_USSD_COUPON_REDEMP COUPON
WHERE COUPON.REDEMP_DT  >=  DATE '${MONTH_FDATE}'
AND   COUPON.REDEMP_DT  <=  DATE '${MONTH_LDATE}'
AND   COUPON.BLUE_MEMBER_FLAG = 1
GROUP BY 2;

/* -------------------------------------------------------------
 --DELETE TABLE  => DTPVTC.MNTH_USSD_COUPON_REDEMP MONTH-12
----------------------------------------------------------------*/
DELETE FROM ${DB_AGG}.MNTH_USSD_COUPON_REDEMP
WHERE MNTH_ID <= CAST( CAST('${MONTH_FDATE}' AS DATE ) - INTERVAL '12' MONTH ||'' AS DATE ) ;

/* -------------------------------------------------------------
 --Insert/Update => MNTH_USSD_COUPON_REDEMP
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
MNTH_ID
,SUBR_ID
,BLUE_MEMBER_FLAG
,MNTH_REDEMP_FLAG
,NUMBER_OF_REDEMP_TXN
,REC_START_DT
,REC_END_DT
,REC_DELETED_FLAG
,CTL_ID
,INS_PROC_NAME
,INS_TXF_BATCHID
,UPD_PROC_NAME
,UPD_TXF_BATCHID
,BUSINESS_DATE 
)
SELECT MNTH_ID                            AS MNTH_ID
      ,SUBR_ID                            AS SUBR_ID
      ,BLUE_MEMBER_FLAG                   AS BLUE_MEMBER_FLAG
      ,MNTH_REDEMP_FLAG                   AS MNTH_REDEMP_FLAG
      ,NUMBER_OF_REDEMP_TXN               AS NUMBER_OF_REDEMP_TXN	  
      ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP   AS REC_END_DT
      ,'0'                                AS REC_DELETED_FLAG
      ,'0'                                AS CTL_ID
      ,NULL                               AS INS_PROC_NAME
      ,NULL                               AS INS_TXF_BATCHID
      ,NULL                               AS UPD_PROC_NAME
      ,NULL                               AS UPD_TXF_BATCHID
      ,'${MONTH_LDATE}'::DATE             AS BUSINESS_DATE 

FROM TEMP_MNTH_USSD_COUPON_REDEMP
;