/*#######################################################################
#  Script          :  Transform_OLAP_DASH_DASH_MNTH_PERF_PO_GA_SURVIVAL.sql
#  Project         :  DTAC - AEP
#  Process name    :  DASH_MNTH_PERF_PO_GA_SURVIVAL
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_DASH.MNTH_PERF_PO_GA_SURVIVAL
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
#  1.0	     Kanokwan R.        22-12-2021        Initial Version
#  2.0	     Kanokwan R.        03-02-2022        Add column MERGE_USER_TYPE,NSUBR
########################################################################*/

DELETE FROM DTPVTA_DASH.MNTH_PERF_PO_GA_SURVIVAL
WHERE SWON_MNTH_ID BETWEEN CAST(TO_CHAR(ADD_MONTHS(DATE '${DATE_DATE}',-11) ,'YYYYMM') AS INT) 
AND CAST(TO_CHAR(DATE '${DATE_DATE}','YYYYMM') AS INT) ;

-- SELECT DROP_PARTITIONS('${DB_AGG_DASH}.MNTH_PERF_PO_GA_SURVIVAL',CAST(TO_CHAR(ADD_MONTHS(DATE '${DATE_DATE}',-11) ,'YYYYMM') AS INT),CAST(TO_CHAR(DATE '${DATE_DATE}','YYYYMM') AS INT),'true');

/*---------------------------------------------------*/
--     DELETE & INSERT TARGET TABLE
/*---------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  SWON_MNTH_ID
 ,ACCT_CLASS_NM
 ,SWON_TYPE
 ,DEVICE_BUNDLE_FLG
 ,NICE_NUMBER_FLG
 ,CURR_PKG_FEE_BAND
 ,MERGE_USER_TYPE
 ,NSUBR
 ,M01_ACTV_SUBR_FLG
 ,M02_ACTV_SUBR_FLG
 ,M03_ACTV_SUBR_FLG
 ,M04_ACTV_SUBR_FLG
 ,M05_ACTV_SUBR_FLG
 ,M06_ACTV_SUBR_FLG
 ,M07_ACTV_SUBR_FLG
 ,M08_ACTV_SUBR_FLG
 ,M09_ACTV_SUBR_FLG
 ,M10_ACTV_SUBR_FLG
 ,M11_ACTV_SUBR_FLG
 ,M12_ACTV_SUBR_FLG
 ,M01_REVN
 ,M02_REVN
 ,M03_REVN
 ,M04_REVN
 ,M05_REVN
 ,M06_REVN
 ,M07_REVN
 ,M08_REVN
 ,M09_REVN
 ,M10_REVN
 ,M11_REVN
 ,M12_REVN
 ,BUSINESS_DATE
 ,EXECUTION_ID 
 ,PROCESS_NAME 
 ,DW_LAST_UPDATE_TIME
)
SELECT GA.MNTH_ID AS SWON_MNTH_ID
      ,GA.ACCT_CLASS_NM_OPEN AS ACCT_CLASS_NM
      ,GA.SWTCH_ON_TYPE AS SWON_TYPE
      ,GA.DEVICE_BUNDLE_FLG
      ,GA.NICE_NUMBER_FLG
      ,GA.CURR_PKG_FEE_BAND 
      ,CASE WHEN GA.DEVICE_BUNDLE_FLG = 'Y' THEN CASE WHEN GA.IDCARD_USER_TYPE LIKE '02) Existing%' THEN '02) Existing Customer' ELSE '01) New Customer' END 
       	 ELSE 
       	    CASE WHEN GA.ACTV_PREV_USER_TYPE LIKE '02) Existing%' AND GA.ACTV_PREV_SBSCRPN_ID IS NOT NULL AND GA.USER_TYPE LIKE '02) Existing Customer' 
       		          AND GA.PREV_SWON_MNTH_ID BETWEEN CAST(TO_CHAR(ADD_MONTHS(GA.DAY_ID - EXTRACT(DAY FROM GA.DAY_ID) + 1, -6),'YYYYMM')AS INT) 
       			      AND  CAST(TO_CHAR(ADD_MONTHS(GA.DAY_ID - EXTRACT(DAY FROM GA.DAY_ID) + 1, +0),'YYYYMM')AS INT) THEN '02) Existing Customer - Last GA 6 Month'
       		     WHEN GA.ACTV_PREV_USER_TYPE LIKE '02) Existing%' AND GA.ACTV_PREV_SBSCRPN_ID IS NOT NULL 
       			      AND GA.USER_TYPE LIKE '02) Existing Customer' 
       			      AND GA.ACTV_PREV_SUBR_STATUS IN ('C', 'O') THEN '02) Existing Customer - Churn'
       		     WHEN GA.ACTV_PREV_USER_TYPE LIKE '02) Existing%' 
       			      AND ACTV_PREV_SBSCRPN_ID IS NOT NULL THEN '02) Existing Customer - Still be active' 
       		     WHEN GA.ACTV_PREV_USER_TYPE LIKE '02) Existing%' THEN '01) New Customer'
       		     WHEN GA.USER_TYPE LIKE '03) Sale Pre-Act' THEN '03) Sale Pre-Act'
       		     ELSE '01) New Customer'
       		END
       END AS MERGE_USER_TYPE
	  ,SUM(1) AS NSUBR
      ,SUM(SV.M01_ACTV_SUBR_FLG ) AS M01_ACTV_SUBR_FLG       
      ,SUM(SV.M02_ACTV_SUBR_FLG ) AS M02_ACTV_SUBR_FLG       
      ,SUM(SV.M03_ACTV_SUBR_FLG ) AS M03_ACTV_SUBR_FLG       
      ,SUM(SV.M04_ACTV_SUBR_FLG ) AS M04_ACTV_SUBR_FLG       
      ,SUM(SV.M05_ACTV_SUBR_FLG ) AS M05_ACTV_SUBR_FLG       
      ,SUM(SV.M06_ACTV_SUBR_FLG ) AS M06_ACTV_SUBR_FLG       
      ,SUM(SV.M07_ACTV_SUBR_FLG ) AS M07_ACTV_SUBR_FLG       
      ,SUM(SV.M08_ACTV_SUBR_FLG ) AS M08_ACTV_SUBR_FLG       
      ,SUM(SV.M09_ACTV_SUBR_FLG ) AS M09_ACTV_SUBR_FLG       
      ,SUM(SV.M10_ACTV_SUBR_FLG ) AS M10_ACTV_SUBR_FLG       
      ,SUM(SV.M11_ACTV_SUBR_FLG ) AS M11_ACTV_SUBR_FLG       
      ,SUM(SV.M12_ACTV_SUBR_FLG ) AS M12_ACTV_SUBR_FLG       
      ,SUM(CASE WHEN SV.M01_ACTV_SUBR_FLG = 1 THEN M01_REVN END) AS M01_REVN                
      ,SUM(CASE WHEN SV.M02_ACTV_SUBR_FLG = 1 THEN M02_REVN END) AS M02_REVN                
      ,SUM(CASE WHEN SV.M03_ACTV_SUBR_FLG = 1 THEN M03_REVN END) AS M03_REVN                
      ,SUM(CASE WHEN SV.M04_ACTV_SUBR_FLG = 1 THEN M04_REVN END) AS M04_REVN                
      ,SUM(CASE WHEN SV.M05_ACTV_SUBR_FLG = 1 THEN M05_REVN END) AS M05_REVN                
      ,SUM(CASE WHEN SV.M06_ACTV_SUBR_FLG = 1 THEN M06_REVN END) AS M06_REVN                
      ,SUM(CASE WHEN SV.M07_ACTV_SUBR_FLG = 1 THEN M07_REVN END) AS M07_REVN                
      ,SUM(CASE WHEN SV.M08_ACTV_SUBR_FLG = 1 THEN M08_REVN END) AS M08_REVN                
      ,SUM(CASE WHEN SV.M09_ACTV_SUBR_FLG = 1 THEN M09_REVN END) AS M09_REVN                
      ,SUM(CASE WHEN SV.M10_ACTV_SUBR_FLG = 1 THEN M10_REVN END) AS M10_REVN                
      ,SUM(CASE WHEN SV.M11_ACTV_SUBR_FLG = 1 THEN M11_REVN END) AS M11_REVN                
      ,SUM(CASE WHEN SV.M12_ACTV_SUBR_FLG = 1 THEN M12_REVN END) AS M12_REVN 	  	  
      ,DATE'${DATE_DATE}' AS BUSINESS_DATE
      ,'${EXECUTION_ID}'::int  AS EXECUTION_ID
      ,'${PROCESS_NAME}'  AS PROCESS_NAME
      ,CURRENT_TIMESTAMP  AS DW_LAST_UPDATE_TIME  

FROM ${DB_COMMON}.DAIL_SALE_GA_PO GA
 
INNER JOIN ${DB_AGG}.DAIL_GA_PO_SURVIVAL SV 
ON  GA.SBSCRPN_ID = SV.SBSCRPN_ID
AND GA.DAY_ID = SV.DAY_ID

WHERE GA.MNTH_ID BETWEEN CAST(TO_CHAR(ADD_MONTHS(DATE '${DATE_DATE}',-11) ,'YYYYMM') AS INT)
AND   CAST(TO_CHAR(DATE '${DATE_DATE}','YYYYMM') AS INT) 
GROUP BY 1, 2, 3, 4, 5, 6, 7
;
