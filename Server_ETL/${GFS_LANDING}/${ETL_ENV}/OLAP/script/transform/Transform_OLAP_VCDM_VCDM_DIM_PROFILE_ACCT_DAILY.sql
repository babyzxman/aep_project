/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_DIM_PROFILE_ACCT_DAILY.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_DIM_PROFILE_ACCT_DAILY
#  Developer       :  Tanapat W.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.DIM_PROFILE_ACCT_SNAP_D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Tanapat.W           2024-06-13      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('${DB_TRG}.TZTEST_DIM_PROFILE_ACCT_SNAP_D','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.TZTEST_DIM_PROFILE_ACCT_SNAP_D(
CUST_ACCT_KEY,CUST_KEY,INV_CREATE_DT,TOT_INV_AMT,CVG_CD,PAY_OVERDUE
,SOURCE,DATA_DT,SNAP_DT)
(
----- TRUE -----------------

SELECT  /*+ PARALLEL(DA,24) */ 
DA.CUST_ACCT_KEY
,DA.CUST_KEY
,TO_DATE(TO_CHAR(INVC.INVC_CRT_DT,'YYYY-MM-DD'),'YYYY-MM-DD') INV_CREATE_DT
,INVC.TOT_INVC_AMT TOT_INV_AMT
,DA.CONVERGENCE_CD CVG_CD
,CAST(NULL AS INT ) AS PAY_OVERDUE
,'TRUE' AS SOURCE ,CURRENT_DATE-1 DATA_DT, CURRENT_TIMESTAMP SNAP_DT

FROM EDWACS.TRU_DIM_ACCT DA

LEFT JOIN (
SELECT *
FROM (
select 
 CUST_ACCT_KEY
,INVC_CRT_DT
,TOT_INVC_AMT
,ROW_NUMBER() OVER (PARTITION BY CUST_ACCT_KEY ORDER BY INVC_CRT_DT DESC ) row_num 
from (
SELECT   /*+ PARALLEL(INVC,24) */
 CUST_ACCT_KEY
,INVC_CRT_DT
,sum(TOT_INVC_AMT) TOT_INVC_AMT
FROM EDWACS.TRU_FCT_INVC INVC
where CUST_ACCT_KEY is not null
--and CUST_ACCT_KEY = 17272225
GROUP BY CUST_ACCT_KEY ,INVC_CRT_DT
)T ) t2
WHERE row_num =1
)INVC
ON DA.CUST_ACCT_KEY = INVC.CUST_ACCT_KEY

---------------------------------------------------------------------------
UNION ALL
---------------------------------------------------------------------------
----- DTAC -----------------

SELECT 
    CAST(NULL AS INT) AS CUST_ACCT_KEY
    ,CUST_KEY
    ,CAST(INV_CREATE_DT AS DATE)  INV_CREATE_DT
    ,CAST(TOT_INV_AMT AS INT) TOT_INV_AMT
    ,NULL AS CVG_CD
	,CAST(PAY_OVERDUE AS INT) PAY_OVERDUE
    ,'DTN' AS SOURCE ,CURRENT_DATE-1 DATA_DT, CURRENT_TIMESTAMP SNAP_DT	
FROM (
    SELECT  /*+ PARALLEL(SDPSD,24) */ 
        NULL AS CUST_ACCT_KEY
        ,SDPSD.ACCT_ID AS CUST_KEY
        --,INV.INV_DATE AS INV_CREATE_DT
        --,INV.INV_AMNT AS TOT_INV_AMT
		--,DATEDIFF('day', INV.INV_DUE_DATE, CURRENT_DATE) AS PAY_OVERDUE
		,NULL AS INV_CREATE_DT
		,NULL AS TOT_INV_AMT
		,NULL AS PAY_OVERDUE
       -- ,ROW_NUMBER() OVER (PARTITION BY SDPSD.ACCT_ID ORDER BY INV.INV_DATE DESC NULLS LAST) AS rn
    FROM EDWACS.DTN_SUB_D_PROFILE_SUBSCRIPTION_DAILY AS SDPSD
    --LEFT JOIN EDWACS.DTN_INV_INFO AS INV ON SDPSD.ACCT_ID = INV.ACCT_ID
    WHERE SDPSD.DAY_ID = TO_DATE('2024-04-02','YYYY-MM-DD')
    AND SDPSD.ACCT_ID IS NOT NULL
) AS subquery
--WHERE  rn = 1
)
