/*#######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_CORP_CRDT_NOTE_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_CORP_CRDT_NOTE 
#  Team          :  BI
#  Developer     :  Kosin Yodped
#  SA            :  Gun Thep-injai
#  Description   :  Summay Payment Credit Note 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.CORP_CRDT_NOTE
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Puvadee I.       2020-09-29         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

SELECT DROP_PARTITIONS('${DB_AGG}.CORP_CRDT_NOTE','${DATE_DATE}','${DATE_DATE}','true');
SELECT PARTITION_TABLE('${DB_AGG}.CORP_CRDT_NOTE');

 
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	ACCT_ID
	,BILL_STMT_ID
	,INV_ID
	,CRDT_NOTE_DOCM_NUMB
	,ADJ_DT
	,ADJ_AMT
	,INV_ADJ_RSN_CD
	,INV_ADJ_TYPE_CD
	,CRTD_BY
	,PMT_TYPE_SRC_CD
	,PMT_TYPE_DESC
	,LOCN_CODE
	,TRNS_DATE
	,COMP_CD
	,COMP_SHRT_NM
	,BUSINESS_DATE
)
SELECT
	MCA.ACCT_ID AS ACCT_ID
	,MCA.BILL_STMT_ID AS BILL_STMT_ID
	,COALESCE(MCA.HOST_INV_NUM,MCA.BILL_STMT_ID) AS INV_ID
	,CAST(PMT.RCPT_HOST_NUM AS VARCHAR(50)) AS CRDT_NOTE_DOCM_NUMB
	,AIP.ALLC_DTTM AS ADJ_DT
	,AIP.ALLC_AMT AS ADJ_AMT
	,NULL AS INV_ADJ_RSN_CD
	,NULL AS INV_ADJ_TYPE_CD
	,PMT.PMT_BY_USER_CD AS CRTD_BY
	,COALESCE(PMT.PMT_RSN_CD , PMT.RVSL_RSN_CD) AS PMT_TYPE_SRC_CD
	,DRC.DESCRIPTION AS PMT_TYPE_DESC
	,PMT.PMT_BY_LOCN_CD AS LOCN_CODE
	,PMT.PMT_DTTM AS TRNS_DATE
	,MCA.COMP_CD AS COMP_CD
	,MCA.COMP_SHRT_NM AS COMP_SHRT_NM
    ,CAST(AIP.ALLC_DTTM  AS DATE)::DATE AS BUSINESS_DATE 
FROM ${DB_AGG}.MNTH_CORP_AIRTM AS MCA 
INNER JOIN ${DB_COMMON}.PMT_T_PAYMENT_ALLOC_DAILY AS AIP
	ON MCA.BILL_STMT_ID = AIP.INV_ID 
INNER JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY AS PMT
	ON AIP.PMT_ID = PMT.PMT_ID
LEFT JOIN ${DB_BASE}.DWR_CBS_AR_DIC_REASON_CODE AS DRC
	ON  COALESCE(PMT.PMT_RSN_CD ,PMT.RVSL_RSN_CD) = DRC.REASON_CODE
	AND PMT.COMP_CD = DRC.COMP_CD 
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE AS DCT
	ON PMT.COMP_CD = DCT.CO_TYPE_CD
WHERE MCA.FLAG = 'H'
AND PMT.PMT_CLASS_DESC = 'Adjustment'
AND PMT.PMT_TYPE_CD = 'CNT' /*Credit Notes*/ 
AND CAST(AIP.ALLC_DTTM  AS DATE) = '${DATE_DATE}' 
; 
