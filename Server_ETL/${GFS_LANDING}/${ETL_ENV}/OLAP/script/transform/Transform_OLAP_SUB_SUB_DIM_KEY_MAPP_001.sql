/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_KEY_MAPP_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_KEY_MAPP
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DIM_KEY_MAPP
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Nattawut K.	           29-10-2020	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--INSERT TABLE READY TO TARGET 
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( DAY_ID,
PARTY_ID,
ACCT_ID,
ACCS_METH_ID,
SBSCRPN_ID,
SBSCRPN_START_DT,
SBSCRPN_END_DT,
TELP_TYPE,
BUSINESS_DATE
)SELECT DAY_ID,
PARTY_ID,
ACCT_ID,
MSISDN AS ACCS_METH_ID,
SBSCRPN_ID,
SBSCRPN_START_DT,
SBSCRPN_END_DT,
ACCT_TYPE_NM AS TELP_TYPE,
'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_COMMON}.SUB_D_KEY_MAP_DAILY 
WHERE DAY_ID = '${DATE_DATE}';

