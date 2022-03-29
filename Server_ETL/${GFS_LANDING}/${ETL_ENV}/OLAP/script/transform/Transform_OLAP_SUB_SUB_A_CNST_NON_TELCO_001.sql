/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_A_CNST_NON_TELCO_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_A_CNST_NON_TELCO
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SUB_A_CNST_NON_TELCO 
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
#  1.0		Nattawut K.	           17-11-2020	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
CREATE LOCAL TEMPORARY TABLE TEMP_CNST_NON_TELCO 
ON COMMIT PRESERVE ROWS AS(
SELECT
    SVGP.SEQN
   ,SVGP.CNST_SEQN
   ,NTEL.CUST_NUMB
   ,NTEL.SUBR_NUMB
   ,SVGP.SBSCRPN_ID 
   ,SL.SUBR_ID
   ,NTEL.CNST_VRSN
   ,SVGP.CNST_CHNL
   ,SVGP.SVGP_CODE
   ,MAST.SVGP_DESC
   ,SVGP.STRT_DTTM
   ,CASE WHEN NTEL.END_DTTM IS NULL THEN SVGP.END_DTTM ELSE NTEL.END_DTTM END AS END_DTTM
   ,SVGP.CRTD_DTTM
   ,SVGP.CRTD_BY
   ,SVGP.LAST_CHNG_DTTM
   ,SVGP.LAST_CHNG_BY
   
FROM ${DB_ODS}.DWO_CCB_CS_CNST_SVGP AS SVGP

INNER JOIN ${DB_ODS}.DWO_CCB_CS_CNST_NTEL AS NTEL
ON  SVGP.CNST_SEQN = NTEL.SEQN
AND SVGP.SBSCRPN_ID = NTEL.SBSCRPN_ID

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_CNSG_MAST AS MAST
ON  SVGP.SVGP_CODE = MAST.SVGP_CODE
AND MAST.FILE_DATE = '${DATE_DATE}'::DATE

LEFT JOIN ${DB_COMMON}.SBSCRPN_LOGIC AS SL
ON  SVGP.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
AND SVGP.STRT_DTTM BETWEEN  SL.SBSCRPN_START_DT AND SL.SBSCRPN_END_DT  

WHERE (SVGP.STRT_DTTM = '${DATE_DATE}'::DATE OR NTEL.STRT_DTTM = '${DATE_DATE}'::DATE)
)SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

--INSERT INTO TABLE DTPVTT.SUB_A_CNST_NON_TELCO_SUB;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
SEQN
,CNST_SEQN
,CUST_NUMB
,SUBR_NUMB
,SBSCRPN_ID
,SUBR_ID
,CNST_VRSN
,CNST_CHNL
,SVGP_CODE
,SVGP_DESC
,STRT_DTTM
,END_DTTM
,CRTD_DTTM
,CRTD_BY
,LAST_CHNG_DTTM
,LAST_CHNG_BY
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
SELECT SEQN
    ,CNST_SEQN
    ,CUST_NUMB
    ,SUBR_NUMB
    ,SBSCRPN_ID
    ,SUBR_ID
    ,CNST_VRSN
    ,CNST_CHNL
    ,SVGP_CODE
    ,SVGP_DESC
    ,STRT_DTTM
    ,END_DTTM
    ,CRTD_DTTM
    ,CRTD_BY
    ,LAST_CHNG_DTTM
    ,LAST_CHNG_BY
    ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT 
    ,'9999-12-31 23:59:59' AS REC_END_DT  
    ,'0' AS REC_DELETED_FLAG  
    ,'0' AS CTL_ID  
    ,NULL AS INS_PROC_NAME  
    ,NULL AS INS_TXF_BATCHID  
    ,NULL AS UPD_PROC_NAME  
    ,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}':: DATE AS BUSINESS_DATE
FROM TEMP_CNST_NON_TELCO;





