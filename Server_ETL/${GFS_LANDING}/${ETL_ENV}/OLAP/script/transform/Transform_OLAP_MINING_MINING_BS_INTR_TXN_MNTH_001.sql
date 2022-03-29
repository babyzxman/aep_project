/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_INTR_TXN_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_INTR_TXN_MNTH.sql
#  Team            :  BI
#  Developer       :  Wilai P.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG_MN}.BS_INTR_TXN_MNTH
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
#  1.0       Wilai P.            2021-01-25      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.BS_INTR_TXN_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    IVR_CNT int,
    START_DATE date,
    END_DATE date,
    RECORD_DELETED_FLAG int,
    CTL_ID varchar(10),
    INS_PROCESS_NAME varchar(30),
    PROCESS_ID int,
    UPDATE_PROCESS_NAME varchar(30),
    UPDATE_PROCESS_ID int,
    START_TS timestamp(6),
    END_TS timestamp(6),
	BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)  SEGMENTED BY hash(ROOT_SBSCRPN_ID,KEY_MNTH) ALL NODES
PARTITION BY (KEY_MNTH);

--SELECT DROP_PARTITIONS ('${DB_COMMON}.BS_INTR_TXN_MNTH',${MONTH_ID},${MONTH_ID});
SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_INTR_TXN_MNTH',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 FULL_MNTH_FLG,
 IVR_CNT,
 BUSINESS_DATE,
 START_DATE,
 END_DATE,
 RECORD_DELETED_FLAG,
 CTL_ID,
 INS_PROCESS_NAME,
 PROCESS_ID,
 UPDATE_PROCESS_NAME,
 UPDATE_PROCESS_ID
)
SELECT
    ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,KEY_MNTH
    ,FULL_MNTH_FLG
    ,IVR_CNT
    ,'${MONTH_LDATE}' :: DATE AS BUSINESS_DATE
    ,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS START_DATE   
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS END_DATE
    ,0 AS RECORD_DELETED_FLAG
    ,0 AS CTL_ID     
    ,NULL AS INS_PROCESS_NAME
    ,NULL AS PROCESS_ID    
    ,NULL AS UPDATE_PROCESS_NAME
    ,NULL AS UPDATE_PROCESS_ID   
FROM
 (SELECT 
	BCM.ROOT_SBSCRPN_ID
	,SLO.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID_SLO
	,BCM.CURR_SBSCRPN_ID
	,SLO.MSISDN 
	,SLO.ACCT_ID
	,BCM.KEY_MNTH
	,BCM.FULL_MNTH_FLG
FROM DTPVTA_MN.BS_CUST_MNTH AS BCM
INNER JOIN DTPVTA.SBSCRPN_LOGIC AS SLO
ON BCM.ROOT_SBSCRPN_ID = SLO.SUBR_ID
WHERE BCM.KEY_MNTH = ${MONTH_ID}
AND ((BCM.PERIOD_START_DATE <= SLO.SBSCRPN_END_DT) 
AND (BCM.PERIOD_END_DATE >= SLO.SBSCRPN_START_DT))
) AS SUBR
INNER JOIN 
(SELECT ANI AS SUBR_NUMB,COUNT(DISTINCT CALL_ID) AS  IVR_CNT
FROM dtpvto.dwo_ivr_cdr_endivr
WHERE FILE_DATE  BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
--WHERE FILE_DATE BETWEEN '2021-03-01' AND '2021-03-31'
GROUP BY 1
) AS IVR
ON SUBR.MSISDN = SUBR_NUMB;