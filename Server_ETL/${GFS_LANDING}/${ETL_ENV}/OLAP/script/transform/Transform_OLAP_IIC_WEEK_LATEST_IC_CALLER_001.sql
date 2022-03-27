/*-------------------------------------------------------------
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_IC_IC_DAIL_IC_LATEST_CALL_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load semantic table *DAIL_IC_LATEST_CALL* 
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#      ${DB_COMMON}    =  DTPHTC    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Owat            22-09-2020    Initial Version

########################################################################
-------------------------------------------------------------*/

DROP TABLE IF EXISTS  DTPHTT.TMP_WEEK_IC_CALLER ;

CREATE  TABLE DTPHTT.TMP_WEEK_IC_CALLER
	AS
	SELECT NAIU.ORIGNG_SRVC_NUM_VAL AS MSISDN
        ,
        CASE WHEN CO.NTWK_SRC_CD IN ('0001','0004','0042') THEN 'AIS'
                WHEN CO.NTWK_SRC_CD IN ('0041','0099','0048') THEN 'DTAC' /* 0041 = DTN(Domestic) 0099 = DTAC 0048= DTNFIXED*/
                WHEN CO.NTWK_SRC_CD IN ('0002','0012','0043') THEN 'TM'
                ELSE 'OTH' END AS OPTR_NM
        ,CASE WHEN CI.NTWK_SRC_CD IN ('0001','0004','0042') THEN 'AIS'
                WHEN CI.NTWK_SRC_CD IN ('0041','0099','0048') THEN 'DTAC' /* 0041 = DTN(Domestic) 0099 = DTAC 0048= DTNFIXED*/
                WHEN CI.NTWK_SRC_CD IN ('0002','0012','0043') THEN 'TM'
                ELSE 'OTH' END AS B_OPTR_NM
        ,MIN(NAIU.NTWK_ACTY_START_DTTM) AS FRST_CALL_DT
        ,MAX(NAIU.NTWK_ACTY_START_DTTM) AS LAST_CALL_DT
    FROM  ${DB_COMMON}.IC_USAGE_DAILY AS NAIU
    JOIN  DTPV2HTB.NTWK AS N
    ON    NAIU.TRNST_INTRCONN_NTWK_CD = N.NTWK_CD
    JOIN   DTPV2HTB.NTWK AS CO
    ON    NAIU.ORIGNG_OPTR_ID = CO.ntwk_cd
    JOIN  DTPV2HTB.NTWK CI
    ON    NAIU.TRMNG_OPTR_ID = CI.ntwk_cd
    LEFT JOIN dtpv2htb.EXCLUDE_IC_MSISDN EX
    ON EX.MSISDN =  NAIU.ORIGNG_SRVC_NUM_VAL
  WHERE      NAIU.NTWK_ACTY_START_DT >= date_sub('${DATE_DATE}' ,13)
    AND  NAIU.NTWK_ACTY_START_DT <= date_sub('${DATE_DATE}' ,7)
    AND   NAIU.SRVC_TYPE_CD = 0
    AND   NOT(N.NTWK_SRC_CD = '0041' AND NAIU.NTWK_ACTY_DIRCTN_CD = 1 AND NAIU.ACCT_ID IS NULL )
    AND   CO.NTWK_SRC_CD IN ('0001','0004','0042','0041','0099','0048','0002','0012','0043')
  AND   NAIU.ORIGNG_SRVC_NUM_VAL NOT LIKE  ('%*%')
  AND   NAIU.ORIGNG_SRVC_NUM_VAL NOT LIKE  ('%#%')
  AND EX.MSISDN IS NULL
  GROUP BY 1,2,3  ;
	
	

INSERT INTO DTPHTT.TMP_WEEK_IC_CALLER	
SELECT CAST(NAIU.trmntng_nmbr AS varchar(11)) AS MSISDN
      ,CASE WHEN CI.NTWK_SRC_CD IN ('0001','0004','0042') THEN 'AIS'
            WHEN CI.NTWK_SRC_CD IN ('0041','0099','0048') THEN 'DTAC' /* 0041 = DTN(Domestic) 0099 = DTAC 0048= DTNFIXED*/
            WHEN CI.NTWK_SRC_CD IN ('0002','0012','0043') THEN 'TM'
            ELSE 'OTH' END AS OPTR_NM
      ,CASE WHEN CO.NTWK_SRC_CD IN ('0001','0004','0042') THEN 'AIS'
            WHEN CO.NTWK_SRC_CD IN ('0041','0099','0048') THEN 'DTAC' /* 0041 = DTN(Domestic) 0099 = DTAC 0048= DTNFIXED*/
            WHEN CO.NTWK_SRC_CD IN ('0002','0012','0043') THEN 'TM'
            ELSE 'OTH' END AS B_OPTR_NM
      ,MIN(NAIU.NTWK_ACTY_START_DTTM) AS FRST_CALL_DT
      ,MAX(NAIU.NTWK_ACTY_START_DTTM) AS LAST_CALL_DT
FROM  ${DB_COMMON}.IC_USAGE_DAILY AS NAIU
JOIN  DTPV2HTB.NTWK AS N
ON    NAIU.TRNST_INTRCONN_NTWK_CD = N.NTWK_CD
JOIN   DTPV2HTB.NTWK AS CO
ON    NAIU.ORIGNG_OPTR_ID = CO.ntwk_cd
JOIN  DTPV2HTB.NTWK CI
ON    NAIU.TRMNG_OPTR_ID = CI.ntwk_cd
LEFT JOIN dtpv2htb.EXCLUDE_IC_MSISDN EX
ON EX.MSISDN =  NAIU.ORIGNG_SRVC_NUM_VAL
WHERE  NAIU.NTWK_ACTY_START_DT  >= date_sub('${DATE_DATE}' ,13)
AND   NAIU.NTWK_ACTY_START_DT  <= date_sub('${DATE_DATE}' ,7)
AND   NAIU.SRVC_TYPE_CD = 0
AND   NOT(N.NTWK_SRC_CD = '0041' AND NAIU.NTWK_ACTY_DIRCTN_CD = 1 AND NAIU.ACCT_ID IS NULL)
AND   CI.NTWK_SRC_CD IN ('0001','0004','0042','0041','0099','0048','0002','0012','0043')
AND   NAIU.trmntng_nmbr NOT LIKE  ('%*%')
AND   NAIU.trmntng_nmbr NOT LIKE  ('%#%')
AND EX.MSISDN IS NULL
GROUP BY 1,2,3 ;


--------------------------------------------
--------- STEP: Aggregate data ALL ---------
--------------------------------------------

DROP TABLE IF EXISTS DTPHTT.TMP_WEEK_LATEST_IC_CALLER_ALL ;

CREATE  TABLE DTPHTT.TMP_WEEK_LATEST_IC_CALLER_ALL AS 
SELECT MSISDN
      ,OPTR_NM
      ,MIN(FRST_CALL_DT) AS FIRST_ACTIVE_DT
      ,MAX(LAST_CALL_DT) AS LAST_ACTIVE_DT
FROM   DTPHTT.TMP_WEEK_IC_CALLER
GROUP BY 1,2 ;


---------------------------------------------
--------- STEP: Aggregate data DTAC ---------
---------------------------------------------

DROP TABLE IF EXISTS DTPHTT.TMP_WEEK_LATEST_IC_CALLER_DTAC ;

CREATE  TABLE DTPHTT.TMP_WEEK_LATEST_IC_CALLER_DTAC AS 
SELECT MSISDN
      ,OPTR_NM
      ,MIN(CASE WHEN B_OPTR_NM = 'AIS' THEN FRST_CALL_DT END) AS DTAC_AIS_FIRST_ACTIVE_DT
      ,MAX(CASE WHEN B_OPTR_NM = 'AIS' THEN LAST_CALL_DT END) AS DTAC_AIS_LAST_ACTIVE_DT
      ,MIN(CASE WHEN B_OPTR_NM = 'TM'  THEN FRST_CALL_DT END) AS DTAC_TM_FIRST_ACTIVE_DT
      ,MAX(CASE WHEN B_OPTR_NM = 'TM'  THEN LAST_CALL_DT END) AS DTAC_TM_LAST_ACTIVE_DT
FROM  DTPHTT.TMP_WEEK_IC_CALLER
WHERE OPTR_NM = 'DTAC'
GROUP BY 1,2 ;



TRUNCATE TABLE  ${DB_STAGE}.WEEK_LATEST_IC_CALLER  ;

INSERT INTO  ${DB_STAGE}.WEEK_LATEST_IC_CALLER  
SELECT A.MSISDN
      ,A.OPTR_NM AS OPTR
      ,A.FIRST_ACTIVE_DT
      ,A.LAST_ACTIVE_DT
      ,B.DTAC_AIS_FIRST_ACTIVE_DT
      ,B.DTAC_AIS_LAST_ACTIVE_DT
      ,B.DTAC_TM_FIRST_ACTIVE_DT
      ,B.DTAC_TM_LAST_ACTIVE_DT
FROM  DTPHTT.TMP_WEEK_LATEST_IC_CALLER_ALL AS A
INNER JOIN dtphtb.valid_mobile_no V
ON A.MSISDN = V.MSISDN
LEFT  JOIN DTPHTT.TMP_WEEK_LATEST_IC_CALLER_DTAC AS B
ON    A.MSISDN = B.MSISDN
AND   A.OPTR_NM = B.OPTR_NM ;


