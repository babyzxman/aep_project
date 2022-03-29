/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_USG_OUTG_TXN_MNTH.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_CUST_MNTH.sql
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.BS_CUST_MNTH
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
#  1.0		Owat      	  2021-02-23  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
	

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
         ROOT_SBSCRPN_ID 
        ,CURR_SBSCRPN_ID 
        ,KEY_MNTH 
	,FULL_MNTH_FLG
	,DOM_OUTG_VC_SHORT_CNT
	,DOM_OUTG_VC_NORM_CNT
	,DOM_OUTG_VC_LONG_CNT
	,TUMBON_UNQ_CNT
	,TUMBON_ACTIVE_DAY_CNT
	,TUMBON_UNQ_WKND_CNT
	,TUMBON_ACTIVE_DAY_WKND_CNT
	,TUMBON_UNQ_WKDY_CNT
	,TUMBON_ACTIVE_DAY_WKDY_CNT
	,START_DATE 
	,END_DATE 
	,RECORD_DELETED_FLAG 
	,CTL_ID 
	,PROCESS_ID 
	,UPDATE_PROCESS_NAME 
	,UPDATE_PROCESS_ID 
	,START_TS 
	,END_TS 
	,BUSINESS_DATE
)
SELECT
         TB_1.ROOT_SBSCRPN_ID                                                                   AS ROOT_SBSCRPN_ID
        ,TB_1.CURR_SBSCRPN_ID                                                                   AS CURR_SBSCRPN_ID
        ,TB_1.KEY_MNTH                                                                          AS KEY_MNTH
        ,TB_1.FULL_MNTH_FLG                                                                     AS FULL_MNTH_FLG
        ,SUM(TB_2.DOM_OUTG_VC_SHORT_CNT)                                                        AS DOM_OUTG_VC_SHORT_CNT
        ,SUM(TB_2.DOM_OUTG_VC_NORM_CNT)                                                         AS DOM_OUTG_VC_NORM_CNT
        ,SUM(TB_2.DOM_OUTG_VC_LONG_CNT)                                                         AS DOM_OUTG_VC_LONG_CNT
        ,SUM(TB_2.TUMBON_UNQ_CNT)                                                               AS TUMBON_UNQ_CNT
        ,SUM(TB_2.TUMBON_ACTIVE_DAY_CNT)                                                        AS TUMBON_ACTIVE_DAY_CNT
        ,SUM(TB_2.TUMBON_UNQ_WKND_CNT)                                                          AS TUMBON_UNQ_WKND_CNT
        ,SUM(TB_2.TUMBON_ACTIVE_DAY_WKND_CNT)                                                   AS TUMBON_ACTIVE_DAY_WKND_CNT
        ,SUM(TB_2.TUMBON_UNQ_WKDY_CNT)                                                          AS TUMBON_UNQ_WKDY_CNT
        ,SUM(TB_2.TUMBON_ACTIVE_DAY_WKDY_CNT)                                                   AS TUMBON_ACTIVE_DAY_WKDY_CNT
        ,'${DATE_DATE}'::DATE   AS START_DATE
        ,'9999-12-31'           AS END_DATE
        ,'0'                    AS RECORD_DELETED_FLAG
        ,'0'                    AS CTL_ID
        ,NULL                   AS PROCESS_ID
        ,NULL                   AS UPDATE_PROCESS_NAME
        ,NULL                   AS UPDATE_PROCESS_ID
        ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP)       AS START_TS
        ,'9999-12-31 23:59:59'::TIMESTAMP                       AS END_TS
        ,'${DATE_DATE}'::DATE   AS BUSINESS_DATE
FROM  ${DB_AGG_MN}.BS_CUST_MNTH AS TB_1
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS TB_0
ON    TB_1.ROOT_SBSCRPN_ID = TB_0.SUBR_ID
AND   CAST('${MONTH_FDATE} 00:00:00.000000' AS TIMESTAMP(6)) <= TB_0.SBSCRPN_END_DT 
AND   CAST('${MONTH_LDATE} 23:59:59.999999' AS TIMESTAMP(6)) >= TB_0.SBSCRPN_START_DT
INNER JOIN ${DB_STAGE}.TEMP_BS_USG_OUTG_TXN_MNTH AS TB_2
ON    TB_0.CURR_SBSCRPN_ID = TB_2.CHRGD_SBSCRPN_ID
--        AND TB_1.KEY_MNTH = TB_2.KEY_MNTH
WHERE TB_1.KEY_MNTH = ${MONTH_ID} 
GROUP BY 1,2,3,4;

/*
SELECT
         TB_1.ROOT_SBSCRPN_ID                                                                   AS ROOT_SBSCRPN_ID
        ,TB_1.CURR_SBSCRPN_ID                                                                   AS CURR_SBSCRPN_ID
        ,TB_1.KEY_MNTH                                                                          AS KEY_MNTH
        ,TB_1.FULL_MNTH_FLG                                                                     AS FULL_MNTH_FLG
	,TB_2.DOM_OUTG_VC_SHORT_CNT
        ,TB_2.DOM_OUTG_VC_NORM_CNT
        ,TB_2.DOM_OUTG_VC_LONG_CNT
        ,TB_2.TUMBON_UNQ_CNT
        ,TB_2.TUMBON_ACTIVE_DAY_CNT
        ,TB_2.TUMBON_UNQ_WKND_CNT
        ,TB_2.TUMBON_ACTIVE_DAY_WKND_CNT
        ,TB_2.TUMBON_UNQ_WKDY_CNT
        ,TB_2.TUMBON_ACTIVE_DAY_WKDY_CNT
	,'${DATE_DATE}'::DATE 	AS START_DATE
	,'9999-12-31' 		AS END_DATE
	,'0'			AS RECORD_DELETED_FLAG
	,'0'			AS CTL_ID
	,NULL 			AS PROCESS_ID
	,NULL 			AS UPDATE_PROCESS_NAME
	,NULL 			AS UPDATE_PROCESS_ID
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP)	AS START_TS
	,'9999-12-31 23:59:59'::TIMESTAMP 			AS END_TS
	,'${DATE_DATE}'::DATE   AS BUSINESS_DATE
FROM  ${DB_AGG_MN}.BS_CUST_MNTH AS TB_1
INNER JOIN ${DB_STAGE}.TEMP_BS_USG_OUTG_TXN_MNTH AS TB_2
ON    TB_1.CURR_SBSCRPN_ID = TB_2.CHRGD_SBSCRPN_ID
--        AND TB_1.KEY_MNTH = TB_2.KEY_MNTH
WHERE TB_1.KEY_MNTH = ${MONTH_ID} ;
*/

