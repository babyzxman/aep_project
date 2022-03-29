/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_HNDST_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_HNDST_MNTH
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_MN.BS_HNDST_MNTH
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
	
/************************    NORMAL PROCESS   ************************/

/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_CNF_PROCESS_BS_MNTH-----------------------------------
*-----------------------------------------------------------------------------------------*/
--DROP TABLE IF EXISTS TEMP_CNF_PROCESS_BS_MNTH;
--CREATE LOCAL TEMPORARY TABLE TEMP_CNF_PROCESS_BS_MNTH ON COMMIT PRESERVE ROWS AS
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_0;
CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_0 AS
SELECT
     TABLE_NAME ,PROCESS_NAME
    ,MAX(KEY_MNTH)                              AS KEY_MNTH
    ,MAX(NO_OF_DAYS)            AS NO_OF_DAYS
        ,MIN(PERIOD_START_DATE)         AS PERIOD_START_DATE
        ,MAX(PERIOD_END_DATE)           AS PERIOD_END_DATE
        ,MIN(PERIOD_START_DTTM)         AS PERIOD_START_DTTM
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

                JOIN (  SELECT 'BS_HNDST_MNTH'::varchar(30)                              AS TABLE_NAME,
                                case when '${DATE_DATE}'::DATE < last_day(max(BSTM.START_DATE)+ interval '1 day') then '${DATE_DATE}'::DATE
                                else last_day(max(BSTM.START_DATE)+ interval '1 day') END       AS BUSINESS_DATE,
                                        --max(BS_HNDST_MNTH.START_DATE)                          AS BUSINESS_DATE,
                                        BSTM.PROCESS_NAME
                                FROM   ${DB_AGG_MN}.BS_HNDST_MNTH BSTM
                                GROUP BY 1,BSTM.PROCESS_NAME
                                )PID
                ON    CNF.TABLE_NAME = PID.TABLE_NAME
        WHERE CNF.TABLE_TYPE = 'BS'
       )PCS
 )TMP_CNF
 GROUP BY 1,2;

/*------------------------------------------------------------------------------------------
*---------------------------------INSERT INTO STAGING TABLE---------------------------------
*-----------------------------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	ROOT_SBSCRPN_ID,
	CURR_SBSCRPN_ID,
	KEY_MNTH,
	FULL_MNTH_FLG,
	HS_CURR_START_DT,
	HS_CURR_START_MNTH_CNT,
	HS_BRAND,
	HS_MODEL,
	HS_TYPE,
	HS_OS,
	HS_SUPPORT_FLG,
	HS_MULTI_SIM_CNT,
	START_DATE,
	END_DATE,
	RECORD_DELETED_FLAG,
	CTL_ID,
	PROCESS_ID,
	UPDATE_PROCESS_NAME,
	UPDATE_PROCESS_ID,
	START_TS,
	END_TS,
	BUSINESS_DATE
)
SELECT 
	 CAST((BCM.ROOT_SBSCRPN_ID) AS INTEGER) 			AS ROOT_SBSCRPN_ID
	,CAST((BCM.CURR_SBSCRPN_ID) AS INTEGER) 			AS CURR_SBSCRPN_ID
	,CAST((BCM.KEY_MNTH) AS INTEGER) 					AS KEY_MNTH
	,CAST((BCM.FULL_MNTH_FLG) AS INTEGER) 				AS FULL_MNTH_FLG
	,CAST(BCM.CURR_DVC_START_DT AS DATE) 				AS HS_CURR_START_DT
	,CAST((ROUND(CASE WHEN (BCM.CURR_DVC_START_DT IS NULL ) OR (BCM.CURR_DVC_START_DT = '9999-12-31') THEN NULL 
	                                        ELSE ((BCM.PERIOD_END_DATE + 1) - BCM.CURR_DVC_START_DT) / 30.00 
						END, 4)) AS DECIMAL(18,2)) AS HS_CURR_START_MNTH_CNT
	,CAST(DDVC.DVC_BRAND AS VARCHAR(50)) 				AS HS_BRAND
	,CAST(DDVC.DVC_MODEL AS VARCHAR(100)) 				AS HS_MODEL
	,CAST(DDVC.DVC_TYPE AS VARCHAR(50)) 				AS HS_TYPE
	,CAST(DDVC.DVC_OS AS VARCHAR(50)) 				   	AS HS_OS
	,CASE WHEN UPPER(DDVC.DVC_4G_2100_CAPABLE) = 'YES' THEN '4G 2100' 
	      WHEN (UPPER(DDVC.DVC_3G_850_CAPABLE) = 'YES') AND (UPPER(DDVC.DVC_3G_2100_CAPABLE) = 'YES') THEN '3G 850 & 2100' 
		  WHEN (UPPER(DDVC.DVC_3G_850_CAPABLE) = 'YES') AND (UPPER(DDVC.DVC_3G_2100_CAPABLE) = 'NO') THEN '3G 850' 
		  WHEN (UPPER(DDVC.DVC_3G_850_CAPABLE) = 'NO') AND (UPPER(DDVC.DVC_3G_2100_CAPABLE) = 'YES') THEN '3G 2100' 
		  WHEN ((UPPER(DDVC.DVC_3G_850_CAPABLE) = 'NO') AND (UPPER(DDVC.DVC_3G_2100_CAPABLE) = 'NO')) AND (UPPER(DDVC.DVC_4G_2100_CAPABLE) = 'NO') THEN 'NO' 
		  WHEN UPPER(DDVC.DVC_TYPE) = 'UNKNOWN' THEN 'Unknown' 
		  WHEN (COALESCE(BCM.IMEI_RNG, 'N/A')) = 'N/A' THEN 'N/A' 
		  ELSE NULL END                               	AS HS_SUPPORT_FLG
	,CAST((COALESCE(BCM.SCND_SIM_NUM,0) + 1) AS INTEGER)           	AS HS_MULTI_SIM_CNT
	,BCM.PERIOD_END_DATE::date                            	AS START_DATE 
	,'9999-12-31 23:59:59'::date 	                  	AS END_DATE
	,'0' as RECORD_DELETED_FLAG
	,'0' as CTL_ID
	,null as PROCESS_ID
	,null as UPDATE_PROCESS_NAME
	,null UPDATE_PROCESS_ID
	,BCM.PERIOD_END_DATE::timestamp as START_TS
	,'9999-12-31 23:59:59'::timestamp as END_TS	
	,'${DATE_DATE}'::DATE 					AS BUSINESS_DATE
FROM ${DB_AGG_MN}.BS_CUST_MNTH AS BCM
JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_0 AS CNF
ON  BCM.KEY_MNTH = CNF.KEY_MNTH

LEFT OUTER JOIN ${DB_AGG}.DIM_DVC AS DDVC
ON BCM.IMEI_RNG = DDVC.IMEI_RNG;

/*---------------------------------------------------------------------------------------------------------
-------------------------------------- drop partition, temp table  ----------------------------------------
---------------------------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_0;
SELECT DROP_PARTITIONS('${DB_AGG_MN}.BS_HNDST_MNTH', left(cast(replace('${DATE_DATE}','-','') as char(8)), 6), left(cast(replace('${DATE_DATE}','-','') as char(8)), 6) ,'true');


