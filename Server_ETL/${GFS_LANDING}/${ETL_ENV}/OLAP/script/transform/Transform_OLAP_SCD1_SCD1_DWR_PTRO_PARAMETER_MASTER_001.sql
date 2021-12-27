/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PTRO_PARAMETER_MASTER_001.sql
# Project               : PELATRO
# Area                  : SCD1
# Process Name          : SCD1_DWR_PTRO_PARAMETER_MASTER
# Team                  : BI
# Developer             : Kanokwan R.
# SA                    : Maytavee Jeerasuk
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DIM_PTRO_PARAMETER_MASTER
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_PTRO_PARAMETER_MASTER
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
 --TRUNCATE => DTDVTB.DWR_PTRO_PARAMETER_MASTER
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTDVTB.DWR_PTRO_PARAMETER_MASTER
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
  REPORT_PARAM_ID			
 ,REPORT_PARAM_NAME
 ,FILE_NAME
 ,FILE_DATE
 ,BUSINESS_DATE
 
)
SELECT   PARA.REPORT_PARAM_ID AS REPORT_PARAM_ID
        ,PARA.REPORT_PARAM_NAME AS REPORT_PARAM_NAME
        ,PARA.FILE_NAME AS FILE_NAME 
        ,PARA.FILE_DATE AS FILE_DATE
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE		
		
FROM   ${DB_ODS}.DIM_PTRO_PARAMETER_MASTER PARA
WHERE  PARA.FILE_DATE = '${DATE_DATE}'::DATE;
