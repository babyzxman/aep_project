/*#######################################################################
#  
#  Project         :  DTAC - AEP
#  Process name    :  SUB_CORP_CUST_PROF_SB_SW_ON.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.CORP_CUST_PROF_SB_SW_ON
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
#  1.0        Piyawan C.        09-02-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

TRUNCATE TABLE ${DB_AGG}.CORP_CUST_PROF_SB_SW_ON;

/* -------------------------------------------------------------
 --Target table => CORP_CUST_PROF_SB_SW_ON
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} 
( SBSCRPN_ID
  ,COMP_CD
  ,COMP_SHRT_NM
  ,SWTCH_ON_DT
  ,PARTY_SRC_ID
  ,SWTCH_ON_CLASS_CD
  ,SWTCH_ON_RSN_CD
  ,SWTCH_ON_RSN_SRC_CD
  ,SWTCH_ON_RSN_NM
  ,SWTCH_ON_RSN_TYPE_CD
  ,SWTCH_ON_RSN_TYPE_NM
  ,SWTCH_ON_RSN_ANLS_CD
  ,SWTCH_ON_RSN_ANLS_NM
  ,SWTCH_ON_RSN_ANLS_GRP_CD
  ,SWTCH_ON_RSN_ANLS_GRP_NM
  ,SWTCH_ON_AREA_NAME
  ,SWTCH_ON_REGION_ID
  ,SWTCH_ON_REGION_NM
  ,SWTCH_ON_LOC_TYPE_CD
  ,SWTCH_ON_LOC_TYPE_NM
  ,SWTCH_ON_LOC_NM
  ,SWTCH_ON_BRANCH_CD
  ,SWTCH_ON_BRANCH_NM
  ,EDW_SWTCH_ON_RSN_CD
  ,EDW_SWTCH_ON_RSN_TYPE_CD
  ,EDW_SWTCH_ON_RSN_ANLS_CD
  ,EDW_SWTCH_ON_REGION_ID
  ,EDW_SWTCH_ON_BRANCH_CD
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
SELECT   CORP.SBSCRPN_ID	    AS SBSCRPN_ID
	,SUB.COMP_CD      	    AS COMP_CD
     	,SUB.COMP_SHRT_NM 	    AS COMP_SHRT_NM
        ,SUB.SWTCH_ON_DT  	    AS SWTCH_ON_DT
     	,NULL                 	    AS PARTY_SRC_ID
     	,SUB.SBSCRPN_CLASS_CD  	    AS SWTCH_ON_CLASS_CD
     	,SUB.SWTCH_ON_RSN_CD   	    AS SWTCH_ON_RSN_CD
	,SUB.SWTCH_ON_RSN_CD   	    AS SWTCH_ON_RSN_SRC_CD
	,SUB.SWTCH_ON_RSN_NM        AS SWTCH_ON_RSN_NM
	,SUB.SWTCH_ON_RSN_TYPE_CD   AS SWTCH_ON_RSN_TYPE_CD
    	,SUB.SWTCH_ON_RSN_TYPE_NM   AS SWTCH_ON_RSN_TYPE_NM
	,SUB.SWTCH_ON_ANLS_CD  	    AS SWTCH_ON_RSN_ANLS_CD
    	,SUB.SWTCH_ON_ANLS_NM  	    AS SWTCH_ON_RSN_ANLS_NM
    	,cast(SUB.SWTCH_ON_ANLS_GRP_CD as int)   AS SWTCH_ON_RSN_ANLS_GRP_CD
	,SUB.SWTCH_ON_ANLS_GRP_NM   AS SWTCH_ON_RSN_ANLS_GRP_NM
	,SUB.SWTCH_ON_AREA_NM  	    AS SWTCH_ON_AREA_NAME
    	,SUB.SWTCH_ON_AREA_ID       AS SWTCH_ON_REGION_ID
	,SUB.SWTCH_ON_AREA_NM       AS SWTCH_ON_REGION_NM
    	,PY_LOCN.locn_type_code     AS SWTCH_ON_LOC_TYPE_CD
    	,SUB.SWTCH_ON_LOCN_TYPE     AS SWTCH_ON_LOC_TYPE_NM
	,SUB.SWTCH_ON_LOCN  	    AS SWTCH_ON_LOC_NM
	,PY_LOCN.brnc_code     	    AS SWTCH_ON_BRANCH_CD
    	,SUB.SWTCH_ON_BRNC  	    AS SWTCH_ON_BRANCH_NM
        ,NULL                       AS EDW_SWTCH_ON_RSN_CD
        ,NULL                       AS EDW_SWTCH_ON_RSN_TYPE_CD
        ,NULL                       AS EDW_SWTCH_ON_RSN_ANLS_CD
        ,NULL                       AS EDW_SWTCH_ON_REGION_ID
        ,NULL                       AS EDW_SWTCH_ON_BRANCH_CD				
	,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
        ,'9999-12-31 23:59:59' AS REC_END_DT
        ,0    AS REC_DELETED_FLAG
        ,0    AS CTL_ID
        ,NULL AS INS_PROC_NAME
        ,NULL AS INS_TXF_BATCHID
        ,NULL AS UPD_PROC_NAME
        ,NULL AS UPD_TXF_BATCHID
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
		
FROM  ${DB_AGG}.CORP_CUST_PROF CORP 

LEFT JOIN ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY SUB
ON    CORP.SBSCRPN_ID  = SUB.SBSCRPN_ID
AND   SUB.DAY_ID  = '${DATE_DATE}'::DATE

LEFT JOIN (SELECT * 
           FROM ${DB_ODS}.DIM_CCB_PY_LOCN 
		   WHERE FILE_DATE = (SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_PY_LOCN)
		   )PY_LOCN
ON SUB.SWTCH_ON_LOCN_TYPE = PY_LOCN.locn_name
; 