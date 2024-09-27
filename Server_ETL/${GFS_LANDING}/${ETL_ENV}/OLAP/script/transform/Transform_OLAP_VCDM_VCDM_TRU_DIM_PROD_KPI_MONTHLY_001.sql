/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_TRU_DIM_PROD_KPI_MONTHLY.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_VCDM_TRU_DIM_PROD_KPI_MONTHLY
#  Developer       :  Siriwan P.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWOACS.TRU_DIM_PROD_KPI_SNAP_MTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWOACS
#      ${DB_COMMON}   =  EDWOACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Siriwan P.           2024-09-13      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('EDWOACS.TRU_DIM_PROD_KPI_SNAP_MTH','${MNTH_ID}'::,'${MNTH_ID}'::INT);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWOACS.TRU_DIM_PROD_KPI_SNAP_MTH(
	PROD_KEY ,
    PROD_ACTV_DT ,
    PROD_DEACT_DT ,
    SILENT_STAT_CHNG_DT ,
    LAST_ACTVTY_DT ,
    HD_LOADDATE ,
    COLL_DLNQ_TM_KEY_DAY ,
    COLL_STOP_DT ,
    ACTV_VOICE_OUT_IND_D ,
    ACTV_VOICE_IN_IND_D ,
    ACTV_SMS_OUT_IND_D ,
    ACTV_DATA_IND_D ,
    ACTV_CALLER_IND_D ,
    ACTV_CPA_IND_D ,
    ACTV_DOB_IND_D ,
    LAST_OUTG_ACTIVITY_DT ,
    MNTH_ID,
    VC_SYN_DATE
)
(
    SELECT 
PROD_KEY
,MAX(PROD_ACTV_DT) PROD_ACTV_DT
,MAX(PROD_DEACT_DT) PROD_DEACT_DT
,MAX(SILENT_STAT_CHNG_DT) SILENT_STAT_CHNG_DT
,MAX(LAST_ACTVTY_DT) LAST_ACTVTY_DT
,MAX(HD_LOADDATE) HD_LOADDATE
,MAX(COLL_DLNQ_TM_KEY_DAY) COLL_DLNQ_TM_KEY_DAY
,MAX(COLL_STOP_DT) COLL_STOP_DT
,MAX(ACTV_VOICE_OUT_IND_D) ACTV_VOICE_OUT_IND_D
,MAX(ACTV_VOICE_IN_IND_D) ACTV_VOICE_IN_IND_D
,MAX(ACTV_SMS_OUT_IND_D) ACTV_SMS_OUT_IND_D
,MAX(ACTV_DATA_IND_D) ACTV_DATA_IND_D
,MAX(ACTV_CALLER_IND_D)  ACTV_CALLER_IND_D
,MAX(ACTV_CPA_IND_D) ACTV_CPA_IND_D
,MAX(ACTV_DOB_IND_D) ACTV_DOB_IND_D
,MAX(LAST_OUTG_ACTIVITY_DT) LAST_OUTG_ACTIVITY_DT
,TO_NUMBER(TO_CHAR(VC_PAR_KEY,'YYYYMM')) AS MNTH_ID
,CURRENT_TIMESTAMP AS VC_SYN_DATE
FROM EDWOACS.TRU_DIM_PROD_KPI 
WHERE  TO_CHAR(VC_PAR_KEY,'YYYYMM') = TO_CHAR(ADD_MONTHS('${DATE_DATE}'::DATE ,-1), 'YYYYMM')
--AND PROD_KEY = 229505077
GROUP BY 
PROD_KEY
,TO_NUMBER(TO_CHAR(VC_PAR_KEY,'YYYYMM'))
)

