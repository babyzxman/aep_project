/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PTRO_TRUE_CAMPAIGN_MASTER_001.sql
# Project               : PELATRO
# Area                  : SCD1
# Process Name          : SCD1_DWR_PTRO_TRUE_CAMPAIGN_MASTER
# Team                  : BI
# Developer             : Kanokwan R.
# SA                    : Maytavee Jeerasuk
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DIM_PTRO_TRUE_CAMPAIGN_MASTER
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_PTRO_TRUE_CAMPAIGN_MASTER
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          DTDVTT        =  ${DB_STAGE}
#          DTDVTO        =  ${DB_ODS}
#          DTDVTA        =  ${DB_AGG}
#          DTDVTC        =  ${DB_TRG}
#          DTDVTB        =  ${DB_BASE}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Kanokwan R.           2021-10-27         Initial Version
# --------------------------------------------------------------------
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DTDVTB.DWR_PTRO_CAMPAIGN_MASTER
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTDVTB.DWR_PTRO_CAMPAIGN_MASTER
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
  CAMPAIGN_ID     
 ,CAMPAIGN_NAME
 ,DESCRIPTION
 ,START_DATE
 ,END_DATE
 ,CAMPAIGN_OWNER
 ,CAMPAIGN_TYPE
 ,CMAPAIGN_TEMPLATE
 ,STATUS			
 ,FILE_NAME
 ,FILE_DATE
 ,BUSINESS_DATE
 
)
SELECT   CMPGN.CAMPAIGN_ID         AS CAMPAIGN_ID       
        ,CMPGN.CAMPAIGN_NAME       AS CAMPAIGN_NAME     
        ,CMPGN.DESCRIPTION         AS DESCRIPTION       
        ,CAST(CMPGN.START_DATE AS timestamp(6)) AS START_DATE        
        ,CAST(CMPGN.END_DATE AS timestamp(6))   AS END_DATE            
        ,CMPGN.CAMPAIGN_OWNER      AS CAMPAIGN_OWNER    
        ,CMPGN.CAMPAIGN_TYPE       AS CAMPAIGN_TYPE     
        ,CMPGN.CMAPAIGN_TEMPLATE   AS CMAPAIGN_TEMPLATE 
        ,CMPGN.STATUS              AS STATUS    		
        ,CMPGN.FILE_NAME           AS FILE_NAME 
        ,CMPGN.FILE_DATE           AS FILE_DATE
        ,'${DATE_DATE}'::DATE      AS BUSINESS_DATE		
		
FROM   ${DB_ODS}.DIM_PTRO_TRUE_CAMPAIGN_MASTER CMPGN
WHERE  CMPGN.FILE_DATE = '${DATE_DATE}'::DATE;
