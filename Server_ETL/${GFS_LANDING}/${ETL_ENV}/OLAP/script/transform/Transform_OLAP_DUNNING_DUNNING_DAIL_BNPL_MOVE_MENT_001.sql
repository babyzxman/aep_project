/*#######################################################################
#  Script          :  Transform_OLAP_DUNNING_DUNNING_DAIL_BNPL_MOVE_MENT_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DUNNING_DAIL_BNPL_MOVE_MENT
#  Team            :  BI
#  Developer       :  Kosin Y. 
#  SA              :  Kosin Y.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DAIL_BNPL_MOVE_MENT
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
#  1.0		Kosin Y.	  		   2022-03-21  	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

---------------------------------------------------
--                              Move-IN         
---------------------------------------------------

DROP TABLE IF EXISTS VOL_DIM_PKG_SPLMNTRY ; 
DROP TABLE IF EXISTS VOL_DIM_PKG_SPLMNTRY_GROUP ;  

CREATE LOCAL TEMPORARY TABLE VOL_DIM_PKG_SPLMNTRY ON COMMIT PRESERVE ROWS AS (
	SELECT DISTINCT
	    A.ACCT_ID
	FROM ${DB_AGG}.DIM_PKG_SPLMNTRY AS A
	INNER JOIN ${DB_AGG}.MAPP_PACK  AS B
		ON A.PKG_ID = B.OFFER_ID
	WHERE B.PDTP_CD = '212' -- B2B Device Financing Block
	AND DATE '${DATE_DATE}' BETWEEN A.PKG_START_DT::DATE AND A.PKG_END_DT::DATE
)SEGMENTED BY hash(ACCT_ID) ALL NODES ;


CREATE LOCAL TEMPORARY TABLE VOL_DIM_PKG_SPLMNTRY_GROUP ON COMMIT PRESERVE ROWS AS (
	SELECT
	    A.ACCT_ID
		,B.DUNNING_GROUP_CODE AS CURR_ARRRS_PLAN_CD 
	FROM VOL_DIM_PKG_SPLMNTRY  AS A
	INNER JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AS B
		ON A.ACCT_ID = B.ACCT_ID
		AND DATE '${DATE_DATE}' BETWEEN B.RCRD_STRT_DT::DATE AND B.RCRD_END_DT::DATE
)SEGMENTED BY hash(ACCT_ID) ALL NODES ;


TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT  
	DATE '${DATE_DATE}' AS DAY_ID
	,A.ACCT_ID
	,A.CURR_ARRRS_PLAN_CD
	,'BNPL_spnd7' AS NEW_ARRRS_PLAN_CD
	,'move-in' AS MOVE_TYPE
	,DATE '${DATE_DATE}' AS BUSINCESS_DATE 
FROM VOL_DIM_PKG_SPLMNTRY_GROUP AS A
INNER JOIN ${DB_BASE}.DWR_CCB_CS_CUST AS B
	ON A.ACCT_ID = B.CUST_NUMB
LEFT JOIN ${DB_BASE}.DEF_MAST_CRITERIA AS C
	ON UPPER(TRIM(A.CURR_ARRRS_PLAN_CD)) = UPPER(TRIM(C.CRITERIA_VALUE)) 
	AND C.CRITERIA_GROUP = 'Dunning Group' 
	AND C.CRITERIA_DESCRIPTION = 'Exclusion List for BNPL' 
WHERE 1=1
AND B.GRUP_CODE = '0'
AND C.CRITERIA_VALUE IS NULL
  
;
