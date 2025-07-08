/*#######################################################################
#  Script          :  Transform_OLAP_VCDMPF_VCDMPF_DIM_PKG_SPLMNTRY_STG02_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VDCM_PF_DIM_PKG_SPLMNTRY
#  Team            :  BI
#  Developer       :  Naruebej H.
#  SA              :  -
#  Description     :  -
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily 
#  Target Table    :  EDMACS.DIM_PKG_SPLMNTRY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  EDWTMP
#      ${DB_ODS}      =  EDWOACS
#      ${DB_AGG}      =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Naruebej H.	       2025-06-18	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/


UPDATE /*+DIRECT*/ ${DB_AGG}.DIM_PKG_SPLMNTRY SPKD_PCN  
 SET CYCLE_START_DTTM= SUSP.CURCYCLESTARTTIME 
     ,CYCLE_END_DTTM = SUSP.CURCYCLEENDTIME  
     ,SUSPEND_FLAG = SUSP.SUSPEND_FLAG
     ,SUSPEND_DT = SUSP.SUSPENDDATE  
     ,UNSUSPEND_DT = SUSP.UNSUSPENDDATE
     ,EXPR_FLAG = SUSP.EXPR_FLAG
     ,TRMTN_CHNL_CD = SUSP.USER_CHNL
from ${DB_STAGE}.DTN_DIM_PKG_SPLMNTRY_DEL  AS SUSP  
where SPKD_PCN.SEQN = SUSP.SEQN
AND SPKD_PCN.SBSCRPN_ID = SUSP.SBSCRPN_ID
AND   SPKD_PCN.PKG_START_DT = SUSP.PKG_START_DT
AND   SPKD_PCN.PKG_CD = SUSP.PKG_CD;
