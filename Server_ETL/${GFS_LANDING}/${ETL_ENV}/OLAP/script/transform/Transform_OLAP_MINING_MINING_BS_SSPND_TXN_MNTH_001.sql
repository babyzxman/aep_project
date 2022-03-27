/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_SSPND_TXN_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_SSPND_TXN_MNTH.sql
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.BS_SSPND_TXN_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  ${DB_AGG}
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  ${DB_BASE}
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Sasipin S.	  2021-01-21  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/*----------------------------   CNF BS MONTH ----------------------------*/
/*----------------------------   CNF BS MONTH ----------------------------*/
--DROP TABLE IF EXISTS DTPVTT.TEMP_CNF_PROCESS_BS_MNTH_1;
--CREATE TABLE DTPVTT.TEMP_CNF_PROCESS_BS_MNTH_1 AS
CREATE LOCAL TEMPORARY TABLE TEMP_CNF_PROCESS_BS_MNTH ON COMMIT PRESERVE ROWS AS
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

                JOIN (  SELECT 'BS_SSPND_TXN_MNTH'::varchar(30)   AS TABLE_NAME,
                                case when '${DATE_DATE}'::DATE < last_day(max(BSTM.START_DATE)+ interval '1 day') then '${DATE_DATE}'::DATE
                                else last_day(max(BSTM.START_DATE)+ interval '1 day') END       AS BUSINESS_DATE,
                                BSTM.PROCESS_NAME
                        FROM   ${DB_AGG_MN}.BS_SSPND_TXN_MNTH BSTM
                        GROUP BY 1,BSTM.PROCESS_NAME
                                )PID
                ON    CNF.TABLE_NAME = PID.TABLE_NAME
        WHERE CNF.TABLE_TYPE = 'BS'
       )PCS
 )TMP_CNF
 GROUP BY 1,2;


/*--------------------------------------------------------------------------*/
/*--------------------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_BS_SSPND_TXN_MNTH ON COMMIT PRESERVE ROWS AS
(
SELECT 
  CAST((SLG.SUBR_ID) AS INTEGER)           	AS ROOT_SBSCRPN_ID
 ,CAST((BCM.CURR_SBSCRPN_ID) AS INTEGER)   	AS CURR_SBSCRPN_ID
 ,CAST((BCM.KEY_MNTH) AS INTEGER)          	AS KEY_MNTH
 ,CAST((BCM.FULL_MNTH_FLG) AS INT)         	AS FULL_MNTH_FLG
 ,CAST((SUM(CASE WHEN SSRH.SPND_RESN_CODE IN ('2702', '2704', '2705', '2711', '2701') THEN 1 ELSE 0 END)) AS INTEGER) AS SSPND_DEBT_2WAY_CNT
 ,CAST((SUM(CASE WHEN SSRH.SPND_RESN_CODE IN ('2350', '2352', '2311', '2318', '2313', '2301', '2308', '2331') THEN 1 ELSE 0 END)) AS INTEGER) AS SSPND_DEBT_1WAY_CNT
 ,CAST((SUM(CASE WHEN SSRH.SPND_RESN_CODE IN ('2001', '2002', '2005', '2006', '2007') THEN 1 ELSE 0 END)) AS INTEGER) AS SSPND_CUST_INIT_CNT
 ,CAST((SUM(CASE WHEN SSRH.SPND_RESN_CODE IN ('2401', '2403', '2405') THEN 1 ELSE 0 END)) AS INTEGER) AS SSPND_FRAUD_REL_CNT
 ,CAST((SUM(CASE WHEN SSRH.SPND_RESN_CODE IN ('2360', '2206', '2306', '2316') THEN 1 ELSE 0 END)) AS INTEGER) AS SSPND_CR_REL_CNT
 ,CAST((MAX(CASE WHEN SSRH.SPND_RESN_CODE IN ('2702', '2704', '2705', '2711', '2701') THEN SSRH.CRTD_DTTM  END)) AS DATE) AS SSPND_DEBT_2WAY_LST_DT
 ,CAST((MAX(CASE WHEN SSRH.SPND_RESN_CODE IN ('2350', '2352', '2311', '2318', '2313', '2301', '2308', '2331') THEN SSRH.CRTD_DTTM  END)) AS DATE) AS SSPND_DEBT_1WAY_LST_DT
 ,CAST((MAX(CASE WHEN SSRH.SPND_RESN_CODE IN ('2001', '2002', '2005', '2006', '2007') THEN SSRH.CRTD_DTTM  END)) AS DATE) AS SSPND_CUST_INIT_LST_DT
 ,CAST((MAX(CASE WHEN SSRH.SPND_RESN_CODE IN ('2401', '2403', '2405') THEN SSRH.CRTD_DTTM  END)) AS DATE) AS SSPND_FRAUD_REL_LST_DT
 ,CAST((MAX(CASE WHEN SSRH.SPND_RESN_CODE IN ('2360', '2206', '2306', '2316') THEN SSRH.CRTD_DTTM END)) AS DATE) AS SSPND_CR_REL_LST_DT
 ,CNFM.PERIOD_END_DATE                    	AS BUSINESS_DATE
FROM ${DB_AGG_MN}.BS_CUST_MNTH AS BCM

INNER JOIN TEMP_CNF_PROCESS_BS_MNTH CNFM
ON   BCM.KEY_MNTH = CNFM.KEY_MNTH

INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SLG
ON BCM.ROOT_SBSCRPN_ID = SLG.SUBR_ID
AND ( CNFM.PERIOD_START_DTTM <= SLG.SBSCRPN_END_DT AND CNFM.PERIOD_END_DTTM >= SLG.SBSCRPN_START_DT)
 
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SBSP_PCN AS SSRH
ON SLG.CURR_SBSCRPN_ID = SSRH.SBSCRPN_ID

WHERE (SSRH.CRTD_DTTM BETWEEN  CNFM.PERIOD_START_DTTM AND CNFM.PERIOD_END_DTTM)
AND   SSRH.SPND_RESN_CODE IN ('2702', '2704', '2705', '2711','2701','2350', '2352', '2311', '2318', '2313', '2301','2308','2331','2001', '2002', '2005', '2006', '2007','2401', '2403', '2405','2360', '2316','2206','2306')
AND   BCM.ACCT_TYPE_CD = 1
GROUP BY 1, 2, 3, 4,CNFM.PERIOD_END_DATE
);

-- Delete Before insert -----
--DELETE FROM ${DB_AGG_MN}.BS_SSPND_TXN_MNTH
--WHERE  KEY_MNTH in (SELECT KEY_MNTH FROM TEMP_CNF_PROCESS_BS_MNTH);

-- Insert into Target table -----
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(  	ROOT_SBSCRPN_ID 
    	,CURR_SBSCRPN_ID
    	,KEY_MNTH 
    	,FULL_MNTH_FLG 
    	,SSPND_DEBT_2WAY_CNT
    	,SSPND_DEBT_1WAY_CNT
    	,SSPND_CUST_INIT_CNT
    	,SSPND_FRAUD_REL_CNT
    	,SSPND_CR_REL_CNT
    	,SSPND_DEBT_2WAY_LST_DT
    	,SSPND_DEBT_1WAY_LST_DT
    	,SSPND_CUST_INIT_LST_DT
    	,SSPND_FRAUD_REL_LST_DT
    	,SSPND_CR_REL_LST_DT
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
 SELECT ROOT_SBSCRPN_ID
    	,CURR_SBSCRPN_ID
    	,KEY_MNTH
    	,FULL_MNTH_FLG
    	,SSPND_DEBT_2WAY_CNT
    	,SSPND_DEBT_1WAY_CNT
    	,SSPND_CUST_INIT_CNT
    	,SSPND_FRAUD_REL_CNT
    	,SSPND_CR_REL_CNT
    	,SSPND_DEBT_2WAY_LST_DT
    	,SSPND_DEBT_1WAY_LST_DT
    	,SSPND_CUST_INIT_LST_DT
    	,SSPND_FRAUD_REL_LST_DT
    	,SSPND_CR_REL_LST_DT
	,'${DATE_DATE}'::DATE AS START_DATE
        ,'9999-12-31'::DATE AS END_DATE
        ,'0' AS RECORD_DELETED_FLAG
        ,'0' AS CTL_ID
        ,NULL AS PROCESS_ID
        ,NULL AS UPDATE_PROCESS_NAME
        ,NULL AS UPDATE_PROCESS_ID
        ,CAST('${DATE_DATE}'::DATE||' 00:00:00' AS TIMESTAMP) AS START_TS
        ,CAST('9999-12-31 23:59:59' AS TIMESTAMP) AS END_TS
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
 FROM TEMP_BS_SSPND_TXN_MNTH TTT;



----------------DROP TEMP TABLE

SELECT DROP_PARTITIONS('${DB_AGG_MN}.BS_SSPND_TXN_MNTH', left(cast(replace('${DATE_DATE}','-','') as char(8)), 6), left(cast(replace('${DATE_DATE}','-','') as char(8)), 6) ,'true');


