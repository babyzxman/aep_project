/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_USG_IDD_INCM_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_USG_IDD_INCM_MNTH.sql
#  Team            :  BI
#  Developer       :  Wilai P.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG_MN}.BS_USG_IDD_INCM_MNTH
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
#  2.0       Tanasart T.         2021-11-15      Add condition BUSINESS_DATE on table FCT_USG_DAIL
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG_MN}.BS_USG_IDD_INCM_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    IDD_INCM_VC_CNT int,
    IDD_INCM_MMS_CNT int,
    IDD_INCM_SMS_CNT int,
    IDD_INCM_VC_ACTL_DUR numeric(18,4),
    IDD_INCM_VC_MOU numeric(18,4),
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
) SEGMENTED BY hash(KEY_MNTH,ROOT_SBSCRPN_ID) ALL NODES 
PARTITION BY (KEY_MNTH);

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_USG_IDD_INCM_MNTH',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 FULL_MNTH_FLG,
 IDD_INCM_VC_CNT,
 IDD_INCM_MMS_CNT,
 IDD_INCM_SMS_CNT,
 IDD_INCM_VC_ACTL_DUR,
 IDD_INCM_VC_MOU,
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
	 BCM.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,BCM.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	,BCM.KEY_MNTH AS KEY_MNTH
	,BCM.FULL_MNTH_FLG AS FULL_MNTH_FLG
	,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice' THEN (COALESCE(FUD.NO_OF_EVENTS, 0)) ELSE 0 END) AS IDD_INCM_VC_CNT
	,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' THEN (COALESCE(FUD.NO_OF_EVENTS, 0)) ELSE 0 END) AS IDD_INCM_MMS_CNT
	,SUM(CASE WHEN (DCT.CALL_TYPE_GRP = 'SMS') OR (DCT.CALL_TYPE_GRP = 'N/A') THEN (COALESCE(FUD.NO_OF_EVENTS, 0)) ELSE 0 END) AS IDD_INCM_SMS_CNT
	,CAST(SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice' THEN (COALESCE(FUD.SUM_OF_ACTL_DUR, 0)) ELSE 0 END) AS DECIMAL(18,4)) AS IDD_INCM_VC_ACTL_DUR
	,CAST(SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice' THEN (COALESCE(FUD.SUM_OF_MOU, 0)) ELSE 0 END) AS DECIMAL(18,4)) AS IDD_INCM_VC_MOU
	,'2021-01-31' :: DATE AS BUSINESS_DATE
    ,CAST('2021-01-31' || ' 00:00:00' AS TIMESTAMP(6)) AS START_DATE   
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS END_DATE
    ,0 AS RECORD_DELETED_FLAG
    ,0 AS CTL_ID     
    ,NULL AS INS_PROCESS_NAME
    ,NULL AS PROCESS_ID    
    ,NULL AS UPDATE_PROCESS_NAME
    ,NULL AS UPDATE_PROCESS_ID   
FROM 
(
SELECT *
FROM ${DB_AGG_MN}.BS_CUST_MNTH  BCM
WHERE  BCM.KEY_MNTH = ${MONTH_ID}
) BCM
	INNER JOIN 
	(SELECT *
	   FROM ${DB_AGG}.FCT_USG_DAIL AS FUD
		WHERE FUD.DT::DATE BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE 
		AND FUD.BUSINESS_DATE::DATE BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE +3
       AND FUD.INCMNG_OUTGNG_IND = 'Incoming'
      ) FUD
	   ON BCM.ROOT_SBSCRPN_ID = FUD.SUBR_ID
	INNER JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
		ON FUD.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
	INNER JOIN ${DB_AGG}.DIM_OPTR_NTWK AS DON
		ON COALESCE(FUD.OPR_ID,'-1') = DON.OPTR_ID
WHERE   DON.NTWK_ROLE_TYPE = 'International Roaming'
GROUP BY 1, 2, 3, 4;