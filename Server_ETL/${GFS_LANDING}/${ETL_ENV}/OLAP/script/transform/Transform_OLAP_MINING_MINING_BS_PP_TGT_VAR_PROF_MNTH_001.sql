/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_PP_TGT_VAR_PROF_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_PP_TGT_VAR_PROF_MNTH
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_MN.BS_PP_TGT_VAR_PROF_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Sasipin S.	  2021-01-21  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/*----------------------------   CNF BS MONTH ----------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1;
CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1 AS
SELECT
    TABLE_NAME ,PROCESS_NAME
    ,MAX(KEY_MNTH)              AS KEY_MNTH
    ,MAX(NO_OF_DAYS)            AS NO_OF_DAYS
	,MIN(PERIOD_START_DATE)     AS PERIOD_START_DATE
	,MAX(PERIOD_END_DATE)       AS PERIOD_END_DATE
	,MIN(PERIOD_START_DTTM)     AS PERIOD_START_DTTM
	,MAX(PERIOD_END_DTTM)       AS PERIOD_END_DTTM
	,MIN(CAR_START_DATE)        AS CAR_START_DATE
	,MAX(CAR_END_DATE)          AS CAR_END_DATE
	,MAX(CAR_PREPARE_DATE)      AS CAR_PREPARE_DATE
FROM (
SELECT  PCS.TABLE_NAME,
        PCS.PROCESS_NAME,
        (((date_part('year'::varchar(4), (PCS.PROCESS_END_DATE)::timestamp))::int * 100) + (date_part('month'::varchar(5), (PCS.PROCESS_END_DATE)::timestamp))::int) AS KEY_MNTH,
        (PCS.PROCESS_END_DATE - last_day(add_months(PCS.PROCESS_END_DATE, (-1)))) AS NO_OF_DAYS,
        PCS.PROCESS_START_DATE                                  AS PERIOD_START_DATE,
        PCS.PROCESS_END_DATE                                    AS PERIOD_END_DATE,
        (PCS.PROCESS_START_DATE)::timestamp(6)  AS PERIOD_START_DTTM,
        (((PCS.PROCESS_END_DATE)::timestamp(6) + '1'::interval day) + '-0.000001'::interval second) AS PERIOD_END_DTTM,
        PCS.PROCESS_START_DATE AS CAR_START_DATE,
        PCS.PROCESS_END_DATE AS CAR_END_DATE,
        (PCS.PROCESS_END_DATE + 1) AS CAR_PREPARE_DATE
 FROM ( SELECT  CNF.TABLE_NAME,
                        PID.PROCESS_NAME,
                        CASE WHEN (CNF.NUM_MNTH_PREPARE = 99) THEN '1900-01-01'::date
                                     ELSE (last_day(add_months(PID.BUSINESS_DATE, ((-1) * CNF.NUM_MNTH_PREPARE))) + 1) END AS PROCESS_START_DATE,
                        PID.BUSINESS_DATE AS PROCESS_END_DATE
                FROM  ${DB_AGG_MN}.CNF_TABLE_PROCESS_MNTH CNF

                JOIN (  SELECT 'BS_PP_TGT_VAR_PROF_MNTH'::varchar(30)	AS TABLE_NAME,
                                case when '${DATE_DATE}'::DATE < last_day(max(BSTM.START_DATE)+ interval '1 day') then '${DATE_DATE}'::DATE
                                else last_day(max(BSTM.START_DATE)+ interval '1 day') END       AS BUSINESS_DATE,
                                BSTM.PROCESS_NAME
                        FROM   ${DB_AGG_MN}.BS_PP_TGT_VAR_PROF_MNTH BSTM
                        GROUP BY 1,BSTM.PROCESS_NAME
                                )PID
                ON    CNF.TABLE_NAME = PID.TABLE_NAME
        WHERE CNF.TABLE_TYPE = 'BS'
       )PCS
 )TMP_CNF
 GROUP BY 1,2;


/*------------------------------------------------------------------------------------------
*----------------------------------------TEMP_PP_TGT_1--------------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS  ${DB_STAGE}.TEMP_PP_TGT_1;
CREATE TABLE ${DB_STAGE}.TEMP_PP_TGT_1 AS 
SELECT 
	 SDSP.SUBR_ID 								AS ROOT_SBSCRPN_ID
	,SDSP.CURR_SBSCRPN_ID 						AS CURR_SBSCRPN_ID
	,(EXTRACT(YEAR FROM SDSP.DT) * 100) + EXTRACT(MONTH FROM SDSP.DT) AS KEY_MNTH
	,SDSP.DT 									AS ANALYSIS_DATE
	,SDSP.ACCT_ID 							    AS ACCT_ID
	,SDSP.MSISDN 								AS MSISDN
	,CAST(SDSP.SWTCH_ON_DT AS DATE) 			AS SWTCH_ON_DT
	--,CAST(DSP.SWTCH_OFF_DT AS DATE) AS SWTCH_OFF_DT
	--,CAST((DSIS.SUBR_STAT_NM) AS VARCHAR(35)) AS SUBR_STAT_NM
	,CAST(SDSP.IN_SE_DTTM AS DATE) 				AS SE_DT
	,CAST(SDSP.IN_CE_DTTM AS DATE) 				AS CE_DT
	,CAST((CASE WHEN SDSP.IN_STAT_CD = 6 THEN NULL WHEN SDSP.DT < CAST(SDSP.IN_CE_DTTM AS DATE) THEN 0 ELSE (SDSP.DT - CAST(SDSP.IN_CE_DTTM AS DATE)) + 1 END) AS INTEGER) AS CE_DAY
	,CAST((CASE WHEN SDSP.COMP_CD = 10 THEN 'DTAC' WHEN SDSP.COMP_CD = 20 THEN 'DTN' END) AS VARCHAR(10)) AS COMP_CD
    ,SDSP.IN_STAT_CD                            AS IN_STAT_CD
    ,CNF.PERIOD_START_DATE                      AS PERIOD_START_DATE 
    ,CNF.PERIOD_END_DATE                        AS PERIOD_END_DATE 
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL AS SDSP
INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1 CNF
ON   SDSP.DT BETWEEN CNF.PERIOD_START_DATE AND CNF.PERIOD_END_DATE 

WHERE SDSP.IN_STAT_CD IN ('2','3','4','5','6') 
AND   SDSP.ACCT_TYPE_CD = 0
AND   SDSP.SBSCRPN_CLASS_CD NOT IN ('S', 'V');

--select count(*) FROM ${DB_STAGE}.TEMP_PP_TGT_1

/*------------------------------------------------------------------------------------------
*----------------------------------------TEMP_PP_TGT_2--------------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS  ${DB_STAGE}.TEMP_PP_TGT_2;
CREATE TABLE ${DB_STAGE}.TEMP_PP_TGT_2 AS 
SELECT TGT_1.*
	  ,CAST(DSP.SWTCH_OFF_DT AS DATE)           AS SWTCH_OFF_DT
	  ,CAST((DSIS.SUBR_STAT_NM) AS VARCHAR(35)) AS SUBR_STAT_NM
FROM   ${DB_STAGE}.TEMP_PP_TGT_1  TGT_1

INNER JOIN ${DB_AGG}.DIM_SUBR_PROFL AS DSP
	ON TGT_1.ROOT_SBSCRPN_ID = DSP.SUBR_ID
		
LEFT OUTER JOIN ${DB_AGG_MN}.DIM_SUBR_IN_STAT AS DSIS
	ON TGT_1.IN_STAT_CD = DSIS.SUBR_STAT_CD
		
WHERE (DSP.SWTCH_OFF_DT >= TGT_1.PERIOD_START_DATE  AND DSP.SWTCH_OFF_DT >= TGT_1.ANALYSIS_DATE)
	OR DSP.SWTCH_OFF_DT IS NULL;


/*------------------------------------------------------------------------------------------
*--------------------------------INSERT INTO STAGING TABLE----------------------------------
*-----------------------------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	 ROOT_SBSCRPN_ID
	,CURR_SBSCRPN_ID
	,KEY_MNTH
	,ANALYSIS_DATE
	,ACCT_ID
	,MSISDN
	,SWTCH_ON_DT
	,SWTCH_OFF_DT
	,SUBR_STAT_NM
	,SE_DT
	,CE_DT
	,CE_DAY
	,COMP_CD
    	,START_DATE
	,END_DATE
	,RECORD_DELETED_FLAG
	,CTL_ID
	,PROCESS_ID
	,UPDATE_PROCESS_NAME
	,UPDATE_PROCESS_ID
	,START_TS
	,END_TS
	,BUSINESS_DATE   )
SELECT 
	 ROOT_SBSCRPN_ID
	,CURR_SBSCRPN_ID
	,KEY_MNTH
	,ANALYSIS_DATE
	,ACCT_ID
	,MSISDN
	,SWTCH_ON_DT
	,COALESCE (SWTCH_OFF_DT,'9999-12-31')
	,SUBR_STAT_NM
	,SE_DT
	,CE_DT
	,CE_DAY
	,COMP_CD
    --,IN_STAT_CD
    --,PERIOD_START_DATE 
    --,PERIOD_END_DATE
        ,'${DATE_DATE}'::DATE START_DATE
        ,'9999-12-31'::DATE END_DATE
        ,'0'::INTEGER AS RECORD_DELETED_FLAG
        ,'0'::INTEGER AS CTL_ID
        ,NULL PROCESS_ID
        ,NULL UPDATE_PROCESS_NAME
        ,NULL UPDATE_PROCESS_ID
        ,'${DATE_DATE} 00:00:00'::TIMESTAMP START_TS
        ,'9999-12-31 23:59:59'::TIMESTAMP END_TS
        ,'${DATE_DATE}'::DATE BUSINESS_DATE        
FROM ${DB_STAGE}.TEMP_PP_TGT_2
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13;


----------------DROP TEMP TABLE
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PP_TGT_1;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PP_TGT_2;


--DELETE FROM ${DB_AGG_MN}.BS_PP_TGT_VAR_PROF_MNTH
--WHERE KEY_MNTH = left(cast(replace('${DATE_DATE}','-','') as char(8)), 6);
SELECT DROP_PARTITIONS('${DB_AGG_MN}.BS_PP_TGT_VAR_PROF_MNTH', left(cast(replace('${DATE_DATE}','-','') as char(8)), 6), left(cast(replace('${DATE_DATE}','-','') as char(8)), 6) ,'true');
