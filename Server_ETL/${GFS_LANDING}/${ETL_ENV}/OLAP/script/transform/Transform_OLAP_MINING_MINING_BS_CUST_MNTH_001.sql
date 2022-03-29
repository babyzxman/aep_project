/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_CUST_MNTH.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA_MN.BS_CUST_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Piyawan C.        2021-03-23       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH;
CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH AS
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

                JOIN (  SELECT 'BS_CUST_MNTH'::varchar(30)                              AS TABLE_NAME,
                                case when '${DATE_DATE}'::DATE < last_day(max(BSTM.START_DATE)+ interval '1 day') then '${DATE_DATE}'::DATE
                                else last_day(max(BSTM.START_DATE)+ interval '1 day') END       AS BUSINESS_DATE,
                                        --max(BS_CUST_MNTH.START_DATE)                          AS BUSINESS_DATE,
                                        BSTM.PROCESS_NAME
                                FROM   ${DB_AGG_MN}.BS_CUST_MNTH BSTM
                                GROUP BY 1,BSTM.PROCESS_NAME
                                )PID
                ON    CNF.TABLE_NAME = PID.TABLE_NAME
        WHERE CNF.TABLE_TYPE = 'BS'
       )PCS
 )TMP_CNF
 GROUP BY 1,2;

/*------------------------------------------------------------------------------------------
*----------------------------------TEMP_SNP_DAIL_SUBR_PROFL---------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_SNP_DAIL_SUBR_PROFL;
CREATE TABLE ${DB_STAGE}.TEMP_SNP_DAIL_SUBR_PROFL AS 
SELECT 	TB_1.*
		,CNF.PERIOD_END_DATE AS START_DATE
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL AS TB_1

INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH CNF
ON 1 = 1

WHERE 	((TB_1.DT = CNF.PERIOD_END_DATE)
        AND
		(((TB_1.ACCT_TYPE_CD = '0') AND TB_1.IN_STAT_CD IN ('2', '3', '4', '5', '6')) OR (TB_1.ACCT_TYPE_CD = '1'))) 
		AND TB_1.SBSCRPN_CLASS_CD NOT IN ('S', 'V');


/*------------------------------------------------------------------------------------------
*---------------------------------INSERT INTO STAGING TABLE---------------------------------
*-----------------------------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
        ROOT_SBSCRPN_ID,
        CURR_SBSCRPN_ID,
        KEY_MNTH,
        ACCT_TYPE_CD,
        ACCT_TYPE_NM,
        ACCT_ID,
        ACCT_CLASS_CD,
        SBSCRPN_CLASS_CD,
        GNDR,
        DOB,
        PARTY_ID,
        SWTCH_ON_AREA_ID,
        FIRST_SWTCH_ON_DT,
        SWTCH_ON_DT,
        SWTCH_OFF_DT,
        SWTCH_ON_RSN_CD,
        SWTCH_OFF_RSN,
        IN_STAT_CD,
        ACCS_METH_ID,
        MSISDN,
        SIM_SPCL_TYPE_CD,
        SPCL_SEG_ID,
        COMP_CD,
        FULL_MNTH_FLG,
        CURR_OFFER_ID,
        CURR_OFFER_START_DT,
        CURR_OFFER_END_DT,
        PREV_OFFER_ID,
        IMEI_RNG,
        CURR_DVC_START_DT,
        SCND_SIM_NUM,
        IN_CE_DTTM,
        CR_LMT_AMT,
        SSPND_RSN_CD,
        ARRRS_PLAN_CD,
        PERIOD_START_DATE,
        PERIOD_END_DATE,
        EDW_SWTCH_ON_AREA_ID,
        EDW_SWTCH_ON_RSN_CD,
        EDW_SSPND_RSN_CD,
        EDW_ACCS_METH_ID,
        START_DATE,
        END_DATE,
        RECORD_DELETED_FLAG
	,CTL_ID
        ,PROCESS_ID
        ,UPDATE_PROCESS_NAME
        ,UPDATE_PROCESS_ID
        ,START_TS
        ,END_TS
        ,BUSINESS_DATE

)
SELECT
         TB_1.SUBR_ID                                                                           AS ROOT_SBSCRPN_ID
        ,TB_1.CURR_SBSCRPN_ID                                                                   AS CURR_SBSCRPN_ID
        ,(EXTRACT(YEAR FROM TB_1.DT) * 100) + EXTRACT(MONTH FROM TB_1.DT)                       AS KEY_MNTH
        ,TB_1.ACCT_TYPE_CD                                                                      AS ACCT_TYPE_CD
        ,CASE WHEN TB_1.ACCT_TYPE_CD = '0' THEN CAST('Prepaid' AS VARCHAR(20)) WHEN TB_1.ACCT_TYPE_CD = '1' THEN CAST('Postpaid' AS VARCHAR(20)) END AS ACCT_TYPE_NM
        ,TB_1.ACCT_ID                                                                           AS ACCT_ID
        ,TB_1.ACCT_CLASS_CD                                                                     AS ACCT_CLASS_CD
        ,TB_1.SBSCRPN_CLASS_CD                                                                  AS SBSCRPN_CLASS_CD
        ,TB_2.GNDR                                                                              AS GNDR
        ,TB_2.DOB                                                                               AS DOB
        ,TB_1.PARTY_ID                                                                          AS PARTY_ID
        ,TB_2.SWTCH_ON_AREA_ID                                                                  AS SWTCH_ON_AREA_ID
        ,CAST(TB_2.FIRST_SWTCH_ON_DT AS DATE)                                                   AS FIRST_SWTCH_ON_DT
        ,CAST(TB_1.SWTCH_ON_DT AS DATE)                                                         AS SWTCH_ON_DT
        ,CAST(coalesce(TB_2.SWTCH_OFF_DT,'9999-12-31 23:59:59') AS DATE)                        AS SWTCH_OFF_DT
        ,TB_1.SWTCH_ON_RSN_CD                                                                   AS SWTCH_ON_RSN_CD
        ,coalesce(TB_3.SWTCH_OFF_RSN_DESC ,'N/A')                                               AS SWTCH_OFF_RSN
        ,CASE WHEN TB_1.ACCT_TYPE_CD = 0 THEN TB_1.IN_STAT_CD ELSE TB_1.CCB_STAT_CD END         AS IN_STAT_CD
        ,TB_1.MSISDN                                                                            AS ACCS_METH_ID
        ,TB_1.MSISDN                                                                            AS MSISDN
        ,TB_2.SIM_SPCL_TYPE_CD                                                                  AS SIM_SPCL_TYPE_CD
        ,TB_1.SPCL_SEG_ID                                                                       AS SPCL_SEG_ID
        ,TB_1.COMP_CD                                                                           AS COMP_CD
        ,CAST(CASE WHEN (CAST(TB_2.FIRST_SWTCH_ON_DT AS DATE) <= ADD_MONTHS(TB_1.DT + 1, -1))
                        AND (((TB_1.ACCT_TYPE_CD = '0')
                        AND (TB_1.IN_STAT_CD <> '6')) OR ((TB_1.ACCT_TYPE_CD = '1')
                        AND TB_1.CCB_STAT_CD IN ('A', 'S'))) THEN 1 ELSE 0 END AS INTEGER)      AS FULL_MNTH_FLG
        ,TB_1.CURR_OFFER_ID                                                                     AS CURR_OFFER_ID
        ,CAST(TB_1.CURR_OFFER_STRT_DTTM AS DATE)                                                AS CURR_OFFER_START_DT
        ,CAST(TB_1.CURR_OFFER_END_DTTM AS DATE)                                                 AS CURR_OFFER_END_DT
        ,TB_1.PREV_OFFER_ID                                                                     AS PREV_OFFER_ID
        ,TB_1.IMEI_RNG                                                                          AS IMEI_RNG
        ,CAST(TB_1.CURR_DVC_START_DT AS DATE)                                                   AS CURR_DVC_START_DT
        ,TB_1.SCND_SIM_NUM                                                                      AS SCND_SIM_NUM
        ,TB_1.IN_CE_DTTM                                                                        AS IN_CE_DTTM
        ,CAST((CASE WHEN TB_1.ACCT_TYPE_CD = 1 THEN TB_1.CR_LMT_AMT ELSE NULL END) AS DECIMAL(18,4))            AS CR_LMT_AMT
        ,CASE WHEN (TB_1.CCB_STAT_CD = 'S') AND (TB_1.ACCT_TYPE_CD = '1') THEN TB_1.LATEST_SSPND_RSN_CD ELSE NULL END AS SSPND_RSN_CD
        ,TB_4.DUNNING_GROUP_CODE                                                                AS ARRRS_PLAN_CD
        ,ADD_MONTHS(TB_1.DT + 1, -1)                                                            AS PERIOD_START_DATE
        ,TB_1.DT                                                                                AS PERIOD_END_DATE
        ,NULL AS EDW_SWTCH_ON_AREA_ID
        ,NULL AS EDW_SWTCH_ON_RSN_CD
        ,NULL AS EDW_SSPND_RSN_CD
        ,NULL AS EDW_ACCS_METH_ID
        ,CNF.PERIOD_END_DATE AS START_DATE
        ,'9999-12-31'::date AS END_DATE
        ,'0'::integer AS RECORD_DELETED_FLAG
	,'0'::integer AS CTL_ID
	,null as PROCESS_ID
	,null as UPDATE_PROCESS_NAME
	,null as UPDATE_PROCESs_id
	,cast('${DATE_DATE}'||' 00:00:00' as timestamp) START_TS
	,'9999-12-31 23:59:59'::timestamp as END_TS
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_STAGE}.TEMP_SNP_DAIL_SUBR_PROFL AS TB_1
INNER JOIN ${DB_AGG}.DIM_SUBR_PROFL AS TB_2
        ON TB_1.SUBR_ID = TB_2.SUBR_ID

LEFT OUTER JOIN ${DB_AGG}.DIM_SWTCH_OFF_RSN AS TB_3
        ON TB_2.SWTCH_OFF_RSN_CD = TB_3.SWTCH_OFF_RSN_CD

LEFT OUTER JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AS TB_4
        ON TB_1.ACCT_ID = TB_4.ACCT_ID
        AND ((CAST(TB_1.DT AS TIMESTAMP(6)) + INTERVAL '1' DAY) - INTERVAL '0.000001' SECOND BETWEEN TB_4.RCRD_STRT_DT AND TB_4.RCRD_END_DT)

LEFT OUTER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH AS CNF
ON 1 = 1

WHERE (COALESCE(TB_2.SWTCH_OFF_DT, DATE '9999-12-31')) >= ADD_MONTHS(TB_1.DT + 1, -1);


/*---------------------------------------------------------------------------------------------------------
------------------------------------drop partition : 12 months ago ----------------------------------------
---------------------------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_SNP_DAIL_SUBR_PROFL ;

--SELECT DROP_PARTITIONS('${DB_AGG_MN}.BS_CUST_MNTH', left(cast('${date_date}' as char(8)), 6), left(cast('${date_date}' as char(8)), 6) ,'true');
SELECT DROP_PARTITIONS('${DB_AGG_MN}.BS_CUST_MNTH', left(replace(cast('${DATE_DATE}' as char(8)),'-',''), 6), left(replace(cast('${DATE_DATE}' as char(8)),'-',''), 6) ,'true');



