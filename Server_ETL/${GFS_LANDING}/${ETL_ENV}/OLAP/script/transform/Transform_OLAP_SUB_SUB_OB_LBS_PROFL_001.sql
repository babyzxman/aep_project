/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_OB_LBS_PROFL.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.OB_LBS_PROFL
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
 -- Check Validate Table SNP_MNTH_SUBR_PROFL
----------------------------------------------------------------*/
/*
SELECT CASE WHEN MNTH_ID < 1 THEN THROW_ERROR('SNP_MNTH_SUBR_PROFL as of '||'${PREV_MONTH_ID}'||'  not load') END
FROM
(
SELECT COUNT(DISTINCT MNTH_ID) AS MNTH_ID 
FROM ${DB_AGG}.SNP_MNTH_SUBR_PROFL
WHERE MNTH_ID = '${PREV_MONTH_ID}'
LIMIT 1
) SNP_MNTH_SUBR_PROFL ;
*/
/* -------------------------------------------------------------
 -- Check Validate Table SNP_MNTH_SUBR_PROP
----------------------------------------------------------------*/
/*
SELECT CASE WHEN MNTH_ID < 1 THEN THROW_ERROR('SNP_MNTH_SUBR_PROP as of '||'${MONTH_ID}'||'  not load') END
FROM
(
SELECT COUNT(DISTINCT MNTH_ID) AS MNTH_ID 
FROM ${DB_AGG}.SNP_MNTH_SUBR_PROP
WHERE MNTH_ID = '${PREV_MONTH_ID}'
LIMIT 1
) SNP_MNTH_SUBR_PROP ;
*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => VOL_OB_LBS_PROFL
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_OB_LBS_PROFL ON COMMIT PRESERVE ROWS AS 
SELECT '${DATE_DATE}'::DATE AS PROFL_DT
       ,DAIL_PROFL.SUBR_ID
       ,DAIL_PROFL.ACCT_ID
       ,DAIL_PROFL.MSISDN
       ,CASE WHEN  COALESCE(MNTH_PROFL.DATA_USR_FLG,  DAIL_PROFL.DATA_USR_FLG) = 'Y'  
	           AND  COALESCE(MNTH_PROFL.VC_USR_FLG,  DAIL_PROFL.VC_USR_FLG) = 'Y'     THEN 'Voice&Data'
             WHEN  COALESCE(MNTH_PROFL.DATA_USR_FLG,  DAIL_PROFL.DATA_USR_FLG) = 'Y' THEN 'Data'
             WHEN  COALESCE(MNTH_PROFL.VC_USR_FLG,  DAIL_PROFL.VC_USR_FLG) = 'Y'     THEN 'Voice'
             ELSE 'NA'
        END USG_SGMT
       ,CAST(SUM( COALESCE(MNTH_PROP.DOM_REVN_AMT,0.00)) AS NUMERIC(18,2)) DOM_REVN_AMT
       ,DAIL_PROFL.DTAC_RWRD_SEGMENT AS DTAC_RWRD_SGMT
       ,CASE WHEN CAST(DAIL_PROFL.CURR_DVC_START_DT AS DATE) = DATE'9999-12-31' THEN CAST(NULL AS DATE)
             ELSE CAST(DAIL_PROFL.CURR_DVC_START_DT AS DATE) 
	    END CURR_DVC_START_DT
		
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL DAIL_PROFL

LEFT JOIN ( SELECT * 
             FROM ${DB_AGG}.SNP_MNTH_SUBR_PROFL 
             WHERE MNTH_ID = (SELECT MAX(MNTH_ID) FROM ${DB_AGG}.SNP_MNTH_SUBR_PROFL)
	       ) AS MNTH_PROFL
ON  DAIL_PROFL.SUBR_ID = MNTH_PROFL.SUBR_ID
AND MNTH_PROFL.SUBR_PROFL_TYPE = 'EOM'

LEFT JOIN ( SELECT * 
             FROM ${DB_AGG}.SNP_MNTH_SUBR_PROP
             WHERE MNTH_ID = (SELECT MAX(MNTH_ID) FROM ${DB_AGG}.SNP_MNTH_SUBR_PROP) 
	       ) AS MNTH_PROP
ON DAIL_PROFL.SUBR_ID = MNTH_PROP.SUBR_ID
	
WHERE DAIL_PROFL.DT = '${DATE_DATE}' ::DATE
AND DAIL_PROFL.CCB_STAT_CD IN ('A','S')
GROUP BY 1,2,3,4,5,7,8
;


UPDATE ${DB_AGG}.OB_LBS_PROFL OB_PROFL
SET
     PROFL_DT           = VOL_OB_PROFL.PROFL_DT
    ,ACCT_ID            = VOL_OB_PROFL.ACCT_ID
    ,MSISDN             = VOL_OB_PROFL.MSISDN
    ,USG_SGMT           = VOL_OB_PROFL.USG_SGMT
    ,DOM_REVN_AMT       = VOL_OB_PROFL.DOM_REVN_AMT
    ,DTAC_RWRD_SGMT     = VOL_OB_PROFL.DTAC_RWRD_SGMT
    ,CURR_DVC_START_DT  = VOL_OB_PROFL.CURR_DVC_START_DT
	
FROM VOL_OB_LBS_PROFL as VOL_OB_PROFL 
WHERE OB_PROFL.SUBR_ID = VOL_OB_PROFL.SUBR_ID	
AND ( OB_PROFL.ACCT_ID               <> VOL_OB_PROFL.ACCT_ID
      OR OB_PROFL.MSISDN             <> VOL_OB_PROFL.MSISDN
      OR OB_PROFL.USG_SGMT           <> VOL_OB_PROFL.USG_SGMT
      OR OB_PROFL.DOM_REVN_AMT       <> VOL_OB_PROFL.DOM_REVN_AMT
      OR OB_PROFL.DTAC_RWRD_SGMT     <> VOL_OB_PROFL.DTAC_RWRD_SGMT
      OR OB_PROFL.CURR_DVC_START_DT  <> VOL_OB_PROFL.CURR_DVC_START_DT )
;

/* -------------------------------------------------------------
 --Insert/Update => OB_LBS_PROFL
----------------------------------------------------------------*/
INSERT INTO ${DB_AGG}.OB_LBS_PROFL
( PROFL_DT
 ,SUBR_ID
 ,ACCT_ID
 ,MSISDN
 ,USG_SGMT
 ,DOM_REVN_AMT
 ,DTAC_RWRD_SGMT
 ,CURR_DVC_START_DT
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
SELECT LBS_PROFL.PROFL_DT AS PROFL_DT
      ,LBS_PROFL.SUBR_ID  AS SUBR_ID
      ,LBS_PROFL.ACCT_ID  AS ACCT_ID
      ,LBS_PROFL.MSISDN   AS MSISDN
      ,LBS_PROFL.USG_SGMT AS USG_SGMT
      ,LBS_PROFL.DOM_REVN_AMT   AS DOM_REVN_AMT
      ,LBS_PROFL.DTAC_RWRD_SGMT AS DTAC_RWRD_SGMT
      ,LBS_PROFL.CURR_DVC_START_DT AS CURR_DVC_START_DT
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
      ,'SUB_OB_LBS_PROFL' AS PROCESS_NAME	
      ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
	  
FROM  VOL_OB_LBS_PROFL LBS_PROFL 

LEFT JOIN ${DB_AGG}.OB_LBS_PROFL T3
ON LBS_PROFL.SUBR_ID = T3.SUBR_ID

WHERE T3.SUBR_ID IS NULL
;