/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_OB_HNDST_FOOTPRINT.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.OB_HNDST_FOOTPRINT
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
#  1.0        Kanokwan R.        20-01-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => CS_PTRW_BRTH_TMP0
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE CS_PTRW_BRTH_TMP0 ON COMMIT PRESERVE ROWS AS                      
SELECT     OCS_PCN.CUST_NUMB,
    OCS_PCN.SUBR_NUMB,
   /* OCS_PCN.GNDR,
    OCS_PCN.SWON_DTTM,*/
    OCS_PCN.LAST_CHNG_DTTM,
    CAST(CSPB.BRTH_YEAR||'-'||CSPB.BRTH_MNTH_DAY AS DATE) AS BIRTH_DT,
    COALESCE(CAST(CSPB.LAST_CHNG_DTTM AS TIMESTAMP(6)), CAST(OCS_PCN.LAST_CHNG_DTTM  AS TIMESTAMP(6)))  AS BD_LAST_CHNG_DTTM
                   
FROM  ${DB_ODS}.DWO_CCB_CS_SUBR_PCN OCS_PCN  
LEFT JOIN  ${DB_BASE}.DWR_CCB_CS_PTRW_BRTH CSPB
     ON OCS_PCN.CUST_NUMB = CSPB.CUST_NUMB
    AND OCS_PCN.SUBR_NUMB = CSPB.SUBR_NUMB
WHERE   OCS_PCN.FILE_DATE = CAST( '${DATE_DATE}' AS DATE) - 7;   
 
INSERT INTO CS_PTRW_BRTH_TMP0
SELECT CS_PCN.CUST_NUMB,
    CS_PCN.SUBR_NUMB,
    CAST(CSPB.BRTH_YEAR||'-'||CSPB.BRTH_MNTH_DAY AS DATE) AS BIRTH_DT,
    CAST(CSPB.LAST_CHNG_DTTM AS TIMESTAMP(6)) AS BD_LAST_CHNG_DTTM                
FROM  ${DB_ODS}.DWO_CCB_CS_PTRW_BRTH CSPB 
INNER JOIN  ${DB_BASE}.DWR_CCB_CS_SUBR_PCN CS_PCN 
     ON CS_PCN.CUST_NUMB = CSPB.CUST_NUMB
    AND CS_PCN.SUBR_NUMB = CSPB.SUBR_NUMB
WHERE   CSPB.FILE_DATE = CAST( '${DATE_DATE}' AS DATE) - 7;   

/* -------------------------------------------------------------
 --TEMPORARY TABLE => CS_PTRW_BRTH_TMP1
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE CS_PTRW_BRTH_TMP1 ON COMMIT PRESERVE ROWS AS
SELECT CUST_NUMB ,SUBR_NUMB ,BIRTH_DT
FROM (
SELECT  CS_PCN.CUST_NUMB
       ,CS_PCN.SUBR_NUMB
       ,CS_PCN.BIRTH_DT
       ,ROW_NUMBER() OVER(PARTITION BY CS_PCN.CUST_NUMB,CS_PCN.SUBR_NUMB 
                      ORDER BY CS_PCN.LAST_CHNG_DTTM DESC, CS_PCN.BD_LAST_CHNG_DTTM DESC) AS R_NUM
FROM CS_PTRW_BRTH_TMP0   CS_PCN                   
)CS_S 
WHERE R_NUM = 1;


DROP TABLE IF EXISTS CS_PTRW_BRTH_TMP2;
/* -------------------------------------------------------------
 --TEMPORARY TABLE => CS_PTRW_BRTH_TMP2
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE CS_PTRW_BRTH_TMP2 ON COMMIT PRESERVE ROWS AS
SELECT  SSP.ACCT_ID
       ,SSP.MSISDN
       ,SSP.DOB AS BIRTH_DT
       ,CUST_BIRTH_DT
FROM ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY         AS SSP

JOIN ${DB_COMMON}.SUB_D_PROFILE_CUSTOMER_PARTY_DAILY       AS SC       -- SNP_CUSTOMER 
ON    SSP.PARTY_ID                        = SC.PARTY_ID
AND   SSP.DAY_ID                          = SC.DAY_ID
AND   SC.CUST_TYPE_CD = 'INDIV'
WHERE SSP.DAY_ID = CAST( '${DATE_DATE}' AS DATE) - 7
GROUP BY 1,2,3,4;

DROP TABLE IF EXISTS CS_PTRW_BRTH_TMP3;
CREATE LOCAL TEMPORARY TABLE CS_PTRW_BRTH_TMP3 ON COMMIT PRESERVE ROWS AS
SELECT ACCT_ID
       ,MSISDN 
       ,case when TMP2.SUBR_NUMB IS NOT NULL THEN TMP2.BIRTH_DT 
             ELSE TMP1.BIRTH_DT END as BIRTH_DT
FROM CS_PTRW_BRTH_TMP2 TMP1
LEFT JOIN CS_PTRW_BRTH_TMP1 TMP2
ON  TMP1.ACCT_ID = TMP2.CUST_NUMB 
AND TMP1.MSISDN  = TMP2.SUBR_NUMB;


/* -------------------------------------------------------------
 --TEMPORARY TABLE => VOL_HNDST_FOOTPRINT
----------------------------------------------------------------*/

DROP TABLE IF EXISTS VOL_HNDST_FOOTPRINT;

CREATE LOCAL TEMPORARY TABLE VOL_HNDST_FOOTPRINT ON COMMIT PRESERVE ROWS AS 
SELECT '7' AS OPCO_ID
      ,(CAST( '${DATE_DATE}' AS DATE) - 7) AS DAY_ID
      ,SSP.IMEI_RNG AS HANDSET_ID
      ,CASE WHEN SAP.ACCT_CLASS_CD = 'S' THEN '6'         --SME
            WHEN SAP.ACCT_CLASS_CD = 'C' THEN '7'         --CORPERATE
            ELSE CASE WHEN  CPB.BIRTH_DT IS NULL THEN '0'                 -- UNKNOW
                      WHEN (((CAST( '${DATE_DATE}' AS DATE) - 7) - CPB.BIRTH_DT) /365) <= 15 THEN '1'    -- YFM (YOUNG FAMILY MEMBER)
                      WHEN (((CAST( '${DATE_DATE}' AS DATE) - 7) - CPB.BIRTH_DT) /365) <= 30 THEN '2'    -- YOUTH
                      WHEN (((CAST( '${DATE_DATE}' AS DATE) - 7) - CPB.BIRTH_DT) /365) <= 55 THEN '3'    -- ESTABLISHED
                      ELSE '4'    -- SENIOR
                 END
       END AS SEGMENT_ID
      ,COUNT(*) AS NO_OF_DIFF_IMEI
	  
FROM  ${DB_AGG}.SNP_SBSCRPN_POP          AS SSP

INNER JOIN ${DB_AGG}.SNP_ACCOUNT_POP     AS SAP
ON    SAP.ACCT_ID                         = SSP.ACCT_ID
AND   SAP.DAY_ID                          = SSP.DAY_ID

LEFT OUTER JOIN CS_PTRW_BRTH_TMP3 AS CPB
ON    CPB.ACCT_ID                     = SSP.ACCT_ID
AND   CPB.MSISDN                      = SSP.MSISDN


WHERE SSP.DAY_ID                          = CAST( '${DATE_DATE}' AS DATE) - 7
AND  (SSP.SWOF_DT IS NULL OR SSP.SWOF_DT >= (CAST( '${DATE_DATE}' AS DATE) - 7))
AND   SSP.IMEI_RNG                       IS NOT NULL
GROUP BY 1,2,3,4 ;

/* -------------------------------------------------------------
 --INSERT INTO => VOL_HNDST_FOOTPRINT
----------------------------------------------------------------*/
INSERT INTO VOL_HNDST_FOOTPRINT
SELECT '7' AS OPCO_ID
      ,(CAST( '${DATE_DATE}' AS DATE) - 7) AS DAY_ID
      ,SSP.IMEI_RNG AS HANDSET_ID
      ,CASE WHEN SAP.ACCT_CLASS_CD = 'S' THEN '6'         --SME
            WHEN SAP.ACCT_CLASS_CD = 'C' THEN '7'         --CORPERATE
            ELSE CASE WHEN  CPB.BIRTH_DT IS NULL THEN '0'                 -- UNKNOW
                      WHEN (((CAST( '${DATE_DATE}' AS DATE) - 7) - CPB.BIRTH_DT) /365) <= 15 THEN '1'    -- YFM (YOUNG FAMILY MEMBER)
                      WHEN (((CAST( '${DATE_DATE}' AS DATE) - 7) - CPB.BIRTH_DT) /365) <= 30 THEN '2'    -- YOUTH
                      WHEN (((CAST( '${DATE_DATE}' AS DATE) - 7) - CPB.BIRTH_DT) /365) <= 55 THEN '3'    -- ESTABLISHED
                      ELSE '4'    -- SENIOR
                 END
       END AS SEGMENT_ID
      ,COUNT(*) AS NO_OF_DIFF_IMEI
      
FROM  ${DB_AGG}.SNP_SBSCRPN_PRP          AS SSP

INNER JOIN ${DB_AGG}.SNP_ACCOUNT_PRP     AS SAP
ON    SSP.ACCT_ID                         = SAP.ACCT_ID
AND   SSP.DAY_ID                          = SAP.DAY_ID

LEFT OUTER JOIN CS_PTRW_BRTH_TMP3 AS CPB
ON    CPB.ACCT_ID                     = SSP.ACCT_ID
AND   CPB.MSISDN                      = SSP.MSISDN

WHERE SSP.DAY_ID                          = CAST( '${DATE_DATE}' AS DATE) - 7
AND  (SSP.SWOF_DT IS NULL OR SSP.SWOF_DT >= (CAST( '${DATE_DATE}' AS DATE) - 7))
AND   SSP.IMEI_RNG                       IS NOT NULL
GROUP BY 1,2,3,4 ;


/* -------------------------------------------------------------
 --TEMPORARY TABLE => VOL_OB_HNDST_FOOTPRINT
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_OB_HNDST_FOOTPRINT ON COMMIT PRESERVE ROWS AS 
SELECT OPCO_ID
      ,DAY_ID
      ,HANDSET_ID
      ,SEGMENT_ID
      ,SUM(ZEROIFNULL(NO_OF_DIFF_IMEI)) AS NO_OF_DIFF_IMEI
	  
FROM   VOL_HNDST_FOOTPRINT
GROUP BY 1,2,3,4 ;

DELETE FROM ${DB_AGG}.OB_HNDST_FOOTPRINT
WHERE DAY_ID = CAST('${DATE_DATE}' AS DATE) - 7;

/* -------------------------------------------------------------
 --Insert table target => OB_HNDST_FOOTPRINT
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( OPCO_ID
 ,DAY_ID
 ,HANDSET_ID
 ,SEGMENT_ID
 ,NO_OF_DIFF_IMEI
 ,EDW_SEGMENT_ID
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
SELECT FOOTPRINT.OPCO_ID::INT     AS OPCO_ID
      ,FOOTPRINT.DAY_ID      AS DAY_ID
      ,FOOTPRINT.HANDSET_ID  AS HANDSET_ID
      ,FOOTPRINT.SEGMENT_ID  AS SEGMENT_ID
      ,FOOTPRINT.NO_OF_DIFF_IMEI AS NO_OF_DIFF_IMEI
	  ,NULL                  AS EDW_SEGMENT_ID
      ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0    AS REC_DELETED_FLAG
      ,0    AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	  
FROM  VOL_OB_HNDST_FOOTPRINT FOOTPRINT 
;