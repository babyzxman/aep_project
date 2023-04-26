/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_SSPND_CHRN_RCY_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MININTH_ADS_SSPND_CHRN_RCY_MNTH
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_MN.ADS_SSPND_CHRN_RCY_MNTH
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
#  Version   Changed By       Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.       2021-01-21       Initial Version
#  2.0       Watcharin KO.    2023-04-26       Modify function TIMESERIES '2592000000000 microseconds' to 1 day
#  ---------------------------------------------------------------------
########################################################################*/
---show view PDUVTMN.V_ADS_SSPND_CHRN_RCY_MNTH;

/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_CNF_PROCESS_ADS_MNTH----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH ;
CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH  as
SELECT
        TABLE_NAME
        ,PROCESS_NAME
        ,MAX(PERIOD_END_DTTM)           AS PERIOD_END_DTTM
        ,MIN(PERIOD_START_DTTM)         AS PERIOD_START_DTTM
        ,MAX(KEY_MNTH)                          AS KEY_MNTH
        ,MIN(PERIOD_START_DATE)         AS PERIOD_START_DATE
        ,MAX(PERIOD_END_DATE)           AS PERIOD_END_DATE
        ,MAX(PREVIOUS_MNTH)             AS PREVIOUS_MNTH
        ,MAX(CAR_PREPARE_DATE)          AS CAR_PREPARE_DATE
        ,MIN(PROCESS_MNTH)                      AS MIN_PROCESS_MNTH
        ,MAX(PROCESS_MNTH)                      AS MAX_PROCESS_MNTH
        ,MAX(NO_OF_DAYS)                        AS NO_OF_DAYS
FROM (
SELECT
        PCS.TABLE_NAME,
        PCS.PROCESS_NAME,
        (((date_part('year'::varchar(4), (PCS.PROCESS_END_DATE)::timestamp))::int * 100) + (date_part('month'::varchar(5), (PCS.PROCESS_END_DATE)::timestamp))::int) AS KEY_MNTH,
        (((date_part('year'::varchar(4), (CLR.CALENDAR_DATE)::timestamp))::int * 100) + (date_part('month'::varchar(5), (CLR.CALENDAR_DATE)::timestamp))::int) AS PROCESS_MNTH,
        (((date_part('year'::varchar(4), (add_months(CLR.CALENDAR_DATE, (-1)))::timestamp))::int * 100) + (date_part('month'::varchar(5), (add_months(CLR.CALENDAR_DATE, (-1)))::timestamp))::int) AS PREVIOUS_MNTH,
        (date_part('day'::varchar(3), (CLR.CALENDAR_DATE)::timestamp))::int AS NO_OF_DAYS,
        (last_day(add_months(CLR.CALENDAR_DATE, (-1))) + 1) AS PERIOD_START_DATE,
        CLR.CALENDAR_DATE AS PERIOD_END_DATE,
        ((last_day(add_months(CLR.CALENDAR_DATE, (-1))) + 1))::timestamp(6) AS PERIOD_START_DTTM,
        (((CLR.CALENDAR_DATE)::timestamp(6) + '1'::interval day) + '-0.000001'::interval second) AS PERIOD_END_DTTM,
        PCS.PROCESS_START_DATE AS CAR_START_DATE,
        PCS.PROCESS_END_DATE AS CAR_END_DATE,
        (PCS.PROCESS_END_DATE + 1) AS CAR_PREPARE_DATE
FROM
(
        SELECT
                CNF.TABLE_NAME,
                PID.PROCESS_NAME,
                CNF.TABLE_TYPE,
                CASE WHEN (CNF.NUM_MNTH_PREPARE = 99) THEN PID.BUSINESS_DATE
                ELSE last_day(add_months(PID.BUSINESS_DATE, ((-1) * (CNF.NUM_MNTH_PREPARE - 1))))
                END AS PROCESS_MONTH_START,
                PID.BUSINESS_DATE AS PROCESS_MONTH_END,
                CASE WHEN (CNF.NUM_MNTH_PREPARE = 99) THEN '1900-01-01'::date
                ELSE (last_day(add_months(PID.BUSINESS_DATE, ((-1) * CNF.NUM_MNTH_PREPARE))) + 1)
                END AS PROCESS_START_DATE,
                PID.BUSINESS_DATE AS PROCESS_END_DATE
        FROM  ${DB_AGG_MN}.CNF_TABLE_PROCESS_MNTH CNF

        JOIN (  SELECT  'ADS_SSPND_CHRN_RCY_MNTH' AS TABLE_NAME,
                                        ADS_SSPND_CHRN_RCY_MNTH.PROCESS_NAME,
                                        case when '${DATE_DATE}'::DATE < last_day(max(ADS_SSPND_CHRN_RCY_MNTH.START_DATE)+ interval '1 day') THEN '${DATE_DATE}'::date
                                                ELSE last_day(max(ADS_SSPND_CHRN_RCY_MNTH.START_DATE)+ interval '1 day') END AS BUSINESS_DATE
                        FROM    ${DB_AGG_MN}.ADS_SSPND_CHRN_RCY_MNTH
                        GROUP BY 'ADS_SSPND_CHRN_RCY_MNTH',ADS_SSPND_CHRN_RCY_MNTH.PROCESS_NAME
        )PID
        ON CNF.TABLE_NAME = PID.TABLE_NAME

) PCS
JOIN (
    SELECT
        DISTINCT last_day((slice_time)::date) AS CALENDAR_DATE
        FROM (  SELECT '${DATE_DATE}'::date AS SAMPLE_DATE FROM v_catalog.dual
                UNION
                SELECT (add_months(to_date(((date_part('year'::varchar(4), (('${DATE_DATE}')::date)::timestamp))::int)::varchar, 'YYYYMMDD'::varchar(8)), -12) -0) AS SAMPLE_DATE
                FROM v_catalog.dual
        ) a
--      TIMESERIES slice_time AS '2592000000000 microseconds' OVER (ORDER BY ((a.SAMPLE_DATE)::varchar)::timestamp)
--      TIMESERIES slice_time AS '29 day' OVER (ORDER BY ((a.SAMPLE_DATE)::varchar)::timestamp)
        TIMESERIES slice_time AS '1 day' OVER (ORDER BY ((a.SAMPLE_DATE)::varchar)::timestamp)

) CLR
ON  (CLR.CALENDAR_DATE >= PCS.PROCESS_MONTH_START)
AND (CLR.CALENDAR_DATE <= PCS.PROCESS_MONTH_END)) AS CNF
group by TABLE_NAME     ,PROCESS_NAME ;


/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_CMN_PO_VLD_SUBR_MNTH----------------------------------
*-----------------------------------------------------------------------------------------*/
--DROP TABLE IF EXISTS DTPVTT.TEMP_CMN_PO_VLD_SUBR_MNTH;
--CREATE TABLE DTPVTT.TEMP_CMN_PO_VLD_SUBR_MNTH AS 
CREATE LOCAL TEMPORARY TABLE TEMP_CMN_PO_VLD_SUBR_MNTH  ON COMMIT PRESERVE ROWS AS
SELECT 
    CUST_MAIN.ROOT_SBSCRPN_ID
    ,CUST_MAIN.CURR_SBSCRPN_ID 
    ,CUST_MAIN.KEY_MNTH
    ,SUM(CUST_ALT.FULL_MNTH_FLG)         AS FULL_MNTH_CNT
    ,MAX(CUST_MAIN.PERIOD_END_DATE + 1) AS CAR_PREPARE_DATE
FROM ${DB_AGG_MN}.BS_CUST_MNTH AS CUST_MAIN
LEFT OUTER JOIN (    
    SELECT NUM_MNTH_PREPARE - 1 AS NUM_MNTH_PREPARE
    FROM ${DB_AGG_MN}.CNF_TABLE_PROCESS_MNTH 
    WHERE TABLE_NAME = 'V_CMN_PO_VLD_SUBR_MNTH') AS CNF
ON 1 =1 

LEFT OUTER JOIN ${DB_AGG_MN}.BS_CUST_MNTH AS CUST_ALT
    ON CUST_ALT.ROOT_SBSCRPN_ID = CUST_MAIN.ROOT_SBSCRPN_ID
    AND CUST_ALT.KEY_MNTH <= CUST_MAIN.KEY_MNTH
    AND CUST_ALT.KEY_MNTH >= (EXTRACT(YEAR FROM ADD_MONTHS(CAST((CAST(CUST_MAIN.KEY_MNTH AS CHAR(6)) || '01') AS DATE )
                            , (-1 * CNF.NUM_MNTH_PREPARE))) * 100) 
                            + EXTRACT(MONTH FROM ADD_MONTHS(CAST((CAST(CUST_MAIN.KEY_MNTH AS CHAR(6)) || '01') AS DATE ) 
                            , (-1 * CNF.NUM_MNTH_PREPARE)))
    AND CUST_ALT.FULL_MNTH_FLG = 1
    
WHERE CUST_MAIN.FULL_MNTH_FLG = 1
AND   CUST_MAIN.ACCT_TYPE_CD = 1
GROUP BY 
    CUST_MAIN.ROOT_SBSCRPN_ID
    ,CUST_MAIN.CURR_SBSCRPN_ID 
    ,CUST_MAIN.KEY_MNTH;

/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_ADS_SSPND_CHRN_RCY_MNTH-------------------------------
*-----------------------------------------------------------------------------------------*/
--DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_SSPND_CHRN_RCY_MNTH;
--CREATE TABLE ${DB_STAGE}.TEMP_ADS_SSPND_CHRN_RCY_MNTH as 
CREATE LOCAL TEMPORARY TABLE TEMP_ADS_SSPND_CHRN_RCY_MNTH  ON COMMIT PRESERVE ROWS AS
SELECT 
    TB_1.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
    ,TB_1.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
    ,TB_1.KEY_MNTH AS KEY_MNTH
    ,CAST((COALESCE(CNF.CAR_PREPARE_DATE - MAIN_1.SSPND_DEBT_2WAY_LST_DT, TB_3.SP_DAYDEBT2WLST + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS SP_DAYDEBT2WLST
    ,CAST((COALESCE(CNF.CAR_PREPARE_DATE - MAIN_1.SSPND_DEBT_1WAY_LST_DT, TB_3.SP_DAYDEBT1WLST + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS SP_DAYDEBT1WLST
    ,CAST((COALESCE(CNF.CAR_PREPARE_DATE - MAIN_1.SSPND_CUST_INIT_LST_DT, TB_3.SP_DAYCUSTLST + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS SP_DAYCUSTLST
    ,CAST((COALESCE(CNF.CAR_PREPARE_DATE - MAIN_1.SSPND_FRAUD_REL_LST_DT, TB_3.SP_DAYFRAUDLST + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS SP_DAYFRAUDLST
    ,CAST((COALESCE(CNF.CAR_PREPARE_DATE - MAIN_1.SSPND_CR_REL_LST_DT, TB_3.SP_DAYCLLST + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS SP_DAYCLLST
    ,CAST((COALESCE(TB_3.INT_SWFRECENCY + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS INT_SWFRECENCY
    ,CAST((COALESCE(TB_3.INT_MNPRECENCY + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS INT_MNPRECENCY
    ,CAST((COALESCE(TB_3.INT_PO2PPMNPRECENCY + CNF.NO_OF_DAYS, NULL)) AS DECIMAL(18,0)) AS INT_PO2PPMNPRECENCY
    ,CNF.PERIOD_END_DTTM AS BUSINESS_DATE
FROM TEMP_CMN_PO_VLD_SUBR_MNTH AS TB_1

INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH  AS CNF
    ON TB_1.KEY_MNTH = CNF.KEY_MNTH
    
LEFT OUTER JOIN (
    SELECT 
        TB_1.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
        ,MAX(TB_2.SSPND_DEBT_2WAY_LST_DT) AS SSPND_DEBT_2WAY_LST_DT
        ,MAX(TB_2.SSPND_DEBT_1WAY_LST_DT) AS SSPND_DEBT_1WAY_LST_DT
        ,MAX(TB_2.SSPND_CUST_INIT_LST_DT) AS SSPND_CUST_INIT_LST_DT
        ,MAX(TB_2.SSPND_FRAUD_REL_LST_DT) AS SSPND_FRAUD_REL_LST_DT
        ,MAX(TB_2.SSPND_CR_REL_LST_DT) AS SSPND_CR_REL_LST_DT
    FROM TEMP_CMN_PO_VLD_SUBR_MNTH AS TB_1
    INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH  AS CNF
    ON 1 = 1
    
    INNER JOIN ${DB_AGG_MN}.BS_SSPND_TXN_MNTH AS TB_2
    ON TB_1.ROOT_SBSCRPN_ID = TB_2.ROOT_SBSCRPN_ID
    
    WHERE     TB_1.KEY_MNTH = CNF.KEY_MNTH
    AND TB_2.KEY_MNTH <= CNF.KEY_MNTH
    GROUP BY 1
) AS MAIN_1
ON TB_1.ROOT_SBSCRPN_ID = MAIN_1.ROOT_SBSCRPN_ID

LEFT OUTER JOIN ${DB_AGG_MN}.ADS_SSPND_CHRN_RCY_MNTH AS TB_3
ON TB_1.ROOT_SBSCRPN_ID = TB_3.ROOT_SBSCRPN_ID
AND TB_3.KEY_MNTH = CNF.PREVIOUS_MNTH
;


/*------------------------------------------------------------------------------------------
*---------------------------------INSERT INTO STAGING TABLE---------------------------------
*-----------------------------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
    ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,KEY_MNTH
    ,SP_DAYDEBT2WLST
    ,SP_DAYDEBT1WLST
    ,SP_DAYCUSTLST
    ,SP_DAYFRAUDLST
    ,SP_DAYCLLST
    ,INT_SWFRECENCY
    ,INT_MNPRECENCY
    ,INT_PO2PPMNPRECENCY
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
    ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,KEY_MNTH
    ,SP_DAYDEBT2WLST
    ,SP_DAYDEBT1WLST
    ,SP_DAYCUSTLST
    ,SP_DAYFRAUDLST
    ,SP_DAYCLLST
    ,INT_SWFRECENCY
    ,INT_MNPRECENCY
    ,INT_PO2PPMNPRECENCY
        ,BUSINESS_DATE    as START_DATE
        ,'9999-12-31'::date as END_DATE
        ,'0'::integer as RECORD_DELETED_FLAG
        ,'0'::integer as CTL_ID
        ,null as PROCESS_ID
        ,null as UPDATE_PROCESS_NAME
        ,null as UPDATE_PROCESS_ID
        ,CAST(BUSINESS_DATE||' 00:00:00' AS TIMESTAMP) AS START_TS
        ,CAST('9999-12-31 23:59:59' AS TIMESTAMP)  END_TS
        ,BUSINESS_DATE
FROM TEMP_ADS_SSPND_CHRN_RCY_MNTH; 



-----------------------------------detete record 
SELECT DROP_PARTITIONS('${DB_AGG_MN}.ADS_SSPND_CHRN_RCY_MNTH', left(replace(cast('${DATE_DATE}' as char(8)),'-',''), 6), left(replace(cast('${DATE_DATE}' as char(8)),'-',''), 6) ,'true');



