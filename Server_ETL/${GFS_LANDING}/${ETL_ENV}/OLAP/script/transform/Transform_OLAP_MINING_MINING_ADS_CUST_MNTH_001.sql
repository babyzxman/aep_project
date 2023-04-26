/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_CUST_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MININTH_ADS_CUST_MNTH
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_MN.ADS_CUST_MNTH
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

/* -------------------------------------------------------------
 -- Check Validate
----------------------------------------------------------------*/
SELECT CASE WHEN NO_OF_DAY = 0 THEN THROW_ERROR('${DB_AGG}.ACCT_CLASS has no record') END
FROM
(
SELECT COUNT(*)  AS NO_OF_DAY
FROM ${DB_AGG}.ACCT_CLASS
) ACCT_CLASS ;

SELECT CASE WHEN NO_OF_DAY = 0 THEN THROW_ERROR('${DB_AGG_MN}.DIM_SUBR_IN_STAT has no record') END
FROM
(
SELECT COUNT(*)  AS NO_OF_DAY
FROM ${DB_AGG_MN}.DIM_SUBR_IN_STAT
) DIM_SUBR_IN_STAT;

SELECT CASE WHEN NO_OF_DAY = 0 THEN THROW_ERROR('${DB_AGG}.DIM_SPCL_SEG has no record') END
FROM
(
SELECT COUNT(*)  AS NO_OF_DAY
FROM ${DB_AGG}.DIM_SPCL_SEG
) DIM_SPCL_SEG;

SELECT CASE WHEN NO_OF_DAY = 0 THEN THROW_ERROR('${DB_AGG}.DIM_SSPND_RSN has no record') END
FROM
(
SELECT COUNT(*)  AS NO_OF_DAY
FROM ${DB_AGG}.DIM_SSPND_RSN
) DIM_SSPND_RSN;

SELECT CASE WHEN NO_OF_DAY = 0 THEN THROW_ERROR('${DB_AGG}.SBSCRPN_CLASS has no record') END
FROM
(
SELECT COUNT(*)  AS NO_OF_DAY
FROM ${DB_AGG}.SBSCRPN_CLASS
) SBSCRPN_CLASS;

SELECT CASE WHEN NO_OF_DAY = 0 THEN THROW_ERROR('${DB_AGG}.DIM_CHNL has no record') END
FROM
(
SELECT COUNT(*)  AS NO_OF_DAY
FROM ${DB_AGG}.DIM_CHNL
) DIM_CHNL;

SELECT CASE WHEN NO_OF_DAY = 0 THEN THROW_ERROR('${DB_AGG}.DIM_SWTCH_ON_RSN has no record') END
FROM
(
SELECT COUNT(*)  AS NO_OF_DAY
FROM ${DB_AGG}.DIM_SWTCH_ON_RSN
) DIM_SWTCH_ON_RSN;



/*------------------------------------------------------------------------------------------
--------------------------------TEMP_CNF_PROCESS_ADS_MNTH----------------------------------
-----------------------------------------------------------------------------------------*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH;
CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH as 
--CREATE LOCAL TEMPORARY TABLE TEMP_CNF_PROCESS_ADS_MNTH  ON COMMIT PRESERVE ROWS AS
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
    
    JOIN (     SELECT    'ADS_CUST_MNTH' AS TABLE_NAME,
                    ADS_CUST_MNTH.PROCESS_NAME,
                    CASE WHEN '${DATE_DATE}'::DATE < last_day(max(ADS_CUST_MNTH.START_DATE) + interval '1 day') THEN '${DATE_DATE}'::DATE 
                    ELSE last_day(max(ADS_CUST_MNTH.START_DATE) + interval '1 day') END AS BUSINESS_DATE
                    --last_day(max(ADS_CUST_MNTH.START_DATE)) AS BUSINESS_DATE 
            FROM    ${DB_AGG_MN}.ADS_CUST_MNTH
            --WHERE KEY_MNTH = '202012'
            GROUP BY 'ADS_CUST_MNTH',ADS_CUST_MNTH.PROCESS_NAME
    )PID
    ON CNF.TABLE_NAME = PID.TABLE_NAME
    
) PCS

JOIN (
    SELECT 
        DISTINCT last_day((slice_time)::date) AS CALENDAR_DATE
        FROM (     SELECT '${DATE_DATE}'::DATE AS SAMPLE_DATE
            FROM v_catalog.dual
                    UNION                
            SELECT (add_months(to_date(((date_part('year'::varchar(4), (('${DATE_DATE}')::date)::timestamp))::int)::varchar, 'YYYYMMDD'::varchar(8)), -12) -0) AS SAMPLE_DATE
            FROM v_catalog.dual
        ) a
--      TIMESERIES slice_time AS '2592000000000 microseconds' OVER (ORDER BY ((a.SAMPLE_DATE)::varchar)::timestamp)
        TIMESERIES slice_time AS '1 day' OVER (ORDER BY ((a.SAMPLE_DATE)::varchar)::timestamp)
) CLR
ON  (CLR.CALENDAR_DATE >= PCS.PROCESS_MONTH_START)
AND (CLR.CALENDAR_DATE <= PCS.PROCESS_MONTH_END)) AS CNF
group by TABLE_NAME    ,PROCESS_NAME ;

/*------------------------------------------------------------------------------------------
*-------------------------------------TEMP_ADS_CUST_MNTH_0----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_0 ;
CREATE TABLE ${DB_STAGE}.TEMP_ADS_CUST_MNTH_0 AS
SELECT * 
FROM (
    SELECT 
        TB_1.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
        ,TB_1.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
        ,TB_1.KEY_MNTH AS KEY_MNTH
        ,TB_1.ACCT_ID AS ACCT_ID
        ,TB_1.ACCT_CLASS_CD AS ACCT_CLASS_CD
        ,TB_1.SBSCRPN_CLASS_CD AS SBSCRPN_CLASS_CD
        ,TB_1.PARTY_ID AS PARTY_ID
        ,TB_1.GNDR AS GNDR
        ,TB_1.DOB AS DOB
        ,TB_1.MSISDN AS MSISDN
        ,TB_2.SUBR_TYPE_NM AS SUBR_TYPE_NM
        ,TB_2.SWON_RSN AS SWON_RSN
        ,TB_1.PERIOD_START_DATE AS PERIOD_START_DATE
        ,TB_1.PERIOD_END_DATE AS PERIOD_END_DATE
        ,TB_1.SWTCH_ON_RSN_CD AS SWTCH_ON_RSN_CD
        ,TB_1.SWTCH_ON_AREA_ID AS SWTCH_ON_AREA_ID
        ,TB_1.IN_STAT_CD AS IN_STAT_CD
        ,TB_1.ACCS_METH_ID AS ACCS_METH_ID
        ,TB_1.ACCT_TYPE_NM AS ACCT_TYPE_NM
        ,TB_1.COMP_CD AS COMP_CD
        ,TB_1.FIRST_SWTCH_ON_DT AS FIRST_SWTCH_ON_DT
        ,TB_1.SWTCH_OFF_DT AS SWTCH_OFF_DT
        ,TB_1.SWTCH_ON_DT AS SWTCH_ON_DT
        ,TB_1.SPCL_SEG_ID AS SPCL_SEG_ID
        ,TB_1.SIM_SPCL_TYPE_CD AS SIM_SPCL_TYPE_CD
        ,TB_1.CR_LMT_AMT AS CR_LMT_AMT
        ,TB_1.SSPND_RSN_CD AS SSPND_RSN_CD
        ,TB_1.ARRRS_PLAN_CD AS ARRRS_PLAN_CD
        ,(CAST(TB_1.PERIOD_END_DATE AS TIMESTAMP(6)) + INTERVAL '1' DAY) - INTERVAL '0.000001' SECOND AS ForJoin_PERIOD_END_DATE
        ,ROW_NUMBER() OVER (PARTITION BY TB_1.ROOT_SBSCRPN_ID ORDER BY TB_2.SBSCRPN_START_DT DESC ) AS ROW_N 
    FROM ${DB_AGG_MN}.BS_CUST_MNTH AS TB_1

    LEFT JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH AS CNF 
    ON 1 = 1 

    LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS TB_2
    ON TB_1.ROOT_SBSCRPN_ID = TB_2.SUBR_ID
    AND TB_1.ACCT_TYPE_NM = TB_2.SUBR_TYPE_NM
    AND (TB_2.SWON_RSN     IN ('เปิดจาก Postpaid to Prepaid', 'เปิดจาก Prepaid to Postpaid') 
        AND (TB_2.SBSCRPN_START_DT <= CNF.PERIOD_END_DTTM
            AND 
            TB_2.SBSCRPN_END_DT >= CNF.PERIOD_START_DTTM    
            )
        )
    WHERE     (TB_1.KEY_MNTH = CNF.KEY_MNTH
            ) 
    AND (TB_1.FULL_MNTH_FLG = 1)
) MAIN
WHERE ROW_N = 1;


/*------------------------------------------------------------------------------------------
*-------------------------------------TEMP_ADS_CUST_MNTH_1----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_1;
CREATE TABLE ${DB_STAGE}.TEMP_ADS_CUST_MNTH_1 AS
SELECT 
    MAIN_2.SUBR_ID AS SUBR_ID
    ,MAIN_3.PRTNR_ID AS PRTNR_ID
    ,TB_5.PRTNR_CD AS PRTNR_CD
    ,MAIN_3.ADDR_TYPE AS ADDR_TYPE
    ,MAIN_3.TAMBON_NM AS TAMBON_NM
    ,MAIN_3.AMPHUR_NM AS AMPHUR_NM
    ,MAIN_3.PROVINCE_NM AS PROVINCE_NM
    ,TB_5.PRTNR_TYPE AS PRTNR_TYPE
    ,TB_5.PRTNR_NM AS PRTNR_NM
    ,TB_5.PRTNR_CHNL_TYPE AS PRTNR_CHNL_TYPE
FROM     (     SELECT DISTINCT 
                TB_1.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
                ,TB_4.SUBR_ID AS SUBR_ID
                ,TB_4.PRTNR_ID AS PRTNR_ID
                ,MAX(TB_4.PRTNR_ID) OVER (PARTITION BY TB_1.ROOT_SBSCRPN_ID order by TB_4.PRTNR_ID desc) as COL_1
                ,MIN(TB_4.PRTNR_ID) OVER (PARTITION BY TB_1.ROOT_SBSCRPN_ID order by TB_4.PRTNR_ID desc) AS COL_2
            FROM ${DB_AGG}.DAIL_SIM_SELL_OUT_SUBR AS TB_4

            INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH AS CNF 
            ON 1 = 1 

            INNER JOIN ${DB_AGG_MN}.BS_CUST_MNTH AS TB_1
            ON TB_4.SUBR_ID = TB_1.ROOT_SBSCRPN_ID
            AND TB_4.SELL_OUT_DT = TB_1.FIRST_SWTCH_ON_DT
            AND (TB_1.KEY_MNTH = CNF.KEY_MNTH
        )
            WHERE TB_4.SELL_OUT_DT BETWEEN CNF.PERIOD_START_DATE AND CNF.PERIOD_END_DATE) 
AS MAIN_2
LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS TB_5
ON MAIN_2.PRTNR_ID = TB_5.PRTNR_ID

LEFT JOIN 
(     SELECT 
        TB_6.PRTNR_ID AS PRTNR_ID
        ,TB_6.ADDR_TYPE AS ADDR_TYPE
        ,TB_6.TAMBON_NM AS TAMBON_NM
        ,TB_6.AMPHUR_NM AS AMPHUR_NM
        ,TB_6.PROVINCE_NM AS PROVINCE_NM
        ,ROW_NUMBER() OVER (PARTITION BY TB_6.PRTNR_ID ORDER BY CASE WHEN TB_6.ADDR_TYPE = 'Shop Address' THEN 1 WHEN TB_6.ADDR_TYPE = 'Ship Address' THEN 2 WHEN TB_6.ADDR_TYPE = 'Invoice Address' THEN 3 WHEN TB_6.ADDR_TYPE = 'Mail Address' THEN 4 END ASC ) AS ROW_N
    FROM ${DB_AGG}.MAST_DMS_PRTNR_ADDR AS TB_6 
    WHERE TB_6.ADDR_TYPE IN ('Shop Address', 'Ship Address', 'Invoice Address', 'Mail Address')
) AS MAIN_3
ON MAIN_2.PRTNR_ID = MAIN_3.PRTNR_ID
AND MAIN_3.ROW_N = 1

WHERE MAIN_2.COL_1 = MAIN_2.COL_2
;

/*------------------------------------------------------------------------------------------
*-------------------------------------TEMP_ADS_CUST_MNTH_2----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_2;
CREATE TABLE ${DB_STAGE}.TEMP_ADS_CUST_MNTH_2 as
SELECT 
    MAIN_0.ROOT_SBSCRPN_ID                     AS ROOT_SBSCRPN_ID
    ,MAIN_0.CURR_SBSCRPN_ID                 AS CURR_SBSCRPN_ID
    ,MAIN_0.KEY_MNTH                         AS KEY_MNTH
    ,MAIN_0.ACCT_TYPE_NM                     AS ACCT_TYPE_NM
    ,MAIN_0.ACCT_ID                         AS CI_CUSTNUM
    ,TB_7.ACCT_CLASS_NM                        AS CI_CUSTTYPE
    ,TB_8.SBSCRPN_CLASS_NM                     AS CI_CUSTSUBTYPE
    ,MAIN_0.GNDR                             AS CI_GENDER
    ,round(CASE WHEN MAIN_0.DOB = DATE '1799-01-01' THEN NULL ELSE ( CNF.CAR_PREPARE_DATE - MAIN_0.DOB) / 365.25 END) AS CI_AGE     
    ,TB_9.id_numb                             AS CI_ID
    ,cast(((    (CASE WHEN MAIN_0.SWTCH_OFF_DT =  '9999-12-31' THEN MAIN_0.PERIOD_END_DATE 
                                    ELSE     (CASE WHEN MAIN_0.SWTCH_OFF_DT > MAIN_0.PERIOD_END_DATE THEN MAIN_0.PERIOD_END_DATE 
                                            ELSE MAIN_0.SWTCH_OFF_DT 
                                            END) 
                                    END) - MAIN_0.FIRST_SWTCH_ON_DT  + 1) / 30) AS DECIMAL(16,2))  AS CI_TENURE
    ,CAST((((CAST((CASE WHEN MAIN_0.SWTCH_OFF_DT = '9999-12-31' THEN MAIN_0.PERIOD_END_DATE ELSE (CASE WHEN MAIN_0.SWTCH_OFF_DT > MAIN_0.PERIOD_END_DATE 
        THEN MAIN_0.PERIOD_END_DATE ELSE MAIN_0.SWTCH_OFF_DT END) END) - MAIN_0.SWTCH_ON_DT AS DECIMAL(16,4)) + 1) / 30)) AS DECIMAL(16,2))        AS CI_TENURENEW
    ,MAIN_1.PRTNR_ID
    ,MAIN_1.PRTNR_NM
    ,MAIN_1.PRTNR_TYPE
    ,MAIN_1.PRTNR_CHNL_TYPE
    ,MAIN_1.TAMBON_NM
    ,MAIN_1.AMPHUR_NM
    ,MAIN_1.PROVINCE_NM
    ,MAIN_0.SWON_RSN
    ,MAIN_0.MSISDN
    ,MAIN_0.SWTCH_ON_AREA_ID
    ,MAIN_0.SWTCH_ON_RSN_CD
    ,MAIN_0.IN_STAT_CD
    ,MAIN_0.SPCL_SEG_ID
    ,MAIN_0.SSPND_RSN_CD
    ,MAIN_0.ACCT_ID
    ,MAIN_0.PERIOD_END_DATE
    ,MAIN_0.SIM_SPCL_TYPE_CD
    ,MAIN_0.COMP_CD
    ,MAIN_0.CR_LMT_AMT
    ,MAIN_0.ARRRS_PLAN_CD
    ,MAIN_1.PRTNR_CD
FROM ${DB_STAGE}.TEMP_ADS_CUST_MNTH_0 AS MAIN_0

LEFT JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH AS CNF
ON 1 = 1

LEFT JOIN ${DB_STAGE}.TEMP_ADS_CUST_MNTH_1 MAIN_1
ON MAIN_0.ROOT_SBSCRPN_ID = MAIN_1.SUBR_ID

LEFT JOIN ${DB_AGG}.ACCT_CLASS AS TB_7
ON MAIN_0.ACCT_CLASS_CD = TB_7.ACCT_CLASS_CD

LEFT JOIN ${DB_AGG}.SBSCRPN_CLASS AS TB_8
ON MAIN_0.SBSCRPN_CLASS_CD = TB_8.SBSCRPN_CLASS_CD

LEFT JOIN ${DB_BASE}.DWR_ACCT_IDFCN_HIST AS TB_9
ON MAIN_0.ACCT_ID = TB_9.ACCT_ID
AND ForJoin_PERIOD_END_DATE BETWEEN TB_9.RCRD_STRT_DT AND TB_9.RCRD_END_DT ;



/*------------------------------------------------------------------------------------------
*-------------------------------------TEMP_ADS_CUST_MNTH_3----------------------------------
*-----------------------------------------------------------------------------------------*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_3;
create table ${DB_STAGE}.TEMP_ADS_CUST_MNTH_3 as 
SELECT 
    MAIN_2.ROOT_SBSCRPN_ID
    ,MAIN_2.CURR_SBSCRPN_ID
    ,MAIN_2.KEY_MNTH
    ,MAIN_2.ACCT_TYPE_NM
    ,MAIN_2.CI_CUSTNUM
    ,MAIN_2.CI_CUSTTYPE
    ,MAIN_2.CI_CUSTSUBTYPE
    ,MAIN_2.CI_GENDER
    ,MAIN_2.CI_AGE
    ,MAIN_2.CI_ID
    ,TB_10.CHNL_NM                     AS CI_SWONREGION
    ,MAIN_2.CI_TENURE
    ,MAIN_2.CI_TENURENEW
    ,TB_11.SWTCH_ON_RSN_DESC         AS CI_SWONRSN
    ,TB_12.SUBR_STAT_NM              AS CI_SUBSTATUS
    ,MAIN_2.MSISDN                     AS CI_SUBNUM
    ,CASE WHEN MAIN_2.SWON_RSN IS NOT NULL THEN 1 ELSE 0 END     AS CI_CONVFLG    
    ,(((COALESCE(TRIM( cast(MAIN_2.SIM_SPCL_TYPE_CD as varchar )), 'N/A')) || '{}') || (COALESCE(cast(TB_13.SPCL_SEG_CD as varchar), 'N/A')))         AS CI_MIGRANT
    ,(CASE WHEN MAIN_2.COMP_CD = 10 THEN 'DTAC' WHEN MAIN_2.COMP_CD = 20 THEN 'DTN' END)                        AS CI_COMCODE
    ,MAIN_2.CR_LMT_AMT                                AS CI_CL
    ,TB_15.BILL_CYC                                    AS CI_BILLCYCLE
    ,((TRIM( TB_14.SSPND_RSN_CD) || '{}') || TRIM( TB_14.SSPND_RSN_DESC))                                          AS CI_SPDRSN
    ,(TRIM( MAIN_2.ARRRS_PLAN_CD))                     AS CI_DUNNING
    ,MAIN_2.PRTNR_ID
    ,MAIN_2.PRTNR_CD
    ,MAIN_2.PRTNR_NM
    ,MAIN_2.PRTNR_TYPE
    ,MAIN_2.PRTNR_CHNL_TYPE
    ,MAIN_2.TAMBON_NM
    ,MAIN_2.AMPHUR_NM
    ,MAIN_2.PROVINCE_NM
FROM ${DB_STAGE}.TEMP_ADS_CUST_MNTH_2 MAIN_2

LEFT JOIN ${DB_AGG}.SNP_ACCOUNT_POP AS TB_15
ON MAIN_2.ACCT_ID = TB_15.ACCT_ID
AND TB_15.DAY_ID   = MAIN_2.PERIOD_END_DATE

LEFT JOIN ${DB_AGG}.DIM_CHNL AS TB_10
ON MAIN_2.SWTCH_ON_AREA_ID = TB_10.CHNL_ID

LEFT JOIN ${DB_AGG}.DIM_SWTCH_ON_RSN AS TB_11
ON MAIN_2.SWTCH_ON_RSN_CD = TB_11.SWTCH_ON_RSN_CD

LEFT JOIN ${DB_AGG_MN}.DIM_SUBR_IN_STAT AS TB_12
ON MAIN_2.IN_STAT_CD = TB_12.SUBR_STAT_CD

LEFT JOIN ${DB_AGG}.DIM_SPCL_SEG AS TB_13
ON MAIN_2.SPCL_SEG_ID::varchar = TB_13.SPCL_SEG_ID::varchar

LEFT JOIN ${DB_AGG}.DIM_SSPND_RSN AS TB_14
ON MAIN_2.SSPND_RSN_CD = TB_14.SSPND_RSN_CD
AND MAIN_2.PERIOD_END_DATE = TB_15.DAY_ID;


/*------------------------------------------------------------------------------------------
*---------------------------------INSERT INTO STAGING TABLE---------------------------------
*-----------------------------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} ( 
    ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,KEY_MNTH
    ,ACCT_TYPE_NM
    ,CI_CUSTNUM
    ,CI_CUSTTYPE
    ,CI_CUSTSUBTYPE
    ,CI_GENDER
    ,CI_AGE
    ,CI_ID
    ,CI_SWONREGION
    ,CI_TENURE
    ,CI_TENURENEW
    ,CI_SWONRSN
    ,CI_SUBSTATUS
    ,CI_SUBNUM
    ,CI_CONVFLG
    ,CI_MIGRANT
    ,CI_COMCODE
    ,CI_CL
    ,CI_BILLCYCLE
    ,CI_SPDRSN
    ,CI_DUNNING
    ,CI_AQCHNL_CD
    ,CI_AQCHNL_NM
    ,CI_PRTNR_TYPE
    ,CI_AQCHNL_TYPE
    ,CI_AQCHNL_ADDR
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
SELECT distinct
    MAIN_3.ROOT_SBSCRPN_ID
    ,MAIN_3.CURR_SBSCRPN_ID
    ,MAIN_3.KEY_MNTH
    ,MAIN_3.ACCT_TYPE_NM
    ,MAIN_3.CI_CUSTNUM
    ,MAIN_3.CI_CUSTTYPE
    ,MAIN_3.CI_CUSTSUBTYPE
    ,MAIN_3.CI_GENDER
    ,MAIN_3.CI_AGE
    ,MAIN_3.CI_ID
    ,MAIN_3.CI_SWONREGION
    ,MAIN_3.CI_TENURE
    ,MAIN_3.CI_TENURENEW
    ,MAIN_3.CI_SWONRSN
    ,MAIN_3.CI_SUBSTATUS
    ,MAIN_3.CI_SUBNUM
    ,MAIN_3.CI_CONVFLG
    ,MAIN_3.CI_MIGRANT
    ,MAIN_3.CI_COMCODE
    ,MAIN_3.CI_CL
    ,MAIN_3.CI_BILLCYCLE
    ,MAIN_3.CI_SPDRSN
    ,MAIN_3.CI_DUNNING
    ,(COALESCE((TRIM( MAIN_3.PRTNR_ID) || '{}') || TRIM( MAIN_3.PRTNR_CD), TRIM( TB_1.CI_AQCHNL_CD)))             AS CI_AQCHNL_CD
    ,(COALESCE(TRIM( MAIN_3.PRTNR_NM), TB_1.CI_AQCHNL_NM))      AS CI_AQCHNL_NM
    ,(COALESCE(TRIM( MAIN_3.PRTNR_TYPE), TB_1.CI_PRTNR_TYPE))     AS CI_PRTNR_TYPE
    ,(COALESCE(TRIM( MAIN_3.PRTNR_CHNL_TYPE), TB_1.CI_AQCHNL_TYPE))                                             AS CI_AQCHNL_TYPE
    ,(COALESCE(((TRIM( MAIN_3.TAMBON_NM) || '{}') || (TRIM( MAIN_3.AMPHUR_NM) || '{}')) || TRIM( MAIN_3.PROVINCE_NM), TRIM( TB_1.CI_AQCHNL_ADDR))) 
                                                                                    AS CI_AQCHNL_ADDR
    ,'${DATE_DATE}'::DATE  as START_DATE
    ,'9999-12-31'::date    as END_DATE
        ,'0'::integer         as RECORD_DELETED_FLAG
        ,'0'::integer  as CTL_ID
        ,null as PROCESS_ID
        ,null as UPDATE_PROCESS_NAME
        ,null as UPDATE_PROCESS_ID
        ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS START_TS
        ,'9999-12-31 23:59:59'::TIMESTAMP END_TS
        ,'${DATE_DATE}'::DATE  AS BUSINESS_DATE
FROM ${DB_STAGE}.TEMP_ADS_CUST_MNTH_3 MAIN_3
LEFT JOIN ( SELECT * FROM ${DB_AGG_MN}.ADS_CUST_MNTH AS TB_1
            LEFT JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH AS CNF
            ON 1 = 1
            where TB_1.KEY_MNTH = CNF.PREVIOUS_MNTH ) as TB_1 
ON MAIN_3.ROOT_SBSCRPN_ID = TB_1.ROOT_SBSCRPN_ID;


----------------drop temp table 
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_ADS_MNTH;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_0 ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_1 ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_2 ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_ADS_CUST_MNTH_3 ;

/*---------------------------------------------------------------------------------------------------------
-----------------------------------------------clear temp table -------------------------------------------
---------------------------------------------------------------------------------------------------------*/

SELECT DROP_PARTITIONS('${DB_AGG_MN}.ADS_CUST_MNTH', left(replace(cast('${DATE_DATE}' as char(8)),'-',''), 6), left(replace(cast('${DATE_DATE}' as char(8)),'-',''), 6) ,'true');


