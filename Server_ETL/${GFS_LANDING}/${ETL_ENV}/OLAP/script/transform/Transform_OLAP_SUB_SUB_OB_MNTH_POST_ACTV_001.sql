/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_OB_MNTH_POST_ACTV.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.OB_MNTH_POST_ACTV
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
#  1.0        Kanokwan R.        25-02-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
-----------------------------------------------------------
-- SWON RSN --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SBSCRPN_PDE ON COMMIT PRESERVE ROWS AS
SELECT A.PARTY_ID,
       A.ACCT_ID AS ACCT_ID,
       B.COMP_CD AS CO_TYPE_SRC_CD,
       A.SBSCRPN_ID AS SBSCRPN_ID,
       A.MSISDN AS MSISDN,
       A.SBSCRPN_STAT_CD,
       A.SWON_DT,
       A.SWON_RSN_CD,
       A.SWON_RSN_NM,
       A.SWOF_DT,
       A.SWOF_RSN_CD,
       A.SWOF_RSN_NM,
       A.FRST_PKG_CD AS FRST_PKGP_CD,
       A.DLR_PARTY_ID,
       A.DLR_NM,
       A.SIM_SRL_NUM,
       A.FRST_PKG_NM AS FRST_PKGP_NM
		 
FROM   ${DB_AGG}.CURR_SBSCRPN_POP  A
       
JOIN   ${DB_AGG}.CURR_ACCOUNT_POP  B
ON     A.PARTY_ID = B.PARTY_ID
AND    A.ACCT_ID  = B.ACCT_ID

WHERE  A.SBSCRPN_CLASS_CD  NOT IN ('S','V')   ----   Not staff and vip
AND    B.ACCT_CLASS_CD = 'I'   ----    Individual customer
AND    A.SWON_DT >=  CAST('${MONTH_FDATE}'||' '||'00:00:00' AS TIMESTAMP(6))       ----   Switch on in current month
AND    A.SWON_DT <=  CAST('${MONTH_LDATE}'||' '||'23:59:59' AS TIMESTAMP(6))       ----   Switch on in current month
;

-----------------------------------------------------------
-- VOL_DLR --
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_DLR ON COMMIT PRESERVE ROWS AS
SELECT  X.PARTY_ID,
        X.ACCT_ID AS ACCT_ID,
        X.CO_TYPE_SRC_CD, --2013-06-27
        X.SBSCRPN_ID AS SBSCRPN_ID,
        X.MSISDN AS MSISDN,
        X.SBSCRPN_STAT_CD,
        X.SWON_DT,
        X.SWON_RSN_CD,
        X.SWON_RSN_NM,
        X.SWOF_DT,
        X.SWOF_RSN_CD,
        X.SWOF_RSN_NM,
        X.FRST_PKGP_CD,
        X.DLR_NM,
        X.SIM_SRL_NUM,
        A.SBSCRPN_ID AS X_SBSCRPN_ID,
        A.DEAL_NUMB AS DLR_NUMB,
	X.FRST_PKGP_NM AS FRST_PKGP_NM
		
FROM VOL_SBSCRPN_PDE X

JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN A
ON   X.SBSCRPN_ID = A.SBSCRPN_ID

WHERE  A.DEAL_NUMB IS NOT NULL 
;

-----------------------------------------------------------
-- VOL_MNTH_POST_ACTV--
-----------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_MNTH_POST_ACTV ON COMMIT PRESERVE ROWS AS
SELECT  B.RETL_CODE AS RETL_CODE,
        A.DLR_NUMB,
        A.DLR_NM,
        SUBSTR(A.SIM_SRL_NUM,3,16) AS SIM_SRL_NUM,
        A.PARTY_ID,
        A.ACCT_ID AS ACCT_ID,
        A.CO_TYPE_SRC_CD,
        A.MSISDN AS MSISDN,
        A.SBSCRPN_STAT_CD,
        A.SWON_DT,
        A.SWON_RSN_CD,
        A.SWON_RSN_NM,
        A.SWOF_DT,
        A.SWOF_RSN_CD,
        A.SWOF_RSN_NM,
        EIS.EIS_DESC_ENG AS EIS_PKGP_NM,
        A.FRST_PKGP_CD,
        A.FRST_PKGP_NM,
        A.X_SBSCRPN_ID AS SBSCRPN_ID
		
FROM    VOL_DLR  A

LEFT JOIN ${DB_BASE}.DWR_CCB_STS_POST_ACTV  B --ONE TIME
ON   A.ACCT_ID = B.CUST_NUMB
AND  A.MSISDN  = B.TELP_NUMB

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_PKPL_PCN PKPL
ON  A.FRST_PKGP_CD = PKPL.PACK_CODE
AND PKPL.FILE_DATE = '${DATE_DATE}'::DATE

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_PKGP_EIS EIS
ON  PKPL.EIS_PKGP = EIS.EIS_PKGP
AND EIS.FILE_DATE = '${DATE_DATE}'::DATE
;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
DELETE FROM ${DB_AGG}.OB_MNTH_POST_ACTV
WHERE  MNTH_ID = '${MONTH_ID}'
OR     MNTH_ID <= TO_CHAR(ADD_MONTHS('${DATE_DATE}'::DATE,-6),'YYYYMM')||'' ;

-----------------------------------------------------------
-- INSERT DATA TO TABLE "OB_MNTH_POST_ACTV"
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( MNTH_ID
,RETL_CODE
,DLR_NUMB
,DLR_NM
,SIM_SRL_NUM
,ACCT_ID
,MSISDN
,SBSCRPN_STAT_CD
,SWON_DT
,SWON_RSN_CD
,SWON_RSN_NM
,SWOF_DT
,SWOF_RSN_CD
,SWOF_RSN_NM
,EIS_PKGP_NM
,FRST_PKGP_CD
,FRST_PKGP_NM
,CO_TYPE_SRC_CD
,MIGRATE_DATE
,CONSENT_FLAG
,CONSENT_TYPE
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
       ,A.RETL_CODE
       ,A.DLR_NUMB
       ,A.DLR_NM
       ,A.SIM_SRL_NUM
       ,A.ACCT_ID
       ,A.MSISDN
       ,A.SBSCRPN_STAT_CD
       ,A.SWON_DT
       ,A.SWON_RSN_CD
       ,A.SWON_RSN_NM
       ,A.SWOF_DT
       ,A.SWOF_RSN_CD
       ,A.SWOF_RSN_NM
       ,A.EIS_PKGP_NM
       ,A.FRST_PKGP_CD
       ,A.FRST_PKGP_NM
       ,A.CO_TYPE_SRC_CD
       ,NULL AS MIGRATE_DATE
       ,NULL AS CONSENT_FLAG
       ,NULL AS CONSENT_TYPE
       ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
       ,'9999-12-31 23:59:59' AS REC_END_DT
       ,0    AS REC_DELETED_FLAG
       ,0    AS CTL_ID
       ,NULL AS INS_PROC_NAME
       ,NULL AS INS_TXF_BATCHID
       ,NULL AS UPD_PROC_NAME
       ,NULL AS UPD_TXF_BATCHID
       ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	 
FROM VOL_MNTH_POST_ACTV  A

JOIN ${DB_AGG}.CURR_CUSTOMER B
ON   A.PARTY_ID = B.PARTY_ID

LEFT JOIN ${DB_AGG}.DIM_ORG_DEMO C
ON   B.ORG_PARTY_ID = C.ORG_PARTY_ID

WHERE C.ORG_PARTY_ID IS NULL ;