/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_FCT_SUBS_SERVICE_PREP_001.sql
#  Project         :  True Guarantee
#  Process name    :  VCDM_FCT_SUBS_SERVICE_PREP
#  Developer       :  Yutthana P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.FCT_SUBS_SERVICE_PREP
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
DROP TABLE IF EXISTS EDMACS.FCT_SUBS_SERVICE_PREP;


 --STEP 2 CREATE TABLE--
CREATE TABLE EDMACS.FCT_SUBS_SERVICE_PREP(
  DWH_KEY VARCHAR(1500), 
  PROD_KEY FLOAT, 
  PROD_NBR VARCHAR(300), 
  REF_RESRE_NBR VARCHAR(300), 
  ACCT_ID VARCHAR(180), 
  REF_TRANS_ID VARCHAR(300), 
  PROD_TYP_CD FLOAT, 
  PROD_TYP_NM VARCHAR(720), 
  PROD_SUB_TYP VARCHAR(18), 
  PROD_OFR_KEY FLOAT, 
  PROD_OFR_CD VARCHAR(300), 
  PROD_OFR_NM VARCHAR(765), 
  PROD_OFR_TYP VARCHAR(90), 
  EFF_DT TIMESTAMP, 
  EXP_DT TIMESTAMP, 
  EFF_TM_KEY_DAY FLOAT, 
  EXP_TM_KEY_DAY FLOAT, 
  PKG_DUE_DT TIMESTAMP, 
  PKG_END_DT TIMESTAMP, 
  SRC_TYP VARCHAR(12), 
  INS_WF_RUN_ID FLOAT, 
  PPN_TM TIMESTAMP, 
  UPD_WF_RUN_ID FLOAT, 
  UPD_TM TIMESTAMP, 
  HD_LOADDATE TIMESTAMP,
  PAR_KEY INT,
  PROCESS_NAME VARCHAR(90),
  VC_PAR_KEY DATE,
  VC_SYN_DATE TIMESTAMP DEFAULT NOW())
PARTITION BY (FCT_SUBS_SERVICE_PREP.VC_PAR_KEY));


 --STEP 3 INSERT DATA TO TABLE--
 INSERT INTO EDMACS.FCT_SUBS_SERVICE_PREP (
,  DWH_KEY
,  PROD_KEY
,  PROD_NBR
,  REF_RESRE_NBR
,  ACCT_ID
,  REF_TRANS_ID
,  PROD_TYP_CD
,  PROD_TYP_NM
,  PROD_SUB_TYP
,  PROD_OFR_KEY
,  PROD_OFR_CD
,  PROD_OFR_NM
,  PROD_OFR_TYP
,  EFF_DT
,  EXP_DT
,  EFF_TM_KEY_DAY
,  EXP_TM_KEY_DAY
,  PKG_DUE_DT
,  PKG_END_DT
,  SRC_TYP
,  INS_WF_RUN_ID
,  PPN_TM
,  UPD_WF_RUN_ID
,  UPD_TM
,  HD_LOADDATE
,  PAR_KEY
,  PROCESS_NAME
,  VC_PAR_KEY
,  VC_SYN_DATE
)
SELECT DWH_KEY
,  PROD_KEY
,  PROD_NBR
,  REF_RESRE_NBR
,  ACCT_ID
,  REF_TRANS_ID
,  PROD_TYP_CD
,  PROD_TYP_NM
,  PROD_SUB_TYP
,  PROD_OFR_KEY
,  PROD_OFR_CD
,  PROD_OFR_NM
,  PROD_OFR_TYP
,  EFF_DT
,  EXP_DT
,  EFF_TM_KEY_DAY
,  EXP_TM_KEY_DAY
,  PKG_DUE_DT
,  PKG_END_DT
,  SRC_TYP
,  INS_WF_RUN_ID
,  PPN_TM
,  UPD_WF_RUN_ID
,  UPD_TM
,  HD_LOADDATE
,  PAR_KEY
, 'TRU_FCT_SUBS_SERVICE_PREP' AS PROCESS_NAME
, VC_PAR_KEY
,CURRENT_TIMESTAMP AS VC_SYN_DATE
FROM EDWOACS.TRU_FCT_SUBS_SERVICE_PREP
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE ;
