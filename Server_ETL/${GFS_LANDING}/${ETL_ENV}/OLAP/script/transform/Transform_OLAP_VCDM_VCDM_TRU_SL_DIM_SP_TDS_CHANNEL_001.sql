/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_TRU_DIM_SP_TDS_CHANNEL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_TRU_DIM_SP_TDS_CHANNEL
#  Developer       :  Nathawut K.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.TRU_SL_DIM_SP_TDS_CHANNEL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Nathawut K.           2024-11-01      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
TRUNCATE TABLE EDWACS.TRU_SL_DIM_SP_TDS_CHANNEL;

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.TRU_SL_DIM_SP_TDS_CHANNEL(
TDS_SP_CHANNEL_CODE
,PARTNER_TYPE
,TDS_SUB_CHANNEL_CODE
,TDS_SUB_CHANNEL
,TDS_CHANNEL
,GROUP_TDS_SPECIAL
,TDS_SPECIAL_CHANNEL
,FLAG_TARGET
,FLAG_SP_CHANNEL
,SALES_TYPE
,HD_LOADDATE
,T_GRP_SP_CH
,T_GRP_CH
,T_CH
,PAR_KEY
,VC_PAR_KEY
,VC_SYN_DATE
)
SELECT TDS_SP_CHANNEL_CODE
,PARTNER_TYPE
,TDS_SUB_CHANNEL_CODE
,TDS_SUB_CHANNEL
,TDS_CHANNEL
,GROUP_TDS_SPECIAL
,TDS_SPECIAL_CHANNEL
,FLAG_TARGET
,FLAG_SP_CHANNEL
,SALES_TYPE
,HD_LOADDATE
,T_GRP_SP_CH
,T_GRP_CH
,T_CH
,PAR_KEY
,VC_PAR_KEY
,VC_SYN_DATE
FROM EDWOACS.TRU_DIM_SP_TDS_CHANNEL	 
WHERE VC_PAR_KEY = '${DATA_DATE}'::DATE;