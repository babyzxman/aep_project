/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_FCT_USG_DAIL_005.sql
#  Project              :  DTAC - AEP
#  Process name         :  FCT_USG_DAIL
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_FCT_USG_DAIL
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.FCT_USG_DAIL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Thanyalak S..            2020-10-20         Initial Version
#  2.0     Wasin P.                 2021-12-07         Add Columns USG_REV_MAIN_AMT, USG_REV_LOAN_AMT, USG_REV_DEBT_AMT, USG_REV_OTH_AMT,USG_REV_BONUS_HAPPY_NETCALL_AMT, USG_REV_BONUS_HAPPY_ONETCALL_AMT, USG_REV_BONUS_OTH_AMT
#  ---------------------------------------------------------------------
########################################################################*/
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_PROFILE_COMPANY;

CREATE TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_PROFILE_COMPANY
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(SELECT CAST(CO.CO_TYPE_CD AS INT) AS CO_PARTY_ID,
CO.CO_TYPE_SRC_CD AS COMP_CD,
CO.CO_TYPE_SHRT_NM AS COMP_SHRT_NM
from DTPHTA.DIM_CO_TYPE AS CO);

/* Interconnect */
-- VOL_NTWK_INTC_DTAC
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(SELECT N.NTWK_CD
FROM DTPHTA.NTWK AS N
WHERE N.NTWK_NM IN ('DTAC','DTN(Domestic)','DTNFIXED','DTN-FIXED' ));

-- ${STGDB}.VOL_FCT_USG_INTC_${BUS_YYYYMMDD}
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T02;

CREATE TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T02
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(SELECT NTWK_ACTY_START_DTTM
    ,COALESCE(CDR.AIRTM_TYPE_CD,-1) AS AIRTM_TYPE_CD
    ,COALESCE(CDR.SBSCRPN_ID,-1) AS SBSCRPN_ID
    ,PEAK_OFF_PEAK_PERIOD
    ,COALESCE(ORIGNG_NTWK_CD,'-1') AS OPR_ID
    ,CO.COMP_CD
    ,CO.COMP_SHRT_NM
    --,COUNT(*) AS NO_EVENT
	,SUM(NO_OF_EVENTS) AS NO_EVENT
    ,0 AS CHRG_DUR
    ,SUM(CAST(COALESCE(CDR.NET_ACTY_DUR_TM,0) / 60 AS DECIMAL(18, 4))) AS ACTL_DUR
    ,SUM(CAST(CASE WHEN COALESCE(CDR.NET_ACTY_DUR_TM,0) % 60  = 0
              THEN (COALESCE(CDR.NET_ACTY_DUR_TM,0)/60)
              ELSE 
                   CASE WHEN COALESCE(CDR.NET_ACTY_DUR_TM,0) >= 0 THEN TRUNC((COALESCE(CDR.NET_ACTY_DUR_TM,0)/60)) + 1
                        ELSE (TRUNC(ABS(COALESCE(CDR.NET_ACTY_DUR_TM,0))/60) + 1)*-1
                   END
              END 
              AS INT)
         ) AS MOU
    ,0 AS CHRG_VOL
    ,SUM(CASE WHEN CDR.AIRTM_TYPE_CD = 9500
        THEN COALESCE(CDR.NTWK_ACTY_RAW_QTY,0)
        ELSE 0 END) AS ACTL_VOL
    ,0 AS USG_REV
    ,CAST(0 AS INT) AS adjustment_flag 
	,0 AS USG_REV_MAIN_AMT
	,0 AS USG_REV_LOAN_AMT
	,0 AS USG_REV_DEBT_AMT
	,0 AS USG_REV_OTH_AMT
	,0 AS USG_REV_BONUS_HAPPY_NETCALL_AMT
	,0 AS USG_REV_BONUS_HAPPY_ONETCALL_AMT
	,0 AS USG_REV_BONUS_OTH_AMT
FROM DTPHTC.IC_USAGE_DAILY AS CDR
LEFT OUTER JOIN ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_PROFILE_COMPANY CO
ON CO.CO_PARTY_ID = CDR.CO_PARTY_ID
WHERE  CDR.NTWK_ACTY_DIRCTN_CD            = 1 --incoming only
AND    CAST(CDR.ORIGNG_NTWK_CD AS VARCHAR) NOT IN (SELECT NTWK_CD FROM ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T01)
AND    CDR.DATA_DATE               = '${DATE_DATE}'
GROUP BY 1,2,3,4,5,6,7);

-- VOL_SBSCRPN 130
/*DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T03;

CREATE TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T03
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(SELECT SBSCRPN_ID
      ,NTWK_ACTY_START_DTTM
FROM ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T02
GROUP BY SBSCRPN_ID,NTWK_ACTY_START_DTTM);
*/

-- VOL_SBSCRPN_INFO 147
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T04;

CREATE TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T04
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
SELECT V.*
FROM
(
SELECT 
	 STG.*
    ,COALESCE(SL.SUBR_ID,STG.SBSCRPN_ID)  AS SUBR_ID
    ,CASE WHEN SL.SUBR_TYPE_NM = 'PREPAID'     THEN 'Prepaid'
          WHEN SL.SUBR_TYPE_NM = 'POSTPAID'     THEN 'Postpaid'
          ELSE 'Postpaid'
       END  AS SUBR_TYPE
	,CASE WHEN OFFER.PACK_CODE IS NOT NULL THEN concat('02',OFFER.PACK_CODE)
	      ELSE 'N/A' END AS OFFER_ID
    ,ROW_NUMBER()over(PARTITION BY STG.SBSCRPN_ID, STG.NTWK_ACTY_START_DTTM ORDER BY OFFER.PACK_STRT_DTTM DESC ) row_id
FROM ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T02 AS STG
LEFT JOIN DTPHTC.SBSCRPN_LOGIC      AS SL
	ON SL.CURR_SBSCRPN_ID = STG.SBSCRPN_ID
LEFT JOIN DTPHTB.DWR_CCB_CS_SPKD_PCN OFFER   
    ON STG.SBSCRPN_ID = OFFER.SBSCRPN_ID
	AND STG.NTWK_ACTY_START_DTTM >= OFFER.PACK_STRT_DTTM
    AND STG.NTWK_ACTY_START_DTTM <= COALESCE(OFFER.PACK_END_DTTM,'9999-12-31 23:59:59')
	AND OFFER.PACK_TYPE = '10'
) V
WHERE V.row_id=1
);

-- VOL_FCT_USG_DAIL
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T05;

CREATE TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T05
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(SELECT SUBSTR(CAST(INTC.NTWK_ACTY_START_DTTM AS STRING),1,10)  AS DT
    ,INTC.AIRTM_TYPE_CD
    ,INTC.SUBR_ID
    ,INTC.SUBR_TYPE
    ,CASE WHEN INTC.OPR_ID in ('ICOP1193','ICOP27') THEN 'Onnet' ELSE 'Offnet' END AS ONNET_OFFNET_IND
    ,'Incoming'                               AS INCMNG_OUTGNG_IND
    ,'N/A'                                    AS CPA_FLG
    ,'Primary'                                AS IMSI_CLASSF
    ,INTC.PEAK_OFF_PEAK_PERIOD                AS PEAK_OFF_PEAK_PERIOD
    ,'N'                                      AS CHRG_FLG
    ,INTC.OFFER_ID
    ,-1                                       AS PROD_ID
    ,'N/A'                                    AS IMEI_RNG
    ,-1                                       AS VAS_APPL_CD
    ,INTC.OPR_ID
    ,'N'                                      AS DROP_CALL_IND
    ,'N/A'                                   AS APN_NM
    ,'N/A'                                   AS USG_TYPE
    ,INTC.COMP_CD
    ,INTC.COMP_SHRT_NM
    ,adjustment_flag 
    ,SUM(CAST(NO_EVENT AS INTEGER))           AS NO_OF_EVENTS
    ,SUM(CAST(CHRG_DUR AS DECIMAL(18,4)))     AS SUM_OF_CHRG_DUR
    ,SUM(CAST(ACTL_DUR AS DECIMAL(18,4)))     AS SUM_OF_ACTL_DUR
    ,SUM(CAST(MOU AS INTEGER))                AS SUM_OF_MOU
    ,SUM(CAST(CHRG_VOL AS BIGINT))            AS SUM_OF_CHRG_VOL
    ,SUM(CAST(ACTL_VOL AS BIGINT))            AS SUM_OF_ACTL_VOL
    ,SUM(CAST(USG_REV AS DECIMAL(18,4)))      AS USG_REV
	,SUM(CAST(INTC.USG_REV_MAIN_AMT AS DECIMAL(18,4))) AS USG_REV_MAIN_AMT
	,SUM(CAST(INTC.USG_REV_LOAN_AMT AS DECIMAL(18,4))) AS USG_REV_LOAN_AMT
	,SUM(CAST(INTC.USG_REV_DEBT_AMT AS DECIMAL(18,4))) AS USG_REV_DEBT_AMT
	,SUM(CAST(INTC.USG_REV_OTH_AMT AS DECIMAL(18,4))) AS USG_REV_OTH_AMT
	,SUM(CAST(INTC.USG_REV_BONUS_HAPPY_NETCALL_AMT AS DECIMAL(18,4))) AS USG_REV_BONUS_HAPPY_NETCALL_AMT
	,SUM(CAST(INTC.USG_REV_BONUS_HAPPY_ONETCALL_AMT AS DECIMAL(18,4))) AS USG_REV_BONUS_HAPPY_ONETCALL_AMT
	,SUM(CAST(INTC.USG_REV_BONUS_OTH_AMT AS DECIMAL(18,4))) AS USG_REV_BONUS_OTH_AMT
FROM ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T04 AS INTC
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21);

/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    dt,
    airtm_type_cd,
    subr_id,
    subr_type,
    onnet_offnet_ind,
    incmng_outgng_ind,
    cpa_flg,
    imsi_classf,
    peak_off_peak_period,
    chrg_flg,
    no_of_events,
    sum_of_chrg_dur,
    sum_of_actl_dur,
    sum_of_mou,
    sum_of_chrg_vol,
    sum_of_actl_vol,
    usg_rev,
    offer_id,
    prod_id,
    imei_rng,
    contnt_item_prod_id,
    apn_id_val,
    usg_srvc_prod_id,
    opr_id,
    drop_call_ind,
    usg_type,
    src,
    contnt_app_cd,
    comp_cd,
    comp_shrt_nm,
    adjustment_flag ,
	USG_REV_MAIN_AMT,
	USG_REV_LOAN_AMT,
	USG_REV_DEBT_AMT,
	USG_REV_OTH_AMT,
	USG_REV_BONUS_HAPPY_NETCALL_AMT,
	USG_REV_BONUS_HAPPY_ONETCALL_AMT,
	USG_REV_BONUS_OTH_AMT,
    rec_start_dt,
    rec_end_dt,
    rec_deleted_flag,
    ctl_id,
    ins_proc_name,
    ins_txf_batchid,
    upd_proc_name,
    upd_txf_batchid,
    PROCESS_NAME,
    business_date
)SELECT
     CAST(DT as VARCHAR(10)) as DT
    ,CAST(airtm_type_cd AS VARCHAR(255)) AS airtm_type_cd
    ,CAST(subr_id AS DECIMAL(38,4))
    ,CAST(subr_type AS VARCHAR(8)) AS subr_type
    ,CAST(onnet_offnet_ind AS varchar(6)) AS onnet_offnet_ind
    ,CAST(incmng_outgng_ind AS VARCHAR(8)) AS incmng_outgng_ind
    ,CAST(cpa_flg AS VARCHAR(1)) AS cpa_flg
    ,CAST(imsi_classf AS VARCHAR(9)) AS imsi_classf
    ,CAST(peak_off_peak_period AS varchar(8)) AS peak_off_peak_period
    ,CAST(chrg_flg AS varchar(1)) AS chrg_flg
    ,CAST(no_of_events AS INT) AS no_of_events
    ,CAST(sum_of_chrg_dur AS DECIMAL(18,4))
    ,CAST(sum_of_actl_dur AS DECIMAL(18,4))
    ,CAST(sum_of_mou AS INT) AS sum_of_mou
    ,CAST(sum_of_chrg_vol AS DECIMAL(38,4)) AS sum_of_chrg_vol
    ,CAST(sum_of_actl_vol AS DECIMAL(38,4)) AS sum_of_actl_vol
    ,CAST(usg_rev AS DECIMAL(18,4))
    ,CAST(offer_id AS varchar(10)) AS offer_id
    ,CAST(prod_id AS varchar(255)) AS prod_id
    ,CAST(imei_rng AS varchar(8)) AS imei_rng
    ,NULL AS contnt_item_prod_id
    ,NULL AS APN_ID_VAL
    ,CAST(AIRTM_TYPE_CD AS varchar(100)) AS USG_SRVC_PROD_ID
    ,CAST(opr_id AS varchar(255)) AS opr_id
    ,CAST(drop_call_ind AS varchar(1)) AS drop_call_ind
    ,CAST(usg_type AS varchar(30)) AS usg_type
    ,CAST('CDR'  AS varchar(6))    AS SRC
    ,NULL AS CONTNT_APP_CD
    ,CAST(comp_cd AS varchar(2)) AS comp_cd
    ,CAST(comp_shrt_nm AS varchar(50)) AS comp_shrt_nm
    ,adjustment_flag 
	,CAST(USG_REV_MAIN_AMT AS DECIMAL(18,4)) AS USG_REV_MAIN_AMT
	,CAST(USG_REV_LOAN_AMT AS DECIMAL(18,4)) AS USG_REV_LOAN_AMT
	,CAST(USG_REV_DEBT_AMT AS DECIMAL(18,4)) AS USG_REV_DEBT_AMT
	,CAST(USG_REV_OTH_AMT AS DECIMAL(18,4)) AS USG_REV_OTH_AMT
	,CAST(USG_REV_BONUS_HAPPY_NETCALL_AMT AS DECIMAL(18,4)) AS USG_REV_BONUS_HAPPY_NETCALL_AMT
	,CAST(USG_REV_BONUS_HAPPY_ONETCALL_AMT AS DECIMAL(18,4)) AS USG_REV_BONUS_HAPPY_ONETCALL_AMT
	,CAST(USG_REV_BONUS_OTH_AMT AS DECIMAL(18,4)) AS USG_REV_BONUS_OTH_AMT
    ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
    ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP) AS REC_END_DT
    ,CAST(0 as INT) AS REC_DELETED_FLAG
    ,CAST('0' AS VARCHAR(10)) AS CTL_ID
    ,NULL                       AS INS_PROC_NAME
    ,NULL                       AS INS_TXF_BATCHID
    ,NULL                       AS UPD_PROC_NAME
    ,NULL                       AS UPD_TXF_BATCHID
    ,CAST('${PROCESS_NAME}' AS VARCHAR(100)) AS PROCESS_NAME
	,CAST('${DATE_DATE}' AS VARCHAR(10)) AS BUSINESS_DATE
FROM ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T05; /*VOL_FCT_USG_DAIL*/

/*DROP TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T01;
DROP TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T02;
DROP TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T04;
DROP TABLE ${DB_STAGE}.IUSAGE_FCT_USG_DAIL_NDATA_T05;
*/
