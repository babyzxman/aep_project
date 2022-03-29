/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DAIL_SBSCRPN_ACCU.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DAIL_SBSCRPN_ACCU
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
#  1.0        Piyawan C.        03-02-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DELETE FROM ${DB_AGG}.DAIL_SBSCRPN_ACCU 
WHERE GREG_DT_DT = '${DATE_DATE}'::DATE ;

/* -------------------------------------------------------------
 --Insert/Update => DAIL_SBSCRPN_ACCU
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(   GREG_DT_DT
,OFFER_ID
,ACCT_CLASS_CD
,ACCT_TYPE_CD
,GEOG_AREA_ID
,BLPD_CD
,PROD_ID
,SBSCRPN_STAT_TYPE_CD
,NSUBR
,CO_TYPE_CD
,EDW_GEOG_AREA_ID
,EDW_PROD_ID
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
SELECT  '${DATE_DATE}'::DATE   AS GREG_DT_DT
    	,SSD.CURR_PKG_ID       AS OFFER_ID
    	,SSD.ACCT_CLASS_CD
    	,SSD.ACCT_TYPE_CD::int AS ACCT_TYPE_CD
    	,SSD.SWTCH_ON_AREA_ID  AS GEOG_AREA_ID
    	,CASE
    		WHEN	SSD.Acct_Type_cd::int = 0 THEN
    			(
    			CASE
    			WHEN	SSD.BLPD_CD  = '01' THEN 'DPROMPT 800'
    			WHEN	SSD.BLPD_CD  = '02' THEN 'DPROMPT 1800' 
    			END
    			)
    		ELSE
    			(
    			CASE
    			WHEN	SSD.BLPD_CD  = '01' THEN 'DTAC 800'
    			WHEN	SSD.BLPD_CD IN ('02','03', '04' ) THEN	'DTAC 1800' 
    			END
    			)
    		END	AS BLPD_CD
    	,SSD.CURR_PKG_CD                AS  PROD_ID   --- CS_SPKD_PCN.PACK_CODE
     	,SSD.SBSCRPN_STAT_CD            AS  SBSCRPN_STAT_TYPE_CD
     	,COUNT(DISTINCT SSD.SBSCRPN_ID) AS  NSUBR
     	,SSD.COMP_CD                    AS  CO_TYPE_CD
     	,NULL AS EDW_GEOG_AREA_ID
     	,NULL AS EDW_PROD_ID
        ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
        ,'9999-12-31 23:59:59' AS REC_END_DT
        ,0    AS REC_DELETED_FLAG
        ,0    AS CTL_ID
        ,NULL AS INS_PROC_NAME
        ,NULL AS INS_TXF_BATCHID
        ,NULL AS UPD_PROC_NAME
        ,NULL AS UPD_TXF_BATCHID
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM   ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY  SSD 
WHERE  SSD.DAY_ID::DATE  = '${DATE_DATE}'::DATE
AND    SSD.SBSCRPN_STAT_CD IN ('A','S')
GROUP BY 1,2,3,4,5,6,7,8,10,11,12  ;