/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_TRU_SL_DIM_MOOC_AREA_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_TRU_SL_DIM_MOOC_AREA
#  Developer       :  Nathawut K.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.TRU_SL_DIM_MOOC_AREA
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Nathawut K.           2024-11-01      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
TRUNCATE TABLE EDMACS.TRU_SL_DIM_MOOC_AREA;

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDMACS.TRU_SL_DIM_MOOC_AREA(
ZONE_TYPE
,TEAM_CODE
,SCAB_CODE
,CCAATT
,PROVINCE_KEY
,PROVINCE_TH
,DISTRICT_TH
,SUB_DISTRICT_TH
,PROVINCE_ENG
,DISTRICT_EN
,SUB_DISTRICT_EN
,TDS_RGM
,TDS_PROVINCE
,TDS_SGMD
,ORGID_P
,ORG_LEVEL_P
,ORGID_G
,ORG_LEVEL_G
,ORGID_R
,ORG_LEVEL_R
,ORGID_H
,ORG_LEVEL_H
,ORGID_AA
,ORG_LEVEL_AA
,ORG_LEVEL_AA_NAME
,ORG_LEVEL_AA_DESC
,ORG_ID_A
,ORG_LEVEL_A
,PPN_TM
,UPD_TM
,TDS_RGM_CODE
,HOP_HINT
,REMARK
,SPECIAL_AA
,ORG_GRAD
,D_CLUSTER
,D_HOP_HINT
,HOP_HINT_TH
,HOP_HINT_EN
,TDS_GMD
,ORGID_HH
,ORG_LEVEL_HH
,HD_LOADDATE
,PAR_KEY
,VC_PAR_KEY
,VC_SYN_DATE
)
SELECT ZONE_TYPE
,TEAM_CODE
,SCAB_CODE
,CCAATT
,PROVINCE_KEY
,PROVINCE_TH
,DISTRICT_TH
,SUB_DISTRICT_TH
,PROVINCE_ENG
,DISTRICT_EN
,SUB_DISTRICT_EN
,TDS_RGM
,TDS_PROVINCE
,TDS_SGMD
,ORGID_P
,ORG_LEVEL_P
,ORGID_G
,ORG_LEVEL_G
,ORGID_R
,ORG_LEVEL_R
,ORGID_H
,ORG_LEVEL_H
,ORGID_AA
,ORG_LEVEL_AA
,ORG_LEVEL_AA_NAME
,ORG_LEVEL_AA_DESC
,ORG_ID_A
,ORG_LEVEL_A
,PPN_TM
,UPD_TM
,TDS_RGM_CODE
,HOP_HINT
,REMARK
,SPECIAL_AA
,ORG_GRAD
,D_CLUSTER
,D_HOP_HINT
,HOP_HINT_TH
,HOP_HINT_EN
,TDS_GMD
,ORGID_HH
,ORG_LEVEL_HH
,HD_LOADDATE
,PAR_KEY
,VC_PAR_KEY
,VC_SYN_DATE
FROM EDWOACS.TRU_DIM_MOOC_AREA 
WHERE VC_PAR_KEY = '${DATA_DATE}'::DATE;