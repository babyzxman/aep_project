/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_MNTH_IR_INBOUND_USG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_MNTH_IR_INBOUND_USG 
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary semantic MNTH_IR_INBOUND_USG
#                          Usage Application dtac i.e. View, subscriber, register package.
#  Target Table         :  DTPVTC.MNTH_IR_INBOUND_USG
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Gun T.            2020-10-28         Initial Version
#  2.0     Nattawut K.        2023-10-09         Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_VOL_MNTH_IR_INBOUND_USG;

CREATE TABLE ${DB_STAGE}.TEMP_VOL_MNTH_IR_INBOUND_USG AS
(
SELECT 
        '${MONTH_ID}'::INT         AS NTWK_ACTY_START_MNTH
	,ORIGNG_SRVC_NUM_VAL
	,SBSCRPN_ID
	,NTWK_ACTY_DIRCTN_CD
	,USG_SRVC_PROD_ID
	,SRVC_TYPE_CD
	,ORIGNG_NTWK_CD
	,ORIGNG_CNTRY_ID
	,TRMNG_CNTRY_ID
	,TRMNG_CONTINENT_ZONE_ID
	,TRMNG_TELNR_GRP_ID
	,CALL_DEST
	,ORIGNG_CELL_SITE_ID
	,CAML_IND
	,INFO_SRC
	,CO_TYPE_CD
	,IMSI_NUM
	,SUM(NCALL)        AS NCALL
	,SUM(ACTL_DUR_SEC) AS ACTL_DUR_SEC
	,SUM(ACTL_DUR_MIN) AS ACTL_DUR_MIN
	,SUM(CHRG_DUR_SEC) AS CHRG_DUR_SEC
	,SUM(CHRG_DUR_MIN) AS CHRG_DUR_MIN
	,SUM(ACTL_VOL)     AS ACTL_VOL
	,SUM(CHRG_VOL)     AS CHRG_VOL
	,SUM(ACTL_AMNT)    AS ACTL_AMNT
	,SUM(SDR_AMNT)     AS SDR_AMNT
	,SUM(BASE_AMNT)    AS BASE_AMNT
FROM ${DB_AGG}.DAIL_IR_INBOUND_USG
WHERE REC_START_DT::DATE BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17
);

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
      (
       NTWK_ACTY_START_MNTH
      ,ORIGNG_SRVC_NUM_VAL
      ,SBSCRPN_ID
      ,NTWK_ACTY_DIRCTN_CD
      ,USG_SRVC_PROD_ID
      ,SRVC_TYPE_CD
      ,ORIGNG_NTWK_CD
      ,ORIGNG_CNTRY_ID
      ,TRMNG_CNTRY_ID
      ,TRMNG_CONTINENT_ZONE_ID
      ,CALL_DEST
      ,ORIGNG_CELL_SITE_ID
      ,CAML_IND
      ,INFO_SRC
      ,NCALL
      ,ACTL_DUR_SEC
      ,ACTL_DUR_MIN
      ,CHRG_DUR_SEC
      ,CHRG_DUR_MIN
      ,ACTL_VOL
      ,CHRG_VOL
      ,ACTL_AMNT
      ,SDR_AMNT
      ,BASE_AMNT
      ,CO_TYPE_CD
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
	  ,IMSI_NUM
      )
SELECT NTWK_ACTY_START_MNTH
      ,ORIGNG_SRVC_NUM_VAL
      ,SBSCRPN_ID
      ,NTWK_ACTY_DIRCTN_CD
      ,USG_SRVC_PROD_ID
      ,SRVC_TYPE_CD
      ,ORIGNG_NTWK_CD
      ,ORIGNG_CNTRY_ID
      ,TRMNG_CNTRY_ID
      ,TRMNG_CONTINENT_ZONE_ID
      ,CALL_DEST
      ,ORIGNG_CELL_SITE_ID
      ,CAML_IND
      ,INFO_SRC
      ,NCALL
      ,ACTL_DUR_SEC
      ,ACTL_DUR_MIN
      ,CHRG_DUR_SEC
      ,CHRG_DUR_MIN
      ,ACTL_VOL
      ,CHRG_VOL
      ,ACTL_AMNT
      ,SDR_AMNT
      ,BASE_AMNT
      ,CO_TYPE_CD
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP)   AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,0 AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE                       AS BUSINESS_DATE
	  ,IMSI_NUM
FROM  ${DB_STAGE}.TEMP_VOL_MNTH_IR_INBOUND_USG;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_VOL_MNTH_IR_INBOUND_USG;
