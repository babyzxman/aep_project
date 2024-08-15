/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_LY_FCT_EARN_TRN_001.sql
#  Project         :  FO-Analytics Datamart Consolidate
#  Process name    :  SUB_LY_FCT_EARN_TRN
#  Team            :  
#  Developer       :  Win W.
#  SA              :  
#  Description     :  Daily Summary Key :: BUSINESS_DATE
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTA.LY_FCT_EARN_TRN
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
#  1.0		Win W.           08-07-2024	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Daily summary => LY_FCT_EARN_TRN
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (

SELECT 
"TIMESTAMP" AS TRN_DT
,USERID AS USER_ID
,DTACID AS DTN_ID
,TELTYPE AS TEL_TYPE
,COINS AS COINS
,CAMPAIGNID AS CMPGN_ID
,SUBTYPE AS SUB_TYPE
,TYPE_DESC AS TYPE_DESC
,TYPE AS TYPE
,CAMPAIGNNAME AS CMPGN_NM
,STARTDATE AS START_DT
,END_DATE AS END_DT
,OWNERTYPE AS OWN_TYPE
,SUBCATEGORYNAME AS SUB_CTGRY_NM
,PARTNERNAME AS PARTNER_NM
,CUST_NUMB AS CUST_NBR
,SUBR_NUMB AS SUBS_NBR
,SBSCRPN_ID AS SUBS_ID
,SUBSCRIBER_TYPE AS SUBS_TYPE
,SIM_TYPE AS SIM_TYPE
,PREFER_LANG AS PREFER_LANG
, '${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_AGG}.REWARD_COIN_TRANS
where TYPE = 'Earn'
and CAST(TIMESTAMP AS DATE) BETWEEN '${DATE_DATE}'::DATE -7 AND '${DATE_DATE}'::DATE -1 
order by 1
)