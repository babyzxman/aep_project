/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_VAS_USG_POP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_VAS_USG_POP
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose     :  SQL Script to load T3 - summary daily VAS Usage for Post-paid customer.
#  Target Table         :  DTPHTC.DAIL_VAS_USG_POP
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
#  Version   Changed By     Date  Descriptions
#  ---------------------------------------------------------------------
#  1.0     Gun T.   2020-10-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- ----------------------------------------------------------------------------------------
-- Postpaid : PRE_PST_NOW_PMT_CD = '0' , CDR Rated normal
-- ----------------------------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_VAS_USG_POP_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_VAS_USG_POP_T01
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
SELECT
    NARU.NTWK_ACTY_START_DT       
   ,NARU.CHRGD_SBSCRPN_ID         
   ,NARU.USG_SRVC_PROD_ID         
   ,NARU.CHRGD_ACCT_ID            
   ,NARU.PRIM_OFFER_ID            
   ,NARU.NTWK_ACTY_DIRCTN_CD      
   ,NARU.NTWK_ACTY_CHRG_AMT
   ,NARU.PRIM_PROD_ID              
   ,NARU.USG_TYPE_CD   
   ,NARU.CONTNT_ITEM_PROD_ID
   ,NARU.CALL_TYPE_CD
   ,NARU.ATX_PROD_ID
   ,NARU.APN_ID_VAL                
   ,NARU.PRIM_DEFND_VAL_ID         
   ,NARU.CONTNT_APP_CD             
   ,NARU.COMP_CD                   
   ,NARU.NTWK_ACTY_CHRG_AMT_MAIN
   ,NARU.CHRG_DUR_MEAS
   ,NARU.DUR_MEAS
   ,NARU.CHRG_BYTE
   ,NARU.TTL_DATA_VOL_NUM
   ,NARU.NCALL
   ,NARU.CNTNT_PYMNT_IND
   ,NARU.PRE_PST_NOW_PMT_CD
   ,CHRG_DUR_UOM_CD
   ,PRIM_DEFND_VAL_ID AS DEFND_VAL_ID
   ,CHRG_TIME
   ,NTWRK_ACTVTY_ID
   ,DATA_DT
FROM  ${DB_COMMON}.USG_A_USAGE_DAILY AS NARU
WHERE NARU.DATA_DT = '${DATE_DATE}' 
  --AND NARU.DATA_DT <= '${NEXT_DATE_DATE}'
  AND NARU.PRE_PST_NOW_PMT_CD = '1' -- 0:Prepaid, 1:Postpaid
  AND NARU.NTWK_ACTY_START_DT is not null
  AND (( NARU.CALL_TYPE_CAT <> 'Voice' AND NARU.CALL_SRVC_TYPE_CD = 'Domestic') OR
        ( NARU.CALL_TYPE_GRP IN ('SMS','MMS') AND NARU.CALL_SRVC_TYPE_CD = 'IDD'))
);

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_VAS_USG_POP_T02;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_VAS_USG_POP_T02
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(
SELECT 
   DATA_DT
   ,NARU.NTWK_ACTY_START_DT        AS NTWK_ACTY_START_DT
   ,NARU.CHRGD_SBSCRPN_ID          AS SBSCRPN_ID
   ,NARU.USG_SRVC_PROD_ID          AS AIRTM_TYPE_CD
   ,CAST(NULL AS INT)              AS VAS_APPL_CD
   ,NARU.CHRGD_ACCT_ID             AS ACCT_ID
   ,NARU.PRIM_OFFER_ID             AS OFFER_ID
   ,NARU.NTWK_ACTY_DIRCTN_CD       AS NTWK_ACTY_REC_TYPE_CD
   ,(CASE WHEN NARU.NTWK_ACTY_CHRG_AMT = 0 THEN 0 ELSE 1 END) AS CHRG_FLAG
   ,NARU.PRIM_PROD_ID              AS PROD_ID
   ,NARU.USG_SRVC_PROD_ID          AS USG_SRVC_PROD_ID
   ,(CASE WHEN NARU.USG_TYPE_CD = 'Content' THEN NARU.CONTNT_ITEM_PROD_ID WHEN NARU.USG_TYPE_CD <> 'Content' AND NARU.CALL_TYPE_CD = 2 THEN NARU.ATX_PROD_ID END) 
      AS CONTNT_ITEM_PROD_ID
   ,NARU.APN_ID_VAL                AS APN_ID_VAL
   ,NARU.PRIM_DEFND_VAL_ID         AS DEFND_VAL_ID
   ,NARU.CONTNT_APP_CD             AS CONTNT_APP_CD
   ,NARU.COMP_CD                   AS COMP_CD
   ,C.CO_TYPE_SHRT_NM              AS COMP_SHRT_NM
   ,SUM(NARU.NTWK_ACTY_CHRG_AMT_MAIN) AS NTWK_ACTY_ACTL_AMT
   ,SUM(CASE WHEN DIM.CALL_TYPE_GRP IN ('SMS','MMS') THEN NARU.CHRG_TIME*60 ELSE NARU.CHRG_TIME END )  AS CHRG_DUR_TM
   ,SUM(CASE WHEN DIM.CALL_TYPE_GRP IN ('SMS','MMS') THEN NARU.DUR_MEAS*60 ELSE NARU.DUR_MEAS END ) AS ACTL_DUR_TM
   ,SUM(NARU.CHRG_BYTE/1024.0)     AS CHRG_VOL
   ,SUM(CAST(NARU.TTL_DATA_VOL_NUM AS DECIMAL(18,4))/1024) AS ACTL_VOL
   ,SUM(NARU.NCALL)                AS NCALL
   ,SUM(CASE WHEN NARU.NTWK_ACTY_CHRG_AMT >= 0 THEN NARU.NCALL END) AS NCALL_CHRG
   ,SUM(CASE WHEN NARU.CNTNT_PYMNT_IND = 2 THEN NARU.NCALL END)     AS NCALL_REFUND
FROM  ${DB_STAGE}.IUSAGE_DAIL_VAS_USG_POP_T01 AS NARU
INNER JOIN ${DB_AGG}.DIM_CO_TYPE AS C
   ON NARU.COMP_CD = C.CO_TYPE_CD
INNER JOIN ${DB_AGG}.DIM_CALL_TYPE DIM
   ON NARU.USG_SRVC_PROD_ID = DIM.USG_SRVC_PROD_ID
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17
);

-- RTG_TABLE_NAME : ${DB_STAGE}.DAIL_VAS_USG_POP_IUSAGE
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
   DATA_DT
   ,ntwk_acty_start_dt
   ,sbscrpn_id
   ,airtm_type_cd
   ,vas_appl_cd
   ,acct_id
   ,offer_id
   ,ntwk_acty_rec_type_cd
   ,ntwk_acty_actl_amt
   ,chrg_dur_tm
   ,actl_dur_tm
   ,chrg_vol
   ,actl_vol
   ,ncall
   ,chrg_flag
   ,prod_id
   ,usg_srvc_prod_id
   ,contnt_item_prod_id
   ,apn_id_val
   ,defnd_val_id
   ,contnt_app_cd
   ,ncall_chrg
   ,ncall_refund
   ,comp_cd
   ,comp_shrt_nm
   ,edw_prod_id
   ,edw_usg_srvc_prod_id
   ,edw_contnt_item_prod_id
     ,REC_START_DT
     ,REC_END_DT
     ,REC_DELETED_FLAG
     ,CTL_ID
     ,INS_PROC_NAME
     ,INS_TXF_BATCHID
     ,UPD_PROC_NAME
     ,UPD_TXF_BATCHID
     ,BUSINESS_DATE
	  -- EXECUTION_ID,
	  -- PROCESS_NAME,
      -- DW_LAST_UPDATE_TIME
)
select
   CAST(DATA_DT AS VARCHAR(10)) AS DATA_DT
   ,cast(ntwk_acty_start_dt      as varchar(10)  ) as  ntwk_acty_start_dt
   ,cast(sbscrpn_id              as bigint       ) as  sbscrpn_id
   ,cast(airtm_type_cd           as varchar(10)  ) as  airtm_type_cd
   ,cast(vas_appl_cd             as int          ) as  vas_appl_cd
   ,cast(acct_id                 as bigint       ) as  acct_id
   ,cast(offer_id                as varchar(10)  ) as  offer_id
   ,cast(ntwk_acty_rec_type_cd   as int          ) as  ntwk_acty_rec_type_cd
   ,cast(ntwk_acty_actl_amt      as decimal(18,4)) as  ntwk_acty_actl_amt
   ,cast(chrg_dur_tm             as bigint       ) as  chrg_dur_tm
   ,cast(actl_dur_tm             as bigint       ) as  actl_dur_tm
   ,cast(chrg_vol                as decimal(18,4)) as  chrg_vol
   ,cast(actl_vol                as decimal(18,4)) as  actl_vol
   ,cast(ncall                   as bigint       ) as  ncall
   ,cast(chrg_flag               as bigint       ) as  chrg_flag
   ,cast(prod_id                 as varchar(255) ) as  prod_id
   ,cast(usg_srvc_prod_id        as varchar(255) ) as  usg_srvc_prod_id
   ,cast(contnt_item_prod_id     as varchar(255) ) as  contnt_item_prod_id
   ,cast(apn_id_val              as varchar(100) ) as  apn_id_val
   ,cast(defnd_val_id            as int          ) as  defnd_val_id
   ,cast(contnt_app_cd           as int          ) as  contnt_app_cd
   ,cast(ncall_chrg              as bigint       ) as  ncall_chrg
   ,cast(ncall_refund            as bigint       ) as  ncall_refund
   ,cast(comp_cd                 as varchar(50)  ) as  comp_cd
   ,cast(comp_shrt_nm            as varchar(50)  ) as  comp_shrt_nm
   ,cast(null                    as int          ) as  edw_prod_id
   ,cast(null                    as varchar(10)  ) as  edw_usg_srvc_prod_id
   ,cast(null                    as varchar(10)  ) as  edw_contnt_item_prod_id
/* processing columns */
       ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
       ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP)  AS REC_END_DT
       ,0                                         AS REC_DELETED_FLAG
       ,CAST('0' AS VARCHAR(10))                   AS CTL_ID 
       ,CAST('${PROCESS_NAME}' AS VARCHAR(30))     AS INS_PROC_NAME 
       ,NULL AS INS_TXF_BATCHID 
       ,NULL AS UPD_PROC_NAME 
       ,NULL AS UPD_TXF_BATCHID
       ,CAST('${DATE_DATE}' AS VARCHAR(10)) AS BUSINESS_DATE
FROM ${DB_STAGE}.IUSAGE_DAIL_VAS_USG_POP_T02
;


