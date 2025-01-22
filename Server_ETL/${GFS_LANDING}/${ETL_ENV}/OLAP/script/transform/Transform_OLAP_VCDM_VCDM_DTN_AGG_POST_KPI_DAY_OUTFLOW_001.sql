/*#######################################################################
#  Project       :  Postpaod Revenue -1
#  Script        :  Transform_OLAP_VCDM_VCDM_DTN_AGG_POST_KPI_DAY_OUTFLOW_001.sql
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  EDWOACS.DTN_AGG_POST_KPI_DAY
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
#  Version   Changed By              Date              Descriptions
#  ---------------------------------------------------------------------
#  1.0       Ratthanan B.            2025-01-21         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

SELECT SWAP_PARTITIONS_BETWEEN_TABLES(

  'EDMTMP.DTN_AGG_POST_KPI_DAY_OUTFLOW',

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),4),

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),4),

'EDWOACS.DTN_AGG_POST_KPI_DAY' );
 

