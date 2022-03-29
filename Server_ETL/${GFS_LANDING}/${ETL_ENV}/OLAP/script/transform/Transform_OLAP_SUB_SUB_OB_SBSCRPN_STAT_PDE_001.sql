/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_OB_SBSCRPN_STAT_PDE.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.OB_SBSCRPN_STAT_PDE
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

-----------------------------------------------------------
--    SUSPEND  SUBR  --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRPN_SUSP_PDE ON COMMIT PRESERVE ROWS AS
SELECT   SUB_POP.PARTY_ID,
         SUB_POP.ACCT_ID AS ACCT_ID,
         ACCT_POP.COMP_CD AS CO_TYPE_SRC_CD,
         SUB_POP.SBSCRPN_ID AS SBSCRPN_ID,
         SUB_POP.MSISDN AS MSISDN,
         SUB_POP.SBSCRPN_STAT_CD,
         SUB_POP.BLPD_CD,
         SUB_POP.SWON_DT,
         SUB_POP.SWON_RSN_CD,
         SUB_POP.SWON_RSN_NM,
         SUB_POP.SWOF_DT,
         SUB_POP.SWOF_RSN_CD,
         SUB_POP.SWOF_RSN_NM,
         SUB_POP.FRST_PKG_CD,
         PCN.SPND_RESN_CODE AS SBSCRPN_STAT_RSN_CD,
         RSN.SBSCRPN_STAT_RSN_NM,
         RSN.SBSCRPN_STAT_RSN_SRC_CD,
         PCN.CRTD_DTTM AS SBSCRPN_SSPND_DT,
		 ROW_NUMBER() OVER(PARTITION BY SUB_POP.ACCT_ID, SUB_POP.SBSCRPN_ID ORDER BY PCN.CRTD_DTTM DESC ) AS RN
		 
FROM ${DB_AGG}.CURR_SBSCRPN_POP  SUB_POP

JOIN ${DB_AGG}.CURR_ACCOUNT_POP  ACCT_POP
ON   SUB_POP.PARTY_ID = ACCT_POP.PARTY_ID
AND  SUB_POP.ACCT_ID  = ACCT_POP.ACCT_ID

JOIN ${DB_BASE}.DWR_CCB_CS_SBSP_PCN  PCN
ON   SUB_POP.ACCT_ID = PCN.CUST_NUMB
AND  PCN.CRTD_DTTM >=  CAST('${MONTH_FDATE}'||' '||'00:00:00' AS TIMESTAMP(6))
AND  PCN.CRTD_DTTM <=  CAST('${MONTH_LDATE}'||' '||'23:59:59' AS TIMESTAMP(6))

JOIN ${DB_AGG}.MAST_SBSCRPN_STAT_RSN RSN
ON   PCN.SPND_RESN_CODE = RSN.SBSCRPN_STAT_RSN_CD

WHERE SUB_POP.SBSCRPN_CLASS_CD  NOT IN ('S','V')   ----   Not  staff and vip
AND  ACCT_POP.ACCT_CLASS_CD = 'I'                  ----   Individual customer
AND  SUB_POP.SWON_DT >=  ADD_MONTHS(CAST('${MONTH_FDATE}'||' '||'00:00:00' AS TIMESTAMP(6)),-11)  ----   1 Year ago ,    If Current   2009-05-01
AND  SUB_POP.SWON_DT <=  CAST('${DATE_DATE}'||' '||'23:59:59' AS TIMESTAMP(6))  ----   Current ,    If Current   2009-05-01
AND  PCN.SPND_RESN_CODE IN ('2701','2702','2704') -- add code '1082','1083' migrate suspend reason code from 2701 to 2702,2704
;
-----------------------------------------------------------
--    SUSPEND SUBR ROW_NUMBER()=1 --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRPN_SUSP_PDE1 ON COMMIT PRESERVE ROWS AS
SELECT  PDE.PARTY_ID
       ,PDE.ACCT_ID
       ,PDE.CO_TYPE_SRC_CD
       ,PDE.SBSCRPN_ID
       ,PDE.MSISDN
       ,PDE.SBSCRPN_STAT_CD
       ,PDE.BLPD_CD
       ,PDE.SWON_DT
       ,PDE.SWON_RSN_CD
       ,PDE.SWON_RSN_NM
       ,PDE.SWOF_DT
       ,PDE.SWOF_RSN_CD
       ,PDE.SWOF_RSN_NM
       ,PDE.FRST_PKG_CD
       ,PDE.SBSCRPN_STAT_RSN_CD
       ,PDE.SBSCRPN_STAT_RSN_NM
       ,PDE.SBSCRPN_STAT_RSN_SRC_CD
       ,PDE.SBSCRPN_SSPND_DT
		 
FROM VOL_SBSCRPN_SUSP_PDE PDE
WHERE RN = 1
;
-----------------------------------------------------------
-- SWOF  SUBR  --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRPN_SWOF_PDE ON COMMIT PRESERVE ROWS AS
SELECT   SUB_POP.PARTY_ID,
         SUB_POP.ACCT_ID AS ACCT_ID,
         ACCT_POP.COMP_CD AS CO_TYPE_SRC_CD,
         SUB_POP.SBSCRPN_ID AS SBSCRPN_ID,
         SUB_POP.MSISDN AS MSISDN,
         SUB_POP.SBSCRPN_STAT_CD,
         SUB_POP.BLPD_CD,
         SUB_POP.SWON_DT,
         SUB_POP.SWON_RSN_CD,
         SUB_POP.SWON_RSN_NM,
         SUB_POP.SWOF_DT,
         SUB_POP.SWOF_RSN_CD,
         SUB_POP.SWOF_RSN_NM,
         SUB_POP.FRST_PKG_CD
		 
FROM ${DB_AGG}.CURR_SBSCRPN_POP  SUB_POP
     
JOIN ${DB_AGG}.CURR_ACCOUNT_POP  ACCT_POP
ON   SUB_POP.PARTY_ID = ACCT_POP.PARTY_ID
AND  SUB_POP.ACCT_ID  = ACCT_POP.ACCT_ID

WHERE SUB_POP.SBSCRPN_CLASS_CD  NOT IN ('S','V')   ----   Not  staff and vip
AND  ACCT_POP.ACCT_CLASS_CD = 'I'   ----    Individual customer
AND  SUB_POP.SWON_DT >=  ADD_MONTHS(CAST('${MONTH_FDATE}'||' '||'00:00:00' AS TIMESTAMP(6)),-11)  ----   1 Year ago ,    If Current   2009-05-01
AND  SUB_POP.SWON_DT <=  CAST('${MONTH_LDATE}'||' '||'23:59:59' AS TIMESTAMP(6))  ---  Current ,    If Current   2009-05-01
AND  SUB_POP.SWOF_DT >=  CAST('${MONTH_FDATE}'||' '||'00:00:00' AS TIMESTAMP(6))  ---  Switch off subr in  current month
AND  SUB_POP.SWOF_DT <=  CAST('${MONTH_LDATE}'||' '||'23:59:59' AS TIMESTAMP(6))  ---  Switch off subr in  current month
;

-----------------------------------------------------------
-- VOL_SBSCRPN_STAT_PDE --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRPN_STAT_PDE ON COMMIT PRESERVE ROWS AS
SELECT  COALESCE(SUSP.PARTY_ID,SWOF.PARTY_ID) AS PARTY_ID,
        COALESCE(SUSP.ACCT_ID,SWOF.ACCT_ID) AS ACCT_ID,
        COALESCE(SUSP.CO_TYPE_SRC_CD,SWOF.CO_TYPE_SRC_CD) AS CO_TYPE_SRC_CD,
        COALESCE(SUSP.MSISDN,SWOF.MSISDN) AS MSISDN,
        COALESCE(SUSP.SBSCRPN_STAT_CD,SWOF.SBSCRPN_STAT_CD) AS SBSCRPN_STAT_CD,
        COALESCE(SUSP.SWON_DT,SWOF.SWON_DT) AS SWON_DT,
        COALESCE(SUSP.SWON_RSN_CD,SWOF.SWON_RSN_CD) AS SWON_RSN_CD,
        COALESCE(SUSP.SWON_RSN_NM,SWOF.SWON_RSN_NM) AS SWON_RSN_NM,
        SWOF.SWOF_DT,
        SWOF.SWOF_RSN_CD,
        SWOF.SWOF_RSN_NM,
        SUSP.SBSCRPN_SSPND_DT,
        SUSP.SBSCRPN_STAT_RSN_SRC_CD,
        SUSP.SBSCRPN_STAT_RSN_NM,
        COALESCE(SUSP.SBSCRPN_ID,SWOF.SBSCRPN_ID) AS SBSCRPN_ID  -- Add for DTN
		
FROM VOL_SBSCRPN_SUSP_PDE1  SUSP
FULL OUTER JOIN VOL_SBSCRPN_SWOF_PDE  SWOF
ON   SUSP.ACCT_ID    = SWOF.ACCT_ID
AND  SUSP.SBSCRPN_ID = SWOF.SBSCRPN_ID
;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
DELETE FROM ${DB_AGG}.OB_SBSCRPN_STAT_PDE
WHERE  MNTH_ID = '${MONTH_ID}'
--OR     MNTH_ID <= CAST(ADD_MONTHS(CAST('${MONTH_ID}' AS DATE FORMAT 'YYYYMM'),-6) AS DATE FORMAT 'YYYYMM')||'';
OR     MNTH_ID <= TO_CHAR(ADD_MONTHS('${DATE_DATE}'::DATE,-6),'YYYYMM')||'' ;

/* -------------------------------------------------------------
 ----- INSERT DATA TO TABLE OB_SBSCRPN_STAT_PDE -----
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( MNTH_ID
 ,PARTY_ID
 ,ACCT_ID
 ,MSISDN
 ,SBSCRPN_STAT_CD
 ,SWON_DT
 ,SWON_RSN_CD
 ,SWON_RSN_NM
 ,SWOF_DT
 ,SWOF_RSN_CD
 ,SWOF_RSN_NM
 ,SBSCRPN_SSPND_DT
 ,SBSCRPN_STAT_RSN_CD
 ,SBSCRPN_STAT_RSN_NM
 ,CO_TYPE_SRC_CD
 ,MIGRATE_DATE
 ,CONSENT_FLAG
 ,CONSENT_TYPE
 ,EDW_PARTY_ID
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
SELECT '${MONTH_ID}' AS MNTH_ID
      ,PDE.PARTY_ID  AS PARTY_ID               
      ,PDE.ACCT_ID                 AS ACCT_ID                
      ,PDE.MSISDN                  AS MSISDN                 
      ,PDE.SBSCRPN_STAT_CD         AS SBSCRPN_STAT_CD        
      ,PDE.SWON_DT                 AS SWON_DT                
      ,PDE.SWON_RSN_CD             AS SWON_RSN_CD            
      ,PDE.SWON_RSN_NM             AS SWON_RSN_NM            
      ,PDE.SWOF_DT                 AS SWOF_DT                
      ,PDE.SWOF_RSN_CD             AS SWOF_RSN_CD            
      ,PDE.SWOF_RSN_NM             AS SWOF_RSN_NM            
      ,PDE.SBSCRPN_SSPND_DT        AS SBSCRPN_SSPND_DT       
      ,PDE.SBSCRPN_STAT_RSN_SRC_CD AS SBSCRPN_STAT_RSN_CD
      ,PDE.SBSCRPN_STAT_RSN_NM     AS SBSCRPN_STAT_RSN_NM    
      ,PDE.CO_TYPE_SRC_CD          AS CO_TYPE_SRC_CD         
      ,NULL       AS MIGRATE_DATE
      ,NULL       AS CONSENT_FLAG
      ,NULL       AS CONSENT_TYPE
      ,NULL       AS EDW_PARTY_ID
      ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0    AS REC_DELETED_FLAG
      ,0    AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM VOL_SBSCRPN_STAT_PDE PDE

JOIN ${DB_AGG}.CURR_CUSTOMER CUST
ON   PDE.PARTY_ID = CUST.PARTY_ID

LEFT JOIN ${DB_AGG}.DIM_ORG_DEMO ORG
ON   CUST.ORG_PARTY_ID = ORG.ORG_PARTY_ID

WHERE ORG.ORG_PARTY_ID IS NULL ;