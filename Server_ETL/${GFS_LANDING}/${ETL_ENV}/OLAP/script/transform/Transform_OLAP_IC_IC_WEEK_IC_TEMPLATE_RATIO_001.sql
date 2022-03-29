/*#######################################################################
# 
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_IC_WEEK_IC_TEMPLATE_RATIO_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 

#  Target Table   :  DTPVTC.WEEK_IC_TEMPLATE_RATIO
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
#  1.0        Chutima K.               14-10-2020       Initial Version
#  ---------------------------------------------------------------------

########################################################################*/
----------------------------------------------------------------------------------------------------

DELETE FROM ${DB_TRG}.WEEK_IC_TEMPLATE_RATIO
WHERE WEEK_ID = (SELECT (GEOG.GREG_WK_ID - 1) 
				 FROM ${DB_AGG}.GEOG_CLDR GEOG
                 WHERE GEOG.GREG_DT_DT = DATE'${DATE_DATE}' + 1) ;

-- INSERT DATA TO USER TABLE
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
         WEEK_ID
        ,DTAC_NSUBR
        ,DTAC_AIS_NSUBR
        ,DTAC_TMV_NSUBR
        ,AIS_RATIO
        ,TMV_RATIO
        ,AIS_GA_RATIO
        ,TMV_GA_RATIO
        ,REC_START_DT
        ,REC_END_DT
        ,REC_DELETED_FLAG
        ,CTL_ID
        ,INS_PROC_NAME
        ,INS_TXF_BATCHID
        ,UPD_PROC_NAME
        ,UPD_TXF_BATCHID
		,BUSINESS_DATE
)
SELECT T1.WEEK_ID
      ,T1.DTAC_NSUBR
      ,T1.DTAC_AIS_NSUBR
      ,T1.DTAC_TMV_NSUBR
      ,NULLIFZERO(T1.DTAC_NSUBR/T1.DTAC_AIS_NSUBR) AS AIS_RATIO
      ,NULLIFZERO(T1.DTAC_NSUBR/T1.DTAC_TMV_NSUBR) AS TMV_RATIO
      ,NULLIFZERO(T1.DTAC_GA_NSUBR/T1.DTAC_AIS_GA_NSUBR) AS AIS_GA_RATIO
      ,NULLIFZERO(T1.DTAC_GA_NSUBR/T1.DTAC_TM_GA_NSUBR) AS TMV_GA_RATIO
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,0 AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
	  ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 

FROM  (SELECT WEEK_ID
             ,SUM(CAST(DTAC_NSUBR AS DECIMAL(16,8))) AS DTAC_NSUBR
             ,SUM(CAST(DTAC_AIS_NSUBR AS DECIMAL(16,8))) AS DTAC_AIS_NSUBR
             ,SUM(CAST(DTAC_TMV_NSUBR AS DECIMAL(16,8))) AS DTAC_TMV_NSUBR
             ,SUM(CAST(CASE WHEN GA_FLAG = 'Y' THEN DTAC_NSUBR END AS DECIMAL(16,8))) AS DTAC_GA_NSUBR
             ,SUM(CAST(CASE WHEN GA_FLAG = 'Y' THEN DTAC_AIS_GA_NSUBR END AS DECIMAL(16,8))) AS DTAC_AIS_GA_NSUBR
             ,SUM(CAST(CASE WHEN GA_FLAG = 'Y' THEN DTAC_TM_GA_NSUBR END AS DECIMAL(16,8))) AS DTAC_TM_GA_NSUBR
       FROM  ${DB_TRG}.WEEK_IC_CALLER_PROVNC
       WHERE PROVNC_NM NOT IN ('UNKNOWN','NATIONWIDE')
       GROUP BY 1
      ) T1
;

