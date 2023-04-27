/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_SSPND_CHRN_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_ADS_SSPND_CHRN_MNTH
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_MN.ADS_SSPND_CHRN_MNTH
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

----show view PDUVTMN.V_ADS_SSPND_CHRN_MNTH;

/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_CNF_PROCESS_ADS_MNTH----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH_2;
CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH_2 as 
SELECT 
    TABLE_NAME
    ,PROCESS_NAME
    ,MAX(PERIOD_END_DTTM)         AS PERIOD_END_DTTM
    ,MIN(PERIOD_START_DTTM)     AS PERIOD_START_DTTM
    ,MAX(KEY_MNTH)                 AS KEY_MNTH
    ,MIN(PERIOD_START_DATE)     AS PERIOD_START_DATE
    ,MAX(PERIOD_END_DATE)         AS PERIOD_END_DATE
    ,MAX(PREVIOUS_MNTH)         AS PREVIOUS_MNTH
    ,MAX(CAR_PREPARE_DATE)         AS CAR_PREPARE_DATE    
    ,MIN(PROCESS_MNTH)            AS MIN_PROCESS_MNTH
    ,MAX(PROCESS_MNTH)            AS MAX_PROCESS_MNTH
    ,MAX(NO_OF_DAYS)            AS NO_OF_DAYS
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

        JOIN (  SELECT  'ADS_SSPND_CHRN_MNTH' AS TABLE_NAME,
                                        ADS_SSPND_CHRN_MNTH.PROCESS_NAME,
                                        CASE WHEN '${DATE_DATE}'::DATE < last_day(max(ADS_SSPND_CHRN_MNTH.START_DATE) + interval '1 day') THEN '${DATE_DATE}'::DATE
                                        ELSE last_day(max(ADS_SSPND_CHRN_MNTH.START_DATE) + interval '1 day') END AS BUSINESS_DATE
                                        --last_day(max(ADS_SSPND_CHRN_MNTH.START_DATE)) AS BUSINESS_DATE
                        FROM    ${DB_AGG_MN}.ADS_SSPND_CHRN_MNTH
                        --WHERE KEY_MNTH = '202012'
                        GROUP BY 'ADS_SSPND_CHRN_MNTH',ADS_SSPND_CHRN_MNTH.PROCESS_NAME
        )PID
        ON CNF.TABLE_NAME = PID.TABLE_NAME

) PCS

JOIN (
    SELECT
        last_day((slice_time)::date) AS CALENDAR_DATE
        FROM ( SELECT '${DATE_DATE}'::DATE AS SAMPLE_DATE FROM v_catalog.dual
               UNION
               SELECT (add_months(to_date(((date_part('year'::varchar(4), (('${DATE_DATE}')::date)::timestamp))::int)::varchar, 'YYYYMMDD'::varchar(8)), -12) -0) AS SAMPLE_DATE
               FROM v_catalog.dual
        ) a
--      TIMESERIES slice_time AS '2592000000000 microseconds' OVER (ORDER BY ((a.SAMPLE_DATE)::varchar)::timestamp)
        TIMESERIES slice_time AS '1 day' OVER (ORDER BY ((a.SAMPLE_DATE)::varchar)::timestamp)

) CLR
ON  (CLR.CALENDAR_DATE >= PCS.PROCESS_MONTH_START)
AND (CLR.CALENDAR_DATE <= PCS.PROCESS_MONTH_END)) AS CNF
group by TABLE_NAME     ,PROCESS_NAME ;

/*-----------------------------------------------------------------------------------------
*--------------------------------TEMP_CNF_PROCESS_ADS_MNTH----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_SSPND_CHRN_MNTH;
CREATE TABLE ${DB_STAGE}.TEMP_ADS_SSPND_CHRN_MNTH as 
SELECT 
    CAST((TB_1.ROOT_SBSCRPN_ID) AS INTEGER)     AS ROOT_SBSCRPN_ID
    ,CAST((TB_1.CURR_SBSCRPN_ID) AS INTEGER)     AS CURR_SBSCRPN_ID
    ,CAST((TB_1.KEY_MNTH) AS INTEGER)             AS KEY_MNTH
    ,CAST((COALESCE(MAIN_1.SSPND_DEBT_2WAY_CNT, 0)) AS DECIMAL(18,0))     AS SP_DEBT2WCNT
    ,CAST((COALESCE(MAIN_1.SSPND_DEBT_1WAY_CNT, 0)) AS DECIMAL(18,0))     AS SP_DEBT1WCNT
    ,CAST((COALESCE(MAIN_1.SSPND_CUST_INIT_CNT, 0)) AS DECIMAL(18,0))     AS SP_CUSTCNT
    ,CAST((COALESCE(MAIN_1.SSPND_FRAUD_REL_CNT, 0)) AS DECIMAL(18,0))     AS SP_FRAUDCNT
    ,CAST((COALESCE(MAIN_1.SSPND_CR_REL_CNT, 0)) AS DECIMAL(18,0))        AS SP_CLCNT
    ,CAST(NULL AS VARCHAR(100))     AS INT_CHRNRSNLST
    ,CAST(0 AS DECIMAL(18,0))         AS INT_SWFCHRNCNTLST
    ,CAST(0 AS DECIMAL(18,0))         AS INT_MNPCHRNCNTLST
    ,CAST(0 AS DECIMAL(18,0))         AS INT_PO2PPCHRNCNTLST
    ,CAST(CASE WHEN MAIN_2.DEBT_COLLCTN_FLG = 1 THEN 'Y' ELSE 'N' END AS CHAR(1)) AS DE_COLTNFLG

FROM ${DB_AGG_MN}.V_CMN_PO_VLD_SUBR_MNTH AS TB_1

INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH_2 CNF
ON   TB_1.KEY_MNTH = CNF.KEY_MNTH

LEFT OUTER JOIN 
( 
    SELECT 
        TB_2.ROOT_SBSCRPN_ID             AS ROOT_SBSCRPN_ID
        ,SUM(TB_2.SSPND_DEBT_2WAY_CNT)     AS SSPND_DEBT_2WAY_CNT
        ,SUM(TB_2.SSPND_DEBT_1WAY_CNT)     AS SSPND_DEBT_1WAY_CNT
        ,SUM(TB_2.SSPND_CUST_INIT_CNT)     AS SSPND_CUST_INIT_CNT
        ,SUM(TB_2.SSPND_FRAUD_REL_CNT)     AS SSPND_FRAUD_REL_CNT
        ,SUM(TB_2.SSPND_CR_REL_CNT)     AS SSPND_CR_REL_CNT
    FROM ${DB_AGG_MN}.BS_SSPND_TXN_MNTH AS TB_2 
    LEFT JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH_2 AS CNF 
    ON 1 = 1 
    WHERE    TB_2.KEY_MNTH BETWEEN CNF.MIN_PROCESS_MNTH AND CNF.MAX_PROCESS_MNTH
    AND TB_2.FULL_MNTH_FLG = 1
    GROUP BY 1    
) AS MAIN_1
ON TB_1.ROOT_SBSCRPN_ID = MAIN_1.ROOT_SBSCRPN_ID

LEFT OUTER JOIN 
( 
    SELECT 
        TB_3.ROOT_SBSCRPN_ID             AS ROOT_SBSCRPN_ID
        ,MAX(CASE WHEN TB_3.DEBT_COLLCTN_FLG = 'Y' THEN 1 ELSE 0 END) AS DEBT_COLLCTN_FLG
    FROM ${DB_AGG_MN}.BS_COLLCTN_MNTH AS TB_3
    WHERE TB_3.FULL_MNTH_FLG = 1
    GROUP BY 1
) AS MAIN_2
ON TB_1.ROOT_SBSCRPN_ID = MAIN_2.ROOT_SBSCRPN_ID

WHERE TB_1.KEY_MNTH = CNF.KEY_MNTH
;

---SELECT COUNT(*) FROM  ${DB_STAGE}.TEMP_ADS_SSPND_CHRN_MNTH
-----6291714

/*------------------------------------------------------------------------------------------
*--------------------------------INSERT INTO STAGING TABLE----------------------------------
*-----------------------------------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}(
    ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,KEY_MNTH
    ,SP_DEBT2WCNT
    ,SP_DEBT1WCNT
    ,SP_CUSTCNT
    ,SP_FRAUDCNT
    ,SP_CLCNT
    ,INT_CHRNRSNLST
    ,INT_SWFCHRNCNTLST
    ,INT_MNPCHRNCNTLST
    ,INT_PO2PPCHRNCNTLST
    ,DE_COLTNFLG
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
    TEMP.ROOT_SBSCRPN_ID
    ,TEMP.CURR_SBSCRPN_ID
    ,TEMP.KEY_MNTH
    ,TEMP.SP_DEBT2WCNT
    ,TEMP.SP_DEBT1WCNT
    ,TEMP.SP_CUSTCNT
    ,TEMP.SP_FRAUDCNT
    ,TEMP.SP_CLCNT
    ,TEMP.INT_CHRNRSNLST
    ,TEMP.INT_SWFCHRNCNTLST
    ,TEMP.INT_MNPCHRNCNTLST
    ,TEMP.INT_PO2PPCHRNCNTLST
    ,TEMP.DE_COLTNFLG
        ,'${DATE_DATE}'::DATE START_DATE
        ,'9999-12-31'::DATE END_DATE
        ,'0'::INTEGER RECORD_DELETED_FLAG
        ,'0'::INTEGER CTL_ID
        ,NULL PROCESS_ID
        ,NULL UPDATE_PROCESS_NAME
        ,NULL UPDATE_PROCESS_ID
        ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS START_TS
        ,'9999-12-31 23:59:59'::TIMESTAMP AS END_TS
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_STAGE}.TEMP_ADS_SSPND_CHRN_MNTH TEMP;


-------------drop temp table 
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH_2;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_SSPND_CHRN_MNTH;
SELECT DROP_PARTITIONS('${DB_AGG_MN}.ADS_SSPND_CHRN_MNTH', left(cast(replace('${DATE_DATE}','-','') as char(8)), 6), left(cast(replace('${DATE_DATE}','-','') as char(8)), 6) ,'true');


