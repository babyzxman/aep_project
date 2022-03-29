/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_USG_CONTNT_APP_MNTH_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_USG_CONTNT_APP_MNTH.sql
#  Team            :  BI
#  Developer       :  Wilai P.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.BS_USG_CONTNT_APP_MNTH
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
CREATE TABLE IF NOT EXISTS ${DB_AGG_MN}.BS_USG_CONTNT_APP_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    CONTNT_APP_CD varchar(255),
    CONTNT_APP_NM varchar(100),
    SUM_OF_ACTL_DUR numeric(18,4),
    SUM_OF_ACTL_VOL numeric(18,4),
    EDW_CONTNT_APP_CD int,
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

SELECT DROP_PARTITIONS ('${DB_AGG_MN}.BS_USG_CONTNT_APP_MNTH',${MONTH_ID},${MONTH_ID});

--STEP 2 INSERT DATA TO TABLE--

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 FULL_MNTH_FLG,
 CONTNT_APP_CD,
 CONTNT_APP_NM,
 SUM_OF_ACTL_DUR,
 SUM_OF_ACTL_VOL,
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
	 BSC.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,BSC.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	,BSC.KEY_MNTH AS KEY_MNTH
	,BSC.FULL_MNTH_FLG AS FULL_MNTH_FLG
	,FUD.CONTNT_APP_CD AS CONTNT_APP_CD
	,CA.CONTNT_APP_NM AS CONTNT_APP_NM
	,CAST(SUM(ZEROIFNULL(FUD.SUM_OF_ACTL_DUR)) AS DECIMAL(18,4)) AS SUM_OF_ACTL_DUR
	,CAST(SUM(ZEROIFNULL(FUD.SUM_OF_ACTL_VOL)) AS DECIMAL(18,4)) AS SUM_OF_ACTL_VOL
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
FROM ${DB_AGG_MN}.BS_CUST_MNTH  BSC
WHERE  BSC.KEY_MNTH = ${MONTH_ID}
) BSC
	INNER JOIN 
	(SELECT *
	   FROM ${DB_AGG}.FCT_USG_DAIL AS FUD
		WHERE FUD.DT::DATE BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE 
		AND FUD.BUSINESS_DATE::DATE BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE +3
       AND FUD.INCMNG_OUTGNG_IND = 'Outgoing'
      ) FUD
	   ON BSC.ROOT_SBSCRPN_ID = FUD.SUBR_ID
	INNER JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
		ON FUD.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
	INNER JOIN ${DB_AGG}.CONTNT_APP AS CA
		ON FUD.CONTNT_APP_CD = CA.CONTNT_APP_CD
		AND CA.CONTNT_APP_SRC_CD NOT IN (0, 1, 2, 9999)
WHERE   DCT.CALL_TYPE_GRP = 'DATA'
GROUP BY 1, 2, 3, 4, 5, 6;