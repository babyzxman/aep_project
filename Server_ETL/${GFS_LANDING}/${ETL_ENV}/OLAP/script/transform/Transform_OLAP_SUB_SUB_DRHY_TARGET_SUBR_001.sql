/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DRHY_TARGET_SUBR.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DRHY_TARGET_SUBR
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
#  1.0        Piyawan C.        03-02-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => VOL_DRHY_TARGET_SUBR
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE VOL_DRHY_TARGET_SUBR ON COMMIT PRESERVE ROWS AS 
SELECT  
	 A.DAY_ID 			AS DATE_OF_FILE
	,A.SBSCRPN_ID 			AS SBSCRPN_ID
	,A.ACCT_ID 			AS ACCT_ID
	,A.AOU 				AS AOU
	,A.MSISDN 			AS MSISDN
	,COALESCE(DC.ALRT_TYPE,'')  	AS ARLT_TYPE
	,A.CURR_PKG_CD 			AS CURR_PKG_CD
	,A.SPCL_TYPE_CD 		AS SPCL_TYPE_CD
	,A.SMS_LANG_TYPE_CD 		AS LANG_TYPE_CD
	,COALESCE(DC.SEND_TIME,'')  	AS SEND_TIME 
	,0  				AS CONTROL_SIZE
	,COALESCE(DC.SMS_MESG,'')   	AS SMS_MSG
	,COALESCE(DC.IVR_CODE,'0')  	AS ALERT_IVR
	,COALESCE(DC.SENDER,'')    	AS OB_TYPE
	,CAST(DC.EFFC_DATE AS DATE) 	AS EFFC_DT
	,CAST(DC.EXPR_DATE AS DATE)  	AS EXPR_DT
	,COALESCE(DC.ALRT_CHNL,'')  	AS ARLT_CHNL
	,COALESCE(DC.IVR_MESG ,'')	AS IVR_MESG
	,COALESCE(DC.LAST_CHNG_BY,'') 	AS LAST_CHNG_BY
	,COALESCE(DC.LAST_CHNG_DTTM,'9999-12-31 23:59:59') AS LAST_CHNG_DTTM	
	--- ,CAST(A.DAY_ID ||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
        --- ,'9999-12-31 23:59:59'          AS REC_END_DT
	
FROM  ${DB_AGG}.AUTO_RETEN A 

INNER JOIN ${DB_ODS}.DIM_DEF_DRHPY_CONF DC
ON  A.AOU = DC.AOU 
AND A.SMS_LANG_TYPE_CD = DC.LANG_TYPE_CD
AND A.CO_TYPE_SRC_CD = CASE WHEN UPPER(DC.SENDER)='DTAC' THEN 20 ELSE 10 END
AND A.DAY_ID BETWEEN DC.EFFC_DATE AND DC.EXPR_DATE
AND INSTR('+'||DC.SPCL_TYPE_CD||'+','+'||A.SPCL_TYPE_CD||'+') > 0
AND DC.FILE_DATE = '${DATE_DATE}'::DATE

WHERE A.DAY_ID = CAST('${DATE_DATE}' AS DATE) + 2 ;

DELETE FROM ${DB_AGG}.DRHY_TARGET_SUBR
WHERE DATE_OF_FILE = CAST('${DATE_DATE}' AS DATE) + 2 ;

/* -------------------------------------------------------------
 --Insert/Update => DRHY_TARGET_SUBR
----------------------------------------------------------------*/
INSERT INTO ${DB_AGG}.DRHY_TARGET_SUBR (
        DATE_OF_FILE
        ,SBSCRPN_ID
        ,ACCT_ID
        ,AOU
        ,MSISDN
        ,ARLT_TYPE
	,ARLT_DATE
        ,CURR_PKG_CD
        ,SPCL_TYPE_CD
        ,LANG_TYPE_CD
        ,SEND_TIME 
        ,CONTROL_SIZE 
        ,SMS_MSG
        ,ALERT_IVR
        ,OB_TYPE
        ,EFFC_DT
        ,EXPR_DT
        ,ARLT_CHNL
        ,IVR_MESG
        ,LAST_CHNG_BY
        ,LAST_CHNG_DTTM
        ,REC_START_DT
        ,REC_END_DT
        ,REC_DELETED_FLAG
        ,CTL_ID
        ,INS_PROC_NAME
        ,INS_TXF_BATCHID
        ,UPD_PROC_NAME
        ,UPD_TXF_BATCHID
        ,BUSINESS_DATE
        ,EXECUTION_ID	
        ,PROCESS_NAME	
        ,DW_LAST_UPDATE_TIME
        )     
SELECT  DTS.DATE_OF_FILE	AS DATE_OF_FILE
        ,DTS.SBSCRPN_ID		AS SBSCRPN_ID
        ,DTS.ACCT_ID		AS ACCT_ID
        ,DTS.AOU		AS AOU
        ,DTS.MSISDN		AS MSISDN
        ,DTS.ARLT_TYPE		AS ARLT_TYPE
        ,CAST(NULL AS DATE)	AS ARLT_DATE
        ,CAST(DTS.CURR_PKG_CD AS INT)	AS CURR_PKG_CD
        ,DTS.SPCL_TYPE_CD	AS SPCL_TYPE_CD
        ,DTS.LANG_TYPE_CD	AS LANG_TYPE_CD
        ,DTS.SEND_TIME 		AS SEND_TIME 
        ,DTS.CONTROL_SIZE	AS CONTROL_SIZE
        ,DTS.SMS_MSG  AS SMS_MSG
        ,CAST(DTS.ALERT_IVR AS INT)  AS ALERT_IVR
        ,DTS.OB_TYPE	        AS OB_TYPE
        ,DTS.EFFC_DT	        AS EFFC_DT
        ,DTS.EXPR_DT	        AS EXPR_DT
        ,DTS.ARLT_CHNL	        AS ARLT_CHNL
        ,DTS.IVR_MESG	        AS IVR_MESG
        ,DTS.LAST_CHNG_BY	AS LAST_CHNG_BY
        ,DTS.LAST_CHNG_DTTM	AS LAST_CHNG_DTTM
        ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
        ,'9999-12-31 23:59:59' AS REC_END_DT				
        ,0    AS REC_DELETED_FLAG
        ,0    AS CTL_ID
        ,NULL AS INS_PROC_NAME
        ,NULL AS INS_TXF_BATCHID
        ,NULL AS UPD_PROC_NAME
        ,NULL AS UPD_TXF_BATCHID
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
        ,${EXECUTION_ID}::INT AS EXECUTION_ID	
        ,'SUB_DRHY_TARGET_SUBR' AS PROCESS_NAME	
        ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
	   
FROM  VOL_DRHY_TARGET_SUBR DTS ; 
