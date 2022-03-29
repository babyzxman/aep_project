/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_DTAC_REWARD_SEGMENT_HIST_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTB.DWR_DTAC_REWARD_SEGMENT_HIST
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
#  1.0  	 Krailas s.            28-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DWR_DTAC_REWARD_SEGMENT_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}  (
	SBSCRPN_ID,
	SEGMENT,
	SEG_START_DT,
	SEG_END_DT,
	VIP_FLAG,
	MNUL_ADD_FLAG,
	PACK_CODE,
	FILE_NAME,
	FILE_DATE,
	RCRD_STRT_DT	
)
SELECT 
	SBSCRPN_ID,
        SEGMENT,
        SEG_START_DT,
        SEG_END_DT,
        VIP_FLAG,
        MNUL_ADD_FLAG,
	'02'||PACK_CODE as PACK_CODE,
        FILE_NAME,
        FILE_DATE,
        '${DATE_DATE} 00:00:00'::TIMESTAMP AS RCRD_STRT_DT
FROM ${DB_ODS}.dwo_dtac_reward_payment 
WHERE FILE_DATE = '${DATE_DATE}'::DATE
LIMIT 1 OVER (PARTITION BY SBSCRPN_ID ORDER BY SEG_START_DT DESC , SEG_END_DT DESC); 








