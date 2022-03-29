/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_IR_OUTBOUND_USG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_IR_OUTBOUND_USG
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
#  1.0     Aman M.            2020-12-03         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS DTPVTT.EXT_VOL_DAIL_IR_OUTB_USG;
DROP TABLE IF EXISTS DTPVTT.VOL_DAIL_IR_OUTB_USG;
DROP TABLE IF EXISTS DTPVTT.VOL_TAP_IR_USG;

/* Transfer data Vertica to Impala */

CREATE EXTERNAL TABLE DTPVTT.EXT_VOL_DAIL_IR_OUTB_USG
(
    ntwk_acty_start_dt          VARCHAR(50),
    sbscrpn_id                  VARCHAR(80),
    ntwk_acty_dirctn_cd         VARCHAR(50),
    usg_srvc_prod_id            VARCHAR(50),
    srvc_type_cd                VARCHAR(50),
    acct_type_cd                INT,
    acct_class_cd               VARCHAR(20),
    offer_id                    VARCHAR(80),
    add_offer_id                VARCHAR(80),
    add_prod_id                 VARCHAR(80),
    srvc_prod_id                VARCHAR(80),
    origng_ntwk_cd              DECIMAL(38,4),
    trmng_cntry_id              VARCHAR(50),
    origng_cntry_id             VARCHAR(100),
    trmng_continent_zone_id     VARCHAR(80),
    call_dest                   VARCHAR(80),
    r2m_ind                     VARCHAR(80),
    happ_go_intr_ind            INT,
    prep_caml_ind               VARCHAR(80),
    info_src                    INT,
    comp_cd                     VARCHAR(50),
    rat_type_cd                 INT,
    ncall                       VARCHAR(50),
    actl_dur_sec                DECIMAL(18,4),
    actl_dur_min                DECIMAL(29,11),
    chrg_dur_sec                DECIMAL(18,4),
    chrg_dur_min                DECIMAL(29,11),
    actl_vol                    DECIMAL(38,13),
    chrg_vol                    DECIMAL(38,13),
    actl_amnt                   DECIMAL(18,4),
    sdr_amnt                    DECIMAL(18,4),
    base_amnt                   DECIMAL(18,4)
)
AS 
COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/vol_dail_ir_outb_usg/*.parq'
PARQUET;

CREATE TABLE DTPVTT.VOL_DAIL_IR_OUTB_USG
(
    ntwk_acty_start_dt          VARCHAR(50),
    sbscrpn_id                  VARCHAR(80),
    ntwk_acty_dirctn_cd         VARCHAR(50),
    usg_srvc_prod_id            VARCHAR(50),
    srvc_type_cd                VARCHAR(50),
    acct_type_cd                INT,
    acct_class_cd               VARCHAR(20),
    offer_id                    VARCHAR(80),
    add_offer_id                VARCHAR(80),
    add_prod_id                 VARCHAR(80),
    srvc_prod_id                VARCHAR(80),
    origng_ntwk_cd              VARCHAR(80),
    trmng_cntry_id              VARCHAR(50),
    origng_cntry_id             VARCHAR(100),
    trmng_continent_zone_id     VARCHAR(80),
    call_dest                   VARCHAR(80),
    r2m_ind                     VARCHAR(80),
    happ_go_intr_ind            INT,
    prep_caml_ind               VARCHAR(80),
    info_src                    INT,
    comp_cd                     VARCHAR(50),
    rat_type_cd                 INT,
    ncall                       VARCHAR(50),
    actl_dur_sec                DECIMAL(18,4),
    actl_dur_min                DECIMAL(29,11),
    chrg_dur_sec                DECIMAL(18,4),
    chrg_dur_min                DECIMAL(29,11),
    actl_vol                    DECIMAL(38,13),
    chrg_vol                    DECIMAL(38,13),
    actl_amnt                   DECIMAL(18,4),
    sdr_amnt                    DECIMAL(18,4),
    base_amnt                   DECIMAL(18,4)
);

INSERT INTO DTPVTT.VOL_DAIL_IR_OUTB_USG
SELECT
    ntwk_acty_start_dt     
    ,sbscrpn_id             
    ,ntwk_acty_dirctn_cd    
    ,usg_srvc_prod_id       
    ,srvc_type_cd           
    ,acct_type_cd           
    ,acct_class_cd          
    ,offer_id               
    ,add_offer_id           
    ,add_prod_id            
    ,srvc_prod_id           
    ,origng_ntwk_cd         
    ,trmng_cntry_id         
    ,origng_cntry_id        
    ,trmng_continent_zone_id
    ,call_dest              
    ,r2m_ind                
    ,happ_go_intr_ind       
    ,prep_caml_ind          
    ,info_src               
    ,comp_cd                
    ,rat_type_cd            
    ,ncall                  
    ,actl_dur_sec           
    ,actl_dur_min           
    ,chrg_dur_sec           
    ,chrg_dur_min           
    ,actl_vol               
    ,chrg_vol               
    ,actl_amnt              
    ,sdr_amnt               
    ,base_amnt              
FROM DTPVTT.EXT_VOL_DAIL_IR_OUTB_USG;

/* Run On Vretica */

CREATE TABLE DTPVTT.VOL_TAP_IR_USG AS
(
SELECT 
CAST(USG.NTWK_ACTVTY_START_DTTM AS DATE)    AS NTWK_ACTY_START_DT
	,USG.NTWK_ACTVTY_START_DTTM
    ,COALESCE(ORIGNG_MSISDN,TRMNG_MSISDN)   AS ORIGNG_SRVC_NUM_VAL
    ,COALESCE(TRMNG_MSISDN,'-1')            AS TRMNG_SRVC_NUM_VAL
    ,USG.NTWK_ACTVTY_DIRCTN_ID
    ,USG.NTWK_ACTVTY_DIRCTN_CD
    ,USG.CALLD_TO_HM_CNTRY_ID
    ,USG.CALLD_FROM_HM_CNTRY_ID
    ,USG.ORIGNG_HM_NTWK_OPR_ID
    ,USG.CALLD_TO_ROAMG_CNTRY_ID
    ,USG.CALLD_FROM_ROAMG_CNTRY_ID
    ,USG.ORIGNG_ROAMG_NTWK_OPR_ID
    ,USG.TRMNG_ROAMG_NTWK_OPR_ID
    ,USG.SRVC_TYPE_CD
    ,USG.NTWK_ACTVTY_ID
    ,USG.ACCT_CO_PARTY_TYPE    
    ,USG.CAMEL_SRVC_LVL_CD
    ,COALESCE(IMSI_NUM,TRMNG_IMSI)          AS ORIGNG_IMSI_NUM
    ,USG.TRMNG_IMSI
    ,USG.TAP_CHRG_ITEM_CD
    ,USG.ACTL_DURATION
    ,USG.CHRGD_DURATION
    ,USG.NTWK_ACTVTY_CHRG_AMT
    ,USG.CHRGD_MSISDN
    ,ROW_NUMBER() OVER(PARTITION BY USG.NTWK_ACTVTY_ID ORDER BY USG.NTWK_ACTVTY_ID) AS RNK
    ,CASE
        WHEN NAD.NTWK_ACTY_DIRCTN_DESC = 'Incoming'
            THEN USG.CALLD_FROM_HM_CNTRY_ID
		ELSE USG.CALLD_TO_HM_CNTRY_ID
    END                                                                                                                 AS TRMNG_CNTRY_ID_A
    ,CASE
        WHEN NAD.NTWK_ACTY_DIRCTN_DESC = 'Incoming'
            THEN USG.CALLD_TO_ROAMG_CNTRY_ID
		ELSE USG.CALLD_FROM_ROAMG_CNTRY_ID
    END                                                                                                                 AS ORIGNG_CNTRY_ID_A
FROM DTPVTC.USG_T_NTWK_ACTVTY_TAP_DATA AS USG
LEFT JOIN DTPVWA.NTWK_ACTY_DIRCTN  AS NAD
    ON USG.NTWK_ACTVTY_DIRCTN_ID = NAD.NTWK_ACTY_DIRCTN_CD 
WHERE USG.TAP_FILENAME NOT LIKE 'CDTHA%' /* TAP IN  */
AND USG.FILE_DATE = '${DATE_DATE}'
);

INSERT INTO DTPVTT.VOL_DAIL_IR_OUTB_USG
(
    NTWK_ACTY_START_DT
    ,SBSCRPN_ID
    ,NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD
    ,ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,OFFER_ID
    ,ADD_OFFER_ID
    ,ADD_PROD_ID
    ,SRVC_PROD_ID
    ,ORIGNG_NTWK_CD
    ,TRMNG_CNTRY_ID
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CONTINENT_ZONE_ID
    ,CALL_DEST
    ,R2M_IND
    ,HAPP_GO_INTR_IND
    ,PREP_CAML_IND
    ,INFO_SRC
    ,comp_cd
    ,NCALL
    ,ACTL_DUR_SEC
    ,ACTL_DUR_MIN
    ,CHRG_DUR_SEC
    ,CHRG_DUR_MIN
    ,ACTL_VOL
    ,CHRG_VOL
    --,ACTL_AMNT
    --,SDR_AMNT
    --,BASE_AMNT
)
SELECT
    IR_USG.NTWK_ACTY_START_DT
    ,AMSH.skey_sub_id                                                                                                    AS SBSCRPN_ID
    ,IR_USG.NTWK_ACTVTY_DIRCTN_CD
    ,NULL                                                                                                                AS USG_SRVC_PROD_ID
    ,IR_USG.SRVC_TYPE_CD
    ,CAST(ACT.ACCT_TYPE_CD AS INT)                                                                                       AS ACCT_TYPE_CD
    ,ACH.ACCT_CLASS_CD
    ,NULL                                                                                                                AS OFFER_ID
    ,NULL                                                                                                                AS ADD_OFFER_ID
    ,NULL                                                                                                                AS ADD_PROD_ID
    ,TRIM(IR_USG.CAMEL_SRVC_LVL_CD)                                                                                 AS SRVC_PROD_ID
    ,CASE
        WHEN NAD.NTWK_ACTY_DIRCTN_DESC = 'Incoming'
            THEN IR_USG.TRMNG_ROAMG_NTWK_OPR_ID
		ELSE IR_USG.ORIGNG_ROAMG_NTWK_OPR_ID
    END                                                                                                                 AS ORIGNG_NTWK_CD
    ,IR_USG.TRMNG_CNTRY_ID_A
    ,IR_USG.ORIGNG_CNTRY_ID_A
    ,NULL                                                                                                                AS TRMNG_CONTINENT_ZONE_ID
    ,CASE
        WHEN CTHC.name_lang1 = 'THAILAND' 
            THEN '0' /* Back Home */
		WHEN IR_USG.ORIGNG_CNTRY_ID_A = IR_USG.TRMNG_CNTRY_ID_A
            THEN '1' --'Local'
		WHEN (IR_USG.ORIGNG_CNTRY_ID_A IS NULL) AND (IR_USG.TRMNG_CNTRY_ID_A IS NULL)
            THEN '5' /* Not Available */
		ELSE '2' /* International */
    END                                                                                                                 AS CALL_DEST
    ,NULL                                                                                                                AS R2M_IND
    ,NULL                                                                                                                AS HAPP_GO_INTR_IND
    ,CASE 
        WHEN IR_USG.CAMEL_SRVC_LVL_CD IS NOT NULL
            THEN 1
        ELSE 0
    END                                                                                                                 AS PREP_CAML_IND
    ,CASt(2 AS INT)                                                                                                     AS INFO_SRC /* Data from TAPIN Source*/ 
    ,IR_USG.ACCT_CO_PARTY_TYPE                                                                                          AS CO_TYPE_CD                       
    ,COUNT(DISTINCT CAST(IR_USG.NTWK_ACTVTY_START_DTTM AS VARCHAR(255))||TRIM(COALESCE(IR_USG.ORIGNG_SRVC_NUM_VAL,IR_USG.TRMNG_SRVC_NUM_VAL,'-999'))||TRIM(COALESCE(IR_USG.ORIGNG_IMSI_NUM,IR_USG.TRMNG_IMSI,'-9999'))||TRIM(COALESCE(IR_USG.NTWK_ACTVTY_DIRCTN_CD,'-1'))||TRIM(COALESCE(IR_USG.SRVC_TYPE_CD,'-999'))) AS NCALL
    ,SUM(CAST(CASE
                WHEN IR_USG.TAP_CHRG_ITEM_CD = 'E' /*Event based Charge*/  AND RNK =1
                    THEN 60
   				WHEN IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */ AND RNK =1
                    THEN IR_USG.ACTL_DURATION
   				ELSE 0
            END AS DEC(18,4)))                                                                                          AS ACTL_DUR_SEC
    ,SUM(CAST(CASE
                WHEN  IR_USG.TAP_CHRG_ITEM_CD = 'E' /*Event based Charge*/  AND RNK =1
                    THEN 60
    			WHEN  IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */ AND RNK =1
                    THEN IR_USG.ACTL_DURATION
    			ELSE 0
            END AS DEC(18,4))/60.0000)                                                                                  AS ACTL_DUR_MIN
    ,SUM(CAST(CASE
                WHEN IR_USG.TAP_CHRG_ITEM_CD = 'E' /*Event based Charge*/ AND RNK =1
                    THEN 60
				WHEN IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */ AND RNK =1
                    THEN IR_USG.CHRGD_DURATION
				ELSE 0
            END AS DEC(18,4)))                                                                                          AS CHRG_DUR_SEC
    ,SUM(CAST(CASE
                WHEN IR_USG.TAP_CHRG_ITEM_CD = 'E' /*Event based Charge*/ AND RNK =1
                    THEN 60
				WHEN IR_USG.TAP_CHRG_ITEM_CD = 'D' /* Duration based charge */ AND RNK =1
                    THEN IR_USG.CHRGD_DURATION
				ELSE 0
            END AS DEC(18,4))/60.0000)                                                                                  AS CHRG_DUR_MIN
    ,SUM(CAST(CASE
                WHEN IR_USG.TAP_CHRG_ITEM_CD = 'X' /* Volume (total volume) based charge */  AND RNK =1
                    THEN IR_USG.ACTL_DURATION
                ELSE 0.0000
            END AS DEC(18,4)) /1024.0000 )                                                                              AS ACTL_VOL
    ,SUM(CAST(CASE
                WHEN IR_USG.TAP_CHRG_ITEM_CD = 'X' /* Volume (total volume) based charge */ AND RNK =1
                    THEN IR_USG.CHRGD_DURATION
                ELSE 0.0000
            END AS DEC(18,4)) /1024.0000 )                                                                              AS CHRG_VOL
FROM DTPVTT.VOL_TAP_IR_USG AS IR_USG
LEFT JOIN DTPVTO.DWL_PRIMARY_MSISDN_LKP AS AMSH
    ON IR_USG.CHRGD_MSISDN = AMSH.msisdn_encr   --msisdn_encr
LEFT JOIN DTPVTC.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS ACH
    ON AMSH.sub_id = ACH.ACCT_ID
    AND DAY_ID = '${DATE_DATE}'
LEFT JOIN DTPVTC.SUB_D_PROFILE_ACCOUNT_DAILY AS ACT
    ON AMSH.sub_id = ACT.ACCT_ID
LEFT JOIN DTPVTO.DIM_CBS_TB_COUNTRYDEF AS CTHC
    ON CTHC.countrycode = COALESCE( IR_USG.CALLD_FROM_HM_CNTRY_ID, IR_USG.CALLD_TO_HM_CNTRY_ID)  --TRMNG_CNTRY_ID_A
LEFT JOIN DTPVWA.NTWK_ACTY_DIRCTN  AS NAD
    ON IR_USG.NTWK_ACTVTY_DIRCTN_ID = NAD.NTWK_ACTY_DIRCTN_CD 
GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21 ;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       NTWK_ACTY_START_DT
      ,SBSCRPN_ID
      ,NTWK_ACTY_DIRCTN_CD
      ,USG_SRVC_PROD_ID
      ,SRVC_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,OFFER_ID
      ,ADD_OFFER_ID
      ,ADD_PROD_ID
      ,SRVC_PROD_ID
      ,ORIGNG_NTWK_CD
      ,ORIGNG_CNTRY_ID
      ,TRMNG_CNTRY_ID
      ,TRMNG_CONTINENT_ZONE_ID
      ,CALL_DEST
      ,R2M_IND
      ,HAPP_GO_INTR_IND
      ,PREP_CAML_IND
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
      ,RAT_TYPE_CD
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
)
SELECT 
      CAST(NTWK_ACTY_START_DT AS timestamp)
      ,SBSCRPN_ID
      ,NTWK_ACTY_DIRCTN_CD
      ,USG_SRVC_PROD_ID
      ,SRVC_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,OFFER_ID
      ,ADD_OFFER_ID
      ,ADD_PROD_ID
      ,SRVC_PROD_ID
      ,CAST(ORIGNG_NTWK_CD AS varchar(80))
      ,CAST(ORIGNG_CNTRY_ID AS INT)
      ,CAST(TRMNG_CNTRY_ID AS INT)
      ,CAST(TRMNG_CONTINENT_ZONE_ID AS INT)
      ,CAST(CALL_DEST AS INT)
      ,CAST(R2M_IND AS INT)
      ,HAPP_GO_INTR_IND
      ,CAST(PREP_CAML_IND AS INT)
      ,INFO_SRC
      ,CAST(NCALL AS INT)
      ,ACTL_DUR_SEC
      ,ACTL_DUR_MIN
      ,CHRG_DUR_SEC
      ,CHRG_DUR_MIN
      ,ACTL_VOL
      ,CHRG_VOL
      ,ACTL_AMNT
      ,SDR_AMNT
      ,BASE_AMNT
      ,comp_cd
      ,RAT_TYPE_CD
      ,'${DATE_DATE} 00:00:00'          AS REC_START_DT
      ,'9999-12-31 23:59:59'            AS REC_END_DT
      ,'0'                              AS REC_DELETED_FLAG
      ,CAST(0 AS VARCHAR(10))           AS CTL_ID
      ,'${PROCESS_NAME}'                AS INS_PROC_NAME
      ,CAST(NULL AS INT)                AS INS_TXF_BATCHID
      ,CAST(NULL AS VARCHAR(30))        AS UPD_PROC_NAME
      ,CAST(NULL AS INT)                AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'
FROM  DTPVTT.VOL_DAIL_IR_OUTB_USG;

--DROP TABLE IF EXISTS DTPVTT.EXT_VOL_DAIL_IR_OUTB_USG;
--DROP TABLE IF EXISTS DTPVTT.VOL_DAIL_IR_OUTB_USG;
--DROP TABLE IF EXISTS DTPVTT.VOL_TAP_IR_USG;
