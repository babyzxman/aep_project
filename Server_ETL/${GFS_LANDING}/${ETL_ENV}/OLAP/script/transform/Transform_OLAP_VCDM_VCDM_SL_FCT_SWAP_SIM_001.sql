/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_SWAP_SIM_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_SWAP_SIM
#  Developer       :  Wattanachai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_FCT_SWAP_SIM
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Wattanachai P.           2025-05-21      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
<<<<<<< HEAD
SELECT DROP_PARTITIONS ('EDMACS.SL_FCT_SWAP_SIM', '${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE); 

=======
SELECT DROP_PARTITIONS ('EDMACS.SL_FCT_SWAP_SIM', ('${DATE_DATE}'::DATE), ('${DATE_DATE}'::DATE));
>>>>>>> pre_prod

 --STEP 2 INSERT DATA TO TABLE--
 INSERT INTO EDMACS.SL_FCT_SWAP_SIM (
ORDR_TM_KEY_DAY
, ORDR_ITEM_KEY
, ORDR_DT
, CMPLET_DT
, ORDR_STAT
, REF_RESRE_NBR
, PROD_KEY
, PROD_NBR
, PROD_TYP
, PROD_SUB_TYP
, SIM_NBR
, SIM_TYP
, IMSI
, IMEI
, ORDR_ID
, ORDR_NBR
, ORDR_CTGRY
, ORDR_TYP
, ORDR_DSCR
, ORDR_CHNL
, ORDR_PROCESS
, PROD_OFR_CD
, SL_CD
, PRTNR_CD
, DWH_SL_CD
, INS_WF_RUN_ID
, PPN_TM
, HD_LOADDATE
, PAR_KEY
, PROCESS_NAME
, VC_PAR_KEY
, VC_SYN_DATE
)
SELECT ORDR_TM_KEY_DAY
, ORDR_ITEM_KEY
, ORDR_DT
, CMPLET_DT
, ORDR_STAT
, REF_RESRE_NBR
, PROD_KEY
, PROD_NBR
, PROD_TYP
, PROD_SUB_TYP
, SIM_NBR
, SIM_TYP
, IMSI
, IMEI
, ORDR_ID
, ORDR_NBR
, ORDR_CTGRY
, ORDR_TYP
, ORDR_DSCR
, ORDR_CHNL
, ORDR_PROCESS
, PROD_OFR_CD
, SL_CD
, PRTNR_CD
, DWH_SL_CD
, INS_WF_RUN_ID
, PPN_TM
, HD_LOADDATE 
, PAR_KEY
, 'TRU_FCT_SWAP_SIM' AS PROCESS_NAME
, VC_PAR_KEY
,CURRENT_TIMESTAMP AS VC_SYN_DATE
FROM EDWOACS.TRU_FCT_SWAP_SIM
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE ;
