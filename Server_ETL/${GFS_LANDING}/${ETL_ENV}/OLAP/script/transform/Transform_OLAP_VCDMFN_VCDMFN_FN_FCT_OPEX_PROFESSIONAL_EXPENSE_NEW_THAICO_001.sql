/*#######################################################################
#  Script          :  Transform_OLAP_VCDMFN_VCDMFN_FN_FCT_OPEX_PROFESSIONAL_EXPENSE_NEW_THAICO_001.sql
#  Project         :  Datamart Consolidation
#  Process name    :  VCDMFIN_FIN_FN_FCT_OPEX_PROFESSIONAL_EXPENSE_NEW_THAICO
#  Developer       :  Kanjana D.
#  --------------------------------------------------------------------
#  Purpose         :  AEP TO MART
#  Target Table    :  EDMFIN.FN_FCT_OPEX_PROFESSIONAL_EXPENSE_NEW_THAICO
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  EDMFIN
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_AGG_FIN}  =  DTPVTA_FIN
#      ${DB_STAGETMP} =  EDMTMP
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Kanjana D.		2025-04-01      	Create Version 1.0
#  ---------------------------------------------------------------------

########################################################################*/   
--1. swap partitions (EDMTMP.table_name , partitions1 EDMFIN.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 '${DB_STAGETMP}.FN_FCT_OPEX_PROFESSIONAL_EXPENSE_NEW_THAICO'
,TO_CHAR(ADD_MONTHS(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'),-2), 'YYYYMM')
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMM')
,'${DB_TRG}.FN_FCT_OPEX_PROFESSIONAL_EXPENSE_NEW_THAICO'
);

--2.truncate EDMTMP.table_name
TRUNCATE TABLE ${DB_STAGETMP}.FN_FCT_OPEX_PROFESSIONAL_EXPENSE_NEW_THAICO;
