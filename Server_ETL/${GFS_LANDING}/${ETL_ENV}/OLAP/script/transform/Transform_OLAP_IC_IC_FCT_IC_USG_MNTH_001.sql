/*#######################################################################
#  Script                :  Transform_OLAP_IC_IC_FCT_IC_USG_001.sql
#  Project               :  DTAC - AEP
#  Process name                  :  -
#  Team                  :  BI
#  Developer             :  Anon Y.
#  SA                    :  Owat Sornprasom
#  Description           :  -
#  --------------------------------------------------------------------
#  Purpose             :  SQL Script to load T3
#  Target Table        :  DTPVTC.FCT_IC_USG_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0           Chutima K.            2020-09-28         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
-------------------------------------------------------------*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_VOL_FCT_IC_USG_MNTH;
CREATE TABLE ${DB_STAGE}.TEMP_VOL_FCT_IC_USG_MNTH AS
SELECT SUBR_ID
      ,SUBR_TYPE
      ,INCMNG_OUTGNG_IND
      ,PEAK_OFF_PEAK_PERIOD
      ,AIRTM_TYPE_CD
      ,OFFER_ID
      ,ORIGNG_OPTR_ID
      ,ORIGNG_OPTR_NM
      ,TRMNG_OPTR_ID
      ,TRMNG_OPTR_NM
      ,POI_OPTR_ID
      ,POI_OPTR_NM
      ,IC_COST_TYPE
      ,COMP_CD
      ,COMP_SHRT_NM
      ,SUM(NO_OF_EVENTS)      AS NO_OF_EVENTS
      ,SUM(SUM_OF_IC_COST)    AS SUM_OF_IC_COST
      ,SUM(SUM_OF_ACTL_DUR)   AS SUM_OF_ACTL_DUR
      ,SUM(SUM_OF_MOU)        AS SUM_OF_MOU
      ,SUM(SUM_OF_ACTL_VOL)   AS SUM_OF_ACTL_VOL
FROM  ${DB_TRG}.FCT_IC_USG
where DT BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE
GROUP BY SUBR_ID,SUBR_TYPE,INCMNG_OUTGNG_IND,PEAK_OFF_PEAK_PERIOD,AIRTM_TYPE_CD,OFFER_ID,ORIGNG_OPTR_ID,ORIGNG_OPTR_NM,TRMNG_OPTR_ID,TRMNG_OPTR_NM,POI_OPTR_ID,POI_OPTR_NM,IC_COST_TYPE,COMP_CD,COMP_SHRT_NM;

--INSERT INTO DTPVTC.FCT_IC_USG_MNTH
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT CAST('${MONTH_LDATE}' AS TIMESTAMP) AS DT
      ,SUBR_ID
      ,SUBR_TYPE
      ,INCMNG_OUTGNG_IND
      ,PEAK_OFF_PEAK_PERIOD
      ,AIRTM_TYPE_CD
      ,OFFER_ID
      ,ORIGNG_OPTR_ID
      ,ORIGNG_OPTR_NM
      ,TRMNG_OPTR_ID
      ,TRMNG_OPTR_NM
      ,POI_OPTR_ID
      ,POI_OPTR_NM
      ,IC_COST_TYPE
      ,COMP_CD
      ,COMP_SHRT_NM
      ,NO_OF_EVENTS
      ,SUM_OF_IC_COST
      ,SUM_OF_ACTL_DUR
      ,SUM_OF_MOU
      ,SUM_OF_ACTL_VOL
      ,NULL AS  EDW_ORIGNG_OPTR_ID 
      ,NULL AS EDW_TRMNG_OPTR_ID
      ,NULL AS EDW_POI_OPTR_ID  
      ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,0 AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
	  ,'${MONTH_LDATE}'::DATE AS BUSINESS_DATE

FROM ${DB_STAGE}.TEMP_VOL_FCT_IC_USG_MNTH;

--DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_VOL_FCT_IC_USG_MNTH;

