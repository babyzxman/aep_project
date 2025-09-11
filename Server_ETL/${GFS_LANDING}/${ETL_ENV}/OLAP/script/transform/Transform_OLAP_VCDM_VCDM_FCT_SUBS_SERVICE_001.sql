/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_FCT_SUBS_SERVICE_001.sql
#  Project         :  True Guarantee
#  Process name    :  VCDM_FCT_SUBS_SERVICE
#  Developer       :  Yutthana P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.FCT_SUBS_SERVICE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Yutthana P.           2025-08-20      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DROP TABLE--
DROP TABLE IF EXISTS EDMACS.FCT_SUBS_SERVICE;


 --STEP 2 CREATE TABLE--
CREATE TABLE EDMACS.FCT_SUBS_SERVICE
(
    DWH_KEY varchar(500),
    PROD_KEY float,
    PROD_NBR varchar(100),
    REF_RESRE_NBR varchar(100),
    CUST_BAGG_NBR float,
    PROD_TYP_CD float,
    PROD_TYP_NM varchar(240),
    PROD_SUB_TYP varchar(6),
    PROD_OFR_KEY float,
    PROD_OFR_CD varchar(15),
    PROD_OFR_SEQ_NO float,
    PROD_OFR_NM varchar(255),
    EFF_DT timestamp,
    EXP_DT timestamp,
    EFF_TM_KEY_DAY float,
    EXP_TM_KEY_DAY float,
    SRVC_LVL varchar(1),
    PROD_OFR_TYP varchar(1),
    PROPERTY varchar(150),
    FUT_EXP_DT timestamp,
    OMX_FUT_EXP_DT timestamp,
    SRC_TYP varchar(4),
    INS_WF_RUN_ID float,
    PPN_TM timestamp,
    UPD_WF_RUN_ID float,
    UPD_TM timestamp,
    HD_LOADDATE timestamp,
    PAR_KEY int,
	PROCESS_NAME,
    VC_PAR_KEY date,
    VC_SYN_DATE timestamp DEFAULT (now())::timestamp
)
PARTITION BY (FCT_SUBS_SERVICE.VC_PAR_KEY);

 --STEP 3 INSERT DATA TO TABLE--
 INSERT INTO EDMACS.FCT_SUBS_SERVICE (
  DWH_KEY,
 PROD_KEY,
 PROD_NBR,
 REF_RESRE_NBR,
 CUST_BAGG_NBR,
 PROD_TYP_CD,
 PROD_TYP_NM,
 PROD_SUB_TYP,
 PROD_OFR_KEY,
 PROD_OFR_CD,
 PROD_OFR_SEQ_NO,
 PROD_OFR_NM,
 EFF_DT,
 EXP_DT,
 EFF_TM_KEY_DAY,
 EXP_TM_KEY_DAY,
 SRVC_LVL,
 PROD_OFR_TYP,
 PROPERTY,
 FUT_EXP_DT,
 OMX_FUT_EXP_DT,
 SRC_TYP,
 INS_WF_RUN_ID,
 PPN_TM,
 UPD_WF_RUN_ID,
 UPD_TM,
 HD_LOADDATE,
 PAR_KEY,
 PROCESS_NAME,
 VC_PAR_KEY,
 VC_SYN_DATE
)
SELECT DWH_KEY,
 PROD_KEY,
 PROD_NBR,
 REF_RESRE_NBR,
 CUST_BAGG_NBR,
 PROD_TYP_CD,
 PROD_TYP_NM,
 PROD_SUB_TYP,
 PROD_OFR_KEY,
 PROD_OFR_CD,
 PROD_OFR_SEQ_NO,
 PROD_OFR_NM,
 EFF_DT,
 EXP_DT,
 EFF_TM_KEY_DAY,
 EXP_TM_KEY_DAY,
 SRVC_LVL,
 PROD_OFR_TYP,
 PROPERTY,
 FUT_EXP_DT,
 OMX_FUT_EXP_DT,
 SRC_TYP,
 INS_WF_RUN_ID,
 PPN_TM,
 UPD_WF_RUN_ID,
 UPD_TM,
 HD_LOADDATE,
 PAR_KEY,
 'TRU_FCT_SUBS_SERVICE' AS PROCESS_NAME ,
 VC_PAR_KEY ,
CURRENT_TIMESTAMP AS VC_SYN_DATE
FROM EDWOACS.TRU_FCT_SUBS_SERVICE
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE ;
