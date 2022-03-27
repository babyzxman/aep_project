/* #######################################################################
#  Script        :  Transform_OLAP_SCD2_SCD2_DWR_DEF_MAPP_CALL_ITEM_HIST_001.sql
#  Project       :  DTAC - AEP
#  Process name  :   
#  Team          :  BI
#  Developer     :  Puvadee I.
#  SA            :  Kosin Yodped
#  Description   :  SQL Script to load SCD2 supporting Finance
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load SCD2 table DWR_DEF_MAPP_CALL_ITEM_HIST
#  Target Table  :  DTPVTB.DWR_DEF_MAPP_CALL_ITEM_HIST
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.     2020-11-05         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
( 
	ITEM_TYPE
      	,ITEM_SUBTYPE
     	,ITEM_CATEGORY
      	,ITEM_SUBCATEGORY
      	,ITEM_M_TYPE
     	,ITEM_M_SUBTYPE
      	,ITEM_M_CATEGORY
	,ITEM_M_SUBCATEGORY
	,CNTC_TOPIC
	,CNTC_TOPIC_GRP
	,FILE_NAME
	,FILE_DATE
	,RCRD_STRT_DT
)
SELECT 
       	ITEM_TYPE
      	,ITEM_SUBTYPE
      	,ITEM_CATEGORY
      	,ITEM_SUBCATEGORY
      	,ITEM_M_TYPE
      	,ITEM_M_SUBTYPE
      	,ITEM_M_CATEGORY
	,ITEM_M_SUBCATEGORY
	,CNTC_TOPIC
	,CNTC_TOPIC_GRP
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE} 00:00:00'  AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_DEF_MAPP_CALL_ITEM
WHERE FILE_DATE = DATE'${NEXT_DATE_DATE}' ;
