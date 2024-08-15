/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_LY_SNAP_AGG_REDEMPTION_DAY_001.sql
#  Project         :  FO-Analytics Datamart Consolidate
#  Process name    :  SUB_LY_SNAP_AGG_REDEMPTION_DAY
#  Team            :  
#  Developer       :  Win W.
#  SA              :  
#  Description     :  Daily Summary Key :: BUSINESS_DATE
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTA.LY_SNAP_AGG_REDEMPTION_DAY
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
#  1.0		Win W.           15-07-2024	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Daily summary => _LY_SNAP_AGG_REDEMPTION_DAY
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 (REDEMP_DT
, SUBR_ID
, MSISDN
, PROD_RSLT_VAL
, CMPGN_CAT
, SUB_CAT_DESC
, PRNTR_DESC
, PROJ_NAME
, GROUP_CATEGORY
, SUB_GROUP_CATEGORY
, DTAC_RWRD_SEGMENT
, CMPGN_ID
, CMPGN_NM
, ACCT_TYPE_NM
, SUM_OF_REDEMP_TIMES
, REDEEM_365D
, REDEEM_YTD
, REDEEM_30D
, REDEEM_MTD
, REDEEM_7D
, REDEEM_WTD
,REDEEM_365D_IND
,REDEEM_YTD_IND
,REDEEM_30D_IND
,REDEEM_MTD_IND
,REDEEM_7D_IND
,REDEEM_WTD_IND
, BUSINESS_DATE)



--WITH CMPGN_GRP AS 
--(SELECT * FROM
--(SELECT *, row_number() over(partition by CMPGN_CAT,SUB_CAT_DESC,PRNTR_DESC order by PRNTR_DESC) row_id FROM ${DB_AGG}.DTN_CMPGN_GRP ) A
--WHERE row_id = 1
--)



WITH prev_redemp as (

SELECT
REDEMP_DT
,SUBR_ID
,MSISDN
,PROD_RSLT_VAL
s,CMPGN_CAT
,SUB_CAT_DESC
,PRNTR_DESC
,PROJ_NAME
,GROUP_CATEGORY
,SUB_GROUP_CATEGORY
,DTAC_RWRD_SEGMENT
,CMPGN_ID
,CMPGN_NM
,ACCT_TYPE_NM
,SUM_OF_REDEMP_TIMES
,REDEEM_365D
,REDEEM_YTD
,REDEEM_30D
,REDEEM_MTD
,REDEEM_7D
,REDEEM_WTD
from ${DB_AGG}.SNAP_AGG_DTN_REDEMPTION_DAY
where BUSINESS_DATE = CAST(TO_CHAR( '${DATE_DATE}'::DATE - INTERVAL  '1' DAY,'YYYYMMDD') AS DATE)


)

,cur_redemp AS (

SELECT 
RE.REDEMP_DT
,RE.SUBR_ID
,RE.MSISDN
,RE.PROD_RSLT_VAL
,RE.CMPGN_CAT
,RE.SUB_CAT_DESC
,RE.PRNTR_DESC
,NULL AS PROJ_NAME  --CMP_GRP.PROJ_NAME --> temporary assign as NULL
,NULL AS GROUP_CATEGORY  --CMP_GRP.GROUP_CATEGORY --> temporary assign as NULL
,NULL AS SUB_GROUP_CATEGORY  --CMP_GRP.SUB_GROUP_CATEGORY --> temporary assign as NULL
,RE.DTAC_RWRD_SEGMENT
,RE.CMPGN_ID
,RE.CMPGN_NM
,RE.ACCT_TYPE_NM
,SUM(NTRN_SUCC) AS SUM_OF_REDEMP_TIMES

 FROM ${DB_AGG}.FCT_DTN_REDEEM RE

--LEFT JOIN CMPGN_GRP CMP_GRP
--ON RE.CMPGN_CAT = CMP_GRP.CMPGN_CAT
--AND RE.SUB_CAT_DESC = CMP_GRP.SUB_CAT_DESC
--AND RE.PRNTR_DESC =  CMP_GRP.PRNTR_DESC

WHERE BUSINESS_DATE = '${DATE_DATE}'::DATE 
AND RE.REDEMP_DT = CAST(TO_CHAR( '${DATE_DATE}'::DATE - INTERVAL  '1' DAY,'YYYYMMDD') AS DATE)
AND STAT = 'Success'


GROUP BY 
RE.REDEMP_DT
,RE.SUBR_ID
,RE.MSISDN
,RE.PROD_RSLT_VAL
,RE.CMPGN_CAT
,RE.SUB_CAT_DESC
,RE.PRNTR_DESC
,NULL AS PROJ_NAME  --CMP_GRP.PROJ_NAME --> temporary assign as NULL
,NULL AS GROUP_CATEGORY  --CMP_GRP.GROUP_CATEGORY --> temporary assign as NULL
,NULL AS SUB_GROUP_CATEGORY  --CMP_GRP.SUB_GROUP_CATEGORY --> temporary assign as NULL
,RE.DTAC_RWRD_SEGMENT
,RE.CMPGN_ID
,RE.CMPGN_NM
,RE.ACCT_TYPE_NM
)

,prev_except_cur_redemp AS (
    SELECT
 CAST(TO_CHAR( '${DATE_DATE}'::DATE - INTERVAL  '1' DAY,'YYYYMMDD') AS DATE)  AS REDEMP_DT
,SUBR_ID
,MSISDN
,PROD_RSLT_VAL
,CMPGN_CAT
,SUB_CAT_DESC
,PRNTR_DESC
,PROJ_NAME
,GROUP_CATEGORY
,SUB_GROUP_CATEGORY
,DTAC_RWRD_SEGMENT
,CMPGN_ID
,CMPGN_NM
,ACCT_TYPE_NM
,0 AS SUM_OF_REDEMP_TIMES


FROM (

    select 
    
    SUBR_ID
    ,MSISDN
    ,PROD_RSLT_VAL
    ,CMPGN_CAT
    ,SUB_CAT_DESC
    ,PRNTR_DESC
    ,PROJ_NAME
    ,GROUP_CATEGORY
    ,SUB_GROUP_CATEGORY
    ,DTAC_RWRD_SEGMENT
    ,CMPGN_ID
    ,CMPGN_NM
    ,ACCT_TYPE_NM
    
      from prev_redemp 
   EXCEPT 
    select
    
    SUBR_ID
    ,MSISDN
    ,PROD_RSLT_VAL
    ,CMPGN_CAT
    ,SUB_CAT_DESC
    ,PRNTR_DESC
    ,PROJ_NAME
    ,GROUP_CATEGORY
    ,SUB_GROUP_CATEGORY
    ,DTAC_RWRD_SEGMENT
    ,CMPGN_ID
    ,CMPGN_NM
    ,ACCT_TYPE_NM
    
   from cur_redemp 

) prev_ex_cur
)

,agg_redemp AS (
SELECT
cur.REDEMP_DT
,cur.SUBR_ID
,cur.MSISDN
,cur.PROD_RSLT_VAL
,cur.CMPGN_CAT
,cur.SUB_CAT_DESC
,cur.PRNTR_DESC
,cur.PROJ_NAME
,cur.GROUP_CATEGORY
,cur.SUB_GROUP_CATEGORY
,cur.DTAC_RWRD_SEGMENT
,cur.CMPGN_ID
,cur.CMPGN_NM
,cur.ACCT_TYPE_NM
--,cur.CNT_ID
,cur.SUM_OF_REDEMP_TIMES
,CASE WHEN PREV.SUBR_ID IS NULL THEN 
         CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|1'
         ELSE '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0'
         END
      ELSE CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
                   SUBSTR(prev.REDEEM_365D,3)||'|1'
                ELSE
                   SUBSTR(prev.REDEEM_365D,3)||'|0'
           END
  END AS REDEEM_365D
,CASE WHEN PREV.SUBR_ID IS NULL THEN 
         CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|1'
         ELSE '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0'
         END
      ELSE CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
                   CASE WHEN CAST(CONCAT(SUBSTR(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD'), 1, 4), '0101') AS INT) = CAST(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD') AS INT) THEN
                              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|1'
                        ELSE SUBSTR(prev.REDEEM_YTD,3)||'|1'
                   END
                ELSE
                   CASE WHEN CAST(CONCAT(SUBSTR(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD'), 1, 4), '0101') AS INT) = CAST(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD') AS INT) THEN
                              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0'
                        ELSE SUBSTR(prev.REDEEM_YTD,3)||'|0'
                   END
           END
  END AS REDEEM_YTD
,CASE WHEN PREV.SUBR_ID IS NULL THEN 
         CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|1'
         ELSE '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0'
         END
      ELSE CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
                   SUBSTR(prev.REDEEM_30D,3)||'|1'
                ELSE    
                   SUBSTR(prev.REDEEM_30D,3)||'|0'
           END
  END AS REDEEM_30D
,CASE WHEN PREV.SUBR_ID IS NULL THEN 
         CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|1'
         ELSE '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0'
         END
      ELSE CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
                   CASE WHEN CAST(CONCAT(SUBSTR(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD'), 1, 4), '0101') AS INT) = CAST(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD') AS INT) THEN
                              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|1'
                        ELSE SUBSTR(prev.REDEEM_MTD,3)||'|1'
                   END
                ELSE
                   CASE WHEN CAST(CONCAT(SUBSTR(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD'), 1, 4), '0101') AS INT) = CAST(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMMDD') AS INT) THEN
                              '0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0'
                        ELSE SUBSTR(prev.REDEEM_MTD,3)||'|0'
                   END
           END
  END AS REDEEM_MTD
,CASE WHEN PREV.SUBR_ID IS NULL THEN 
         CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
              '0|0|0|0|0|0|1'
         ELSE '0|0|0|0|0|0|0'
         END
      ELSE CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
                   SUBSTR(prev.REDEEM_7D,3)||'|1'
                ELSE
                   SUBSTR(prev.REDEEM_7D,3)||'|0'
           END
  END AS REDEEM_7D
,CASE WHEN PREV.SUBR_ID IS NULL THEN 
         CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
              '0|0|0|0|0|0|1'
         ELSE '0|0|0|0|0|0|0'
         END
      ELSE CASE WHEN CUR.SUM_OF_REDEMP_TIMES >= 1 THEN
                   CASE WHEN CAST(EXTRACT(DOW FROM '${DATE_DATE}'::DATE) AS INT) = 1 --Monday
                           THEN
                              '0|0|0|0|0|0|1'
                        ELSE SUBSTR(prev.REDEEM_WTD,3)||'|1'
                   END
                ELSE
                   CASE WHEN CAST(EXTRACT(DOW FROM '${DATE_DATE}'::DATE) AS INT) = 1 --Monday
                           THEN
                              '0|0|0|0|0|0|0'
                        ELSE SUBSTR(prev.REDEEM_WTD,3)||'|0'
                   END
           END
  END AS REDEEM_WTD


from 
( select * from cur_redemp 
  union all 
  select * from prev_except_cur_redemp
)  cur
left join prev_redemp prev
ON 
--coalesce(cur.REDEMP_DT,'1900-01-01'::DATE) = coalesce(prev.REDEMP_DT,'1900-01-01'::DATE)
 coalesce(cur.SUBR_ID,-1) = coalesce(prev.SUBR_ID,-1)
AND coalesce(cur.MSISDN,'na') = coalesce(prev.MSISDN,'na')
AND coalesce(cur.PROD_RSLT_VAL,'na') = coalesce(prev.PROD_RSLT_VAL,'na')
AND coalesce(cur.CMPGN_CAT,'na') = coalesce(prev.CMPGN_CAT,'na')
AND coalesce(cur.SUB_CAT_DESC,'na') = coalesce(prev.SUB_CAT_DESC,'na')
AND coalesce(cur.PRNTR_DESC,'na') = coalesce(prev.PRNTR_DESC,'na')
AND coalesce(cur.DTAC_RWRD_SEGMENT,'na') = coalesce(prev.DTAC_RWRD_SEGMENT,'na')
AND coalesce(cur.CMPGN_ID,-1) = coalesce(prev.CMPGN_ID,-1)
AND coalesce(cur.CMPGN_NM,'na') = coalesce(prev.CMPGN_NM,'na')
AND coalesce(cur.ACCT_TYPE_NM,'na') = coalesce(prev.ACCT_TYPE_NM,'na')


)


select 
REDEMP_DT
,SUBR_ID
,MSISDN
,PROD_RSLT_VAL
,CMPGN_CAT
,SUB_CAT_DESC
,PRNTR_DESC
,PROJ_NAME
,GROUP_CATEGORY
,SUB_GROUP_CATEGORY
,DTAC_RWRD_SEGMENT
,CMPGN_ID
,CMPGN_NM
,ACCT_TYPE_NM
,SUM_OF_REDEMP_TIMES
,REDEEM_365D
,REDEEM_YTD
,REDEEM_30D
,REDEEM_MTD
,REDEEM_7D
,REDEEM_WTD
,case when redeem_365d like '%1%' then 1 else 0 end redeem_365d_ind
,case when redeem_ytd like '%1%' then 1 else 0 end redeem_ytd_ind
,case when redeem_30d like '%1%' then 1 else 0 end redeem_30d_ind
,case when redeem_mtd like '%1%' then 1 else 0 end redeem_mtd_ind
,case when redeem_7d like '%1%' then 1 else 0 end redeem_7d_ind
,case when redeem_wtd like '%1%' then 1 else 0 end redeem_wtd_ind
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
from agg_redemp
;