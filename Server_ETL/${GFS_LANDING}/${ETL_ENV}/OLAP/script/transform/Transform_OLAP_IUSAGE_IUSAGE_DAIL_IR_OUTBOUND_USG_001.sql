/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_IR_OUTBOUND_USG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_IR_OUTBOUND_USG
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPHTC.DAIL_IR_OUTBOUND_USG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  ${DB_STAGE}
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Aman M.            2020-12-03         Initial Version
#  2.0     Gun  T.            2021-03-15         IR Outbound data source TAP.
#  3.0     Nattawut K.        2023-10-09         Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/
--
-- -------*****  Source :: TAP IN Usage *****----------
--
DROP TABLE IF EXISTS ${DB_STAGE}.DAIL_IR_OUTB_USG_TAP;

CREATE TABLE ${DB_STAGE}.DAIL_IR_OUTB_USG_TAP
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT 
     CAST(from_timestamp(USG.ntwk_actvty_start_dttm,'yyyy-MM-dd') AS VARCHAR(10))  AS NTWK_ACTY_START_DT
    ,USG.ntwk_actvty_start_dttm      AS NTWK_ACTY_START_DTTM
    ,USG.origng_msisdn               AS ORIGNG_SRVC_NUM_VAL
    ,USG.trmng_msisdn                AS TRMNG_SRVC_NUM_VAL
    ,USG.ntwk_actvty_dirctn_id       AS NTWK_ACTY_DIRCTN_CD
    ,USG.ntwk_actvty_dirctn_nm       AS NTWK_ACTY_DIRCTN_NM -- 'Outgoing call','Incoming call'
    ,USG.CALLD_TO_HM_CNTRY_ID
    ,USG.CALLD_FROM_HM_CNTRY_ID
    ,USG.ORIGNG_HM_NTWK_OPR_ID
    ,USG.CALLD_TO_ROAMG_CNTRY_ID
    ,USG.CALLD_FROM_ROAMG_CNTRY_ID
    ,USG.ORIGNG_ROAMG_NTWK_OPR_ID
    ,USG.TRMNG_ROAMG_NTWK_OPR_ID
    ,(CASE WHEN USG.ntwk_actvty_dirctn_nm like 'Incoming%' 
           THEN USG.TRMNG_ROAMG_NTWK_OPR_ID
           ELSE USG.ORIGNG_ROAMG_NTWK_OPR_ID END)  AS ORIGNG_NTWK_CD           
    ,(CASE WHEN USG.ntwk_actvty_dirctn_nm like 'Incoming%' 
           THEN USG.CALLD_FROM_HM_CNTRY_ID
           ELSE USG.CALLD_TO_HM_CNTRY_ID END)      AS TRMNG_CNTRY_ID
    ,(CASE WHEN USG.ntwk_actvty_dirctn_nm like 'Incoming%' 
           THEN USG.CALLD_TO_ROAMG_CNTRY_ID
           ELSE USG.CALLD_FROM_ROAMG_CNTRY_ID END) AS ORIGNG_CNTRY_ID
    ,USG.SRVC_TYPE_CD
    ,USG.ntwk_actvty_id              AS NTWK_ACTY_ID
--    ,(case when USG.acct_co_party_type = 'DTN'  then '20'
--           when USG.acct_co_party_type = 'DTAC' then '10'
--		  else null end)             AS CO_PARTY_ID
    ,'20'                            AS CO_PARTY_ID
    ,USG.camel_srvc_lvl_cd           AS CAMEL_SRVC_LVL_TYPE_CD
    ,USG.origng_imsi                 AS ORIGNG_IMSI_NUM
    ,USG.trmng_imsi                  AS TRMNG_IMSI_NUM
    ,USG.tap_chrg_item_cd            AS TAP_CHRG_ITEM_CD
    ,USG.actl_duration               AS DUR_MEAS
    ,USG.chrgd_duration              AS CHRG_DUR_MEAS
    ,USG.ntwk_actvty_chrg_amt        AS NTWK_ACTY_CHRG_AMT
    ,(case when USG.ntwk_actvty_dirctn_cd in ('GPRS','GPRSLTE') and chrgd_msisdn = '-' 
           then USG.origng_msisdn
      else usg.chrgd_msisdn end)     AS CHRGD_ACCS_METH_ID
    ,USG.ntwk_actvty_sdr_cost        AS NTWK_ACTVTY_SDR_COST
    ,upper(USG.srvc_type_dsc)        AS NTWK_ACTY_CHRG_TYPE_DSC -- VOICE,SMS,DATA
    ,concat(from_timestamp(USG.ntwk_actvty_start_dttm,'yyyyMMddHHmmss'),
        COALESCE(USG.origng_msisdn,USG.trmng_msisdn,'-9'),
	COALESCE(USG.origng_imsi,USG.trmng_imsi,'-9'),
	COALESCE(USG.ntwk_actvty_dirctn_cd,'-9'),
	COALESCE(USG.SRVC_TYPE_CD,'-9')) as uni_ncall
	,(CASE WHEN USG.ntwk_actvty_dirctn_nm like 'Incoming%' 
           THEN USG.TRMNG_IMSI_NUM
           ELSE USG.ORIGNG_IMSI_NUM END)  AS IMSI_NUM
FROM  DTPHTC.USG_T_NTWK_ACTVTY_TAP_DATA   AS USG
WHERE USG.START_DATE = '${DATE_DATE}'
  AND NOT (USG.TAP_FILENAME LIKE 'CDTHA%')
);

-- Get Profile Account Class.
-- SUBSCRIPITON
DROP TABLE IF EXISTS ${DB_STAGE}.DAIL_IR_OUTBOUND_USG_SB;

CREATE TABLE ${DB_STAGE}.DAIL_IR_OUTBOUND_USG_SB
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
	SELECT SBSCRPN_ID, SBSCRPN_START_DT, SBSCRPN_END_DT, ACCS_METH_VAL, ACCT_ID
	FROM (
	SELECT 
	     skey_sub_id           as SBSCRPN_ID,
	     start_date            as SBSCRPN_START_DT,
	     end_date              as SBSCRPN_END_DT,
	     msisdn_encr           as ACCS_METH_VAL,
	     sub_id                as ACCT_ID,
	     msisdn                as msisdn,
	     row_number () over (partition by skey_sub_id order by end_date desc) as rank_no
	FROM ${DB_BASE}.DWL_PRIMARY_MSISDN_LKP
	WHERE end_date >= date_add(cast('${DATE_DATE}' as timestamp),-60)
	) AS V
	WHERE V.rank_no = 1
);

-- ACCOUNT
DROP TABLE IF EXISTS ${DB_STAGE}.DAIL_IR_OUTBOUND_USG_ACCT;

CREATE TABLE ${DB_STAGE}.DAIL_IR_OUTBOUND_USG_ACCT
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
select sbscrpn_id
      ,cust_numb
      ,subr_numb
      ,(case when telp_type = 'P' then '0' else '1' end) as acct_type_cd
      ,swon_dttm
      ,coalesce(swof_dttm,cast('9999-12-31 23:59:59' as timestamp)) as swof_dttm
from  DTPHTB.DWR_CCB_CS_SUBR_PCN 
);

--
-- Part TAP. summary outbound TAP.
--
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAIL_IR_OUTB_USG_TAP;

CREATE TABLE ${DB_STAGE}.VOL_DAIL_IR_OUTB_USG_TAP
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
  SELECT
     IR_USG.NTWK_ACTY_START_DT
    ,SB.SBSCRPN_ID                          AS SBSCRPN_ID
    ,IR_USG.NTWK_ACTY_DIRCTN_CD
    ,CAST(NULL AS VARCHAR(255))             AS USG_SRVC_PROD_ID
    ,IR_USG.SRVC_TYPE_CD
    ,ACC.ACCT_TYPE_CD                       AS ACCT_TYPE_CD
    ,CAST(ACH.CLSSFCN_TYP_CD AS VARCHAR(2)) AS ACCT_CLASS_CD
    ,CAST(NULL AS VARCHAR(10))              AS OFFER_ID
    ,CAST(NULL AS VARCHAR(8))               AS ADD_OFFER_ID
    ,CAST(NULL AS VARCHAR(255))             AS ADD_PROD_ID
    ,CAST(IR_USG.CAMEL_SRVC_LVL_TYPE_CD AS VARCHAR(255)) AS SRVC_PROD_ID
    ,IR_USG.ORIGNG_NTWK_CD
    ,IR_USG.TRMNG_CNTRY_ID
    ,IR_USG.ORIGNG_CNTRY_ID
    ,CAST(NULL AS INT)                      AS TRMNG_CONTINENT_ZONE_ID
    ,(CASE WHEN CTHC.CNTRY_NM = 'THAILAND' THEN '0'       -- Back Home
    	   WHEN IR_USG.ORIGNG_CNTRY_ID = IR_USG.TRMNG_CNTRY_ID THEN '1' -- Local
    	   WHEN IR_USG.ORIGNG_CNTRY_ID IS NULL AND IR_USG.TRMNG_CNTRY_ID IS NULL THEN '5' -- Not Available
           ELSE '2' -- International
      END)                               AS CALL_DEST
    ,CAST(NULL AS INT)                   AS R2M_IND
    ,CAST(NULL AS INT)                   AS HAPP_GO_INTR_IND
    ,(CASE WHEN IR_USG.CAMEL_SRVC_LVL_TYPE_CD IS NOT NULL THEN 1 ELSE 0 END)       AS PREP_CAML_IND
    ,CAST(2 AS INT)                      AS INFO_SRC  /* Data from TAPIN Source*/ 
    ,IR_USG.CO_PARTY_ID                  AS CO_TYPE_CD
	,IR_USG.IMSI_NUM
    ,COUNT(DISTINCT uni_ncall)           AS NCALL
    ,SUM(CAST(CASE WHEN IR_USG.TAP_CHRG_ITEM_CD = 'E' /* Event based Charge*/      THEN 60 
                   WHEN IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */  THEN IR_USG.DUR_MEAS
                   ELSE 0 END AS DECIMAL(18,4)))      AS ACTL_DUR_SEC
    ,SUM(CAST(CASE WHEN IR_USG.TAP_CHRG_ITEM_CD = 'E' /* Event based Charge*/      THEN 60 
                   WHEN IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */  THEN IR_USG.DUR_MEAS
                   ELSE 0 END AS DECIMAL(18,4))/60.0) AS ACTL_DUR_MIN
    ,SUM(CAST(CASE WHEN IR_USG.TAP_CHRG_ITEM_CD = 'E' /* Event based Charge*/      THEN 60 
                   WHEN IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */  THEN IR_USG.CHRG_DUR_MEAS
                   ELSE 0 END AS DECIMAL(18,4)))      AS CHRG_DUR_SEC
    ,SUM(CAST(CASE WHEN IR_USG.TAP_CHRG_ITEM_CD = 'E'  /* Event based Charge*/     THEN 60 
                   WHEN IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */  THEN IR_USG.CHRG_DUR_MEAS
                   ELSE 0 END AS DECIMAL(18,4))/60.0) AS CHRG_DUR_MIN
    ,SUM(CAST(CASE WHEN IR_USG.TAP_CHRG_ITEM_CD = 'X' /* Volume (total volume) based charge */ THEN IR_USG.DUR_MEAS ELSE 0.0 END AS DECIMAL(18,4)) /1024.0)      AS ACTL_VOL
    ,SUM(CAST(CASE WHEN IR_USG.TAP_CHRG_ITEM_CD = 'X' /* Volume (total volume) based charge */ THEN IR_USG.CHRG_DUR_MEAS ELSE 0.0 END AS DECIMAL(18,4))/1024.0)  AS CHRG_VOL 
    ,CAST(SUM(IR_USG.NTWK_ACTY_CHRG_AMT)   AS DECIMAL(18,4)) AS ACTL_AMNT
    ,CAST(SUM(IR_USG.NTWK_ACTVTY_SDR_COST) AS DECIMAL(18,4)) AS SDR_AMNT
    ,CAST(SUM(IR_USG.NTWK_ACTY_CHRG_AMT)   AS DECIMAL(18,4)) AS BASE_AMNT                     
 FROM ${DB_STAGE}.DAIL_IR_OUTB_USG_TAP           AS IR_USG
 LEFT JOIN ${DB_STAGE}.DAIL_IR_OUTBOUND_USG_SB   AS SB
 ON IR_USG.CHRGD_ACCS_METH_ID = SB.ACCS_METH_VAL
 AND (IR_USG.NTWK_ACTY_START_DTTM BETWEEN SB.SBSCRPN_START_DT AND SB.SBSCRPN_END_DT)
-- account class
 LEFT JOIN DTPHTB.DWR_ACCT_CLASS_HIST            AS ACH
 ON  SB.ACCT_ID = ACH.ACCT_ID
 AND (IR_USG.NTWK_ACTY_START_DTTM BETWEEN CAST(ACH.RCRD_STRT_DT AS timestamp) and CAST(ACH.RCRD_END_DT AS timestamp))
-- account type 
 LEFT JOIN ${DB_STAGE}.DAIL_IR_OUTBOUND_USG_ACCT AS ACC
  ON SB.SBSCRPN_ID = ACC.SBSCRPN_ID
 AND (IR_USG.NTWK_ACTY_START_DTTM BETWEEN ACC.SWON_DTTM AND ACC.SWOF_DTTM)
-- find country
 LEFT JOIN DTPHTA.CNTRY                        AS CTHC
 ON CTHC.CNTRY_ID = IR_USG.TRMNG_CNTRY_ID
GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22
);

