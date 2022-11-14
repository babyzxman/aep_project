/*#######################################################################
#  Script          :  Transform_OLAP_DUNNING_DUNNING_DAIL_KXGD_MOVE_MENT_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DUNNING_DAIL_KXGD_MOVE_MENT
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DAIL_KXGD_MOVE_MENT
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
#  1.0		Sasipin S.	  2021-04-02  	 Initial Version
#  1.1		Kosin Y.	  2022-11-14	 Add Condition Exclude 'DeviceLock_spnd7' , 'New/MNP Port In-Individual_Spnd7' in step Move-out
#  ---------------------------------------------------------------------
########################################################################*/
--------DUNNING_DAIL_KXGD_MOVE_MENT
---------------------------------------------------
--                              Move-IN         
---------------------------------------------------
truncate table ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT DISTINCT 
	MOVEIN.FILE_DATE AS DAY_ID
	,MOVEIN.ACCT_ID AS ACCT_ID
	,HIST.DUNNING_GROUP_CODE AS CURR_ARRRS_PLAN_CD
	,COALESCE(CRITERIA.CRITERIA_VALUE, HIST.DUNNING_GROUP_CODE, 'DeviceLock_spnd7') AS NEW_ARRRS_PLAN_CD
	,'move-in' AS MOVE_TYPE
	,('${DATE_DATE}'||' 00:00:00')::TIMESTAMP AS REC_START_DT
	,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
	,'0'::INTEGER AS REC_DELETED_FLAG
	,'0'::INTEGER AS CTL_ID
	,'DUNNING_DAIL_KXGD_MOVE_MENT' AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID 
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_CBS_QUERY_MOVEIN AS MOVEIN

LEFT JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AS HIST
	ON MOVEIN.ACCT_ID = HIST.ACCT_ID
	AND MOVEIN.FILE_DATE BETWEEN HIST.RCRD_STRT_DT::DATE AND HIST.RCRD_END_DT::DATE

LEFT JOIN ${DB_AGG}.IM_DEF_MAST_CRITERIA AS CRITERIA
	ON HIST.DUNNING_GROUP_CODE = CRITERIA.CRITERIA_CONSTANT
	AND CRITERIA.CRITERIA_GROUP = 'Knox Guard' 

WHERE MOVEIN.FILE_DATE  = '${DATE_DATE}'::DATE  ;

---------------------------------------------------
--                              Move-Out        
---------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT 
	DAY_ID
	,ACCT_ID
	,CURR_ARRRS_PLAN_CD
	,NEW_ARRRS_PLAN_CD
	,'move-out' AS MOVE_TYPE 
	,('${DATE_DATE}'||' 00:00:00')::TIMESTAMP AS REC_START_DT
	,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
	,'0'::INTEGER AS REC_DELETED_FLAG
	,'0'::INTEGER AS CTL_ID
	,'DUNNING_DAIL_KXGD_MOVE_MENT' AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID 
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM (
	SELECT DISTINCT
		MOVEOUT.FILE_DATE AS DAY_ID
		,MOVEOUT.ACCT_ID
		,HIST_1.DUNNING_GROUP_CODE AS CURR_ARRRS_PLAN_CD 
		,COALESCE(HIST_2.DUNNING_GROUP_CODE, 'Mid AOU Forgetful') AS NEW_ARRRS_PLAN_CD  
		,ROW_NUMBER() OVER(PARTITION BY MOVEOUT.FILE_DATE, MOVEOUT.ACCT_ID  ORDER BY HIST_2.RCRD_STRT_DT DESC) AS ROW_N
	FROM DTPVTO.DWO_CBS_QUERY_MOVEOUT AS MOVEOUT

	LEFT JOIN DTPVTB.DWR_ACCT_DUNNING_GROUP_HIST AS HIST_1
		ON MOVEOUT.ACCT_ID = HIST_1.ACCT_ID
		AND MOVEOUT.FILE_DATE BETWEEN HIST_1.RCRD_STRT_DT::DATE AND HIST_1.RCRD_END_DT::DATE

	LEFT JOIN DTPVTB.DWR_ACCT_DUNNING_GROUP_HIST AS HIST_2
		ON MOVEOUT.ACCT_ID = HIST_2.ACCT_ID
		AND HIST_1.RCRD_STRT_DT <> HIST_2.RCRD_STRT_DT
		AND HIST_1.RCRD_END_DT <> HIST_2.RCRD_END_DT 
		AND HIST_2.RCRD_STRT_DT <= MOVEOUT.FILE_DATE 
		AND HIST_2.DUNNING_GROUP_CODE not in ('DeviceLock_spnd7' , 'New/MNP Port In-Individual_Spnd7')

	WHERE MOVEOUT.FILE_DATE = DATE'${DATE_DATE}' 
	
	
	) AS MOVE_OUT
WHERE ROW_N = 1 ;




---------------------------------------------------
--                              Delete by DAY_ID     
---------------------------------------------------
DELETE FROM DTPVTA.DAIL_KXGD_MOVE_MENT  WHERE DAY_ID = DATE'${DATE_DATE}' ;


        
       
      

