/*#######################################################################
#  Script               :  Transform_OLAP_FIN_FIN_MNTH_DTAC_RWRD_REV_PRP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  FIN_MNTH_DTAC_RWRD_REV_PRP
#  Team                 :  BI
#  Developer            :  Kosin Y.
#  SA                   :  Kosin Y.
#  Description          :  Monthly Dtac Reword
#  --------------------------------------------------------------------
#  Purpose              :  Monthly Dtac Reword
#  Target Table         :  DTPVTA.MNTH_DTAC_RWRD_REV_PRP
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kosin Y.            	 2020-03-11         	Initial Version
#  2.0       Tanasart T.             2020-11-15        		Add condition BUSINESS_DATE on table FCT_USG_DAIL
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_SUM_REV_USG_PPP_FIN_MDRRP;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_SUMM_REVN_FEE_PPP_FIN_MDRRP;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_SUMM_REVN_AMT_PPP_FIN_MDRRP;


CREATE TABLE ${DB_STAGE}.TEMP_SUM_REV_USG_PPP_FIN_MDRRP AS
(
	SELECT
		SUBR_ID 
	  , SUM(USG_REV) AS REV_USG_AMT
	FROM ${DB_AGG}.FCT_USG_DAIL
	WHERE DT BETWEEN DATE '${MONTH_FDATE}' and  DATE '${MONTH_LDATE}'
		AND BUSINESS_DATE BETWEEN DATE '${MONTH_FDATE}' and  DATE '${MONTH_LDATE}' +3
	    AND SUBR_TYPE = 'Prepaid'
	    AND INCMNG_OUTGNG_IND = 'Outgoing'
	    AND UPPER(TRIM(USG_TYPE)) IN ('DEFAULT RATE USAGE','EXCESS RATE USAGE')
	GROUP BY 1
);


CREATE TABLE ${DB_STAGE}.TEMP_SUMM_REVN_FEE_PPP_FIN_MDRRP AS
(
    SELECT 
        A.SBSCRPN_ID 
        ,SUM(ZEROIFNULL(CHRG_AMT)) AS REV_FEE_AMT 
    FROM ${DB_COMMON}.FINANCE_A_CHARGE_DAILY AS A 
    WHERE A.BUSINESS_DATE BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
        AND A.SUBR_TYPE  = 'Prepaid'
        AND A.USG_SRVC_TYPE_CD IN ('2001', '2002','3912','3910', '3914')
    GROUP BY 1  
    UNION ALL 
    SELECT 
        A.SBSCRPN_ID 
        ,SUM(ZEROIFNULL(ADJ_AMT)) AS REV_FEE_AMT 
    FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_DAILY AS A 
    WHERE A.BUSINESS_DATE BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
        AND A.SUBR_TYPE  = 'Prepaid'
        AND A.USG_SRVC_TYPE_CD IN ('3907')
    GROUP BY 1
    UNION ALL 
    SELECT 
        A.SBSCRPN_ID 
        ,SUM(ZEROIFNULL(A.TRNF_AMT)) + SUM(ZEROIFNULL(A.TRNF_FEE_AMT)) AS REV_FEE_AMT
    FROM ${DB_COMMON}.FINANCE_A_TRANSFER_DAILY AS A 
    WHERE A.BUSINESS_DATE BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
        AND A.SUBR_TYPE  = 'Prepaid'
        AND A.USG_SRVC_TYPE_CD IN ('3914')
        AND A.TRNF_TYPE_DESC = 'Outgoing Transfer'
    GROUP BY 1
    UNION ALL 
    SELECT 
        A.SBSCRPN_ID 
        ,SUM(ZEROIFNULL(A.RETURN_FEE_AMT)) AS REV_FEE_AMT
    FROM ${DB_COMMON}.FINANCE_A_RETURN_DAILY AS A 
    WHERE A.BUSINESS_DATE BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
        AND A.SUBR_TYPE  = 'Prepaid'
        AND A.USG_SRVC_TYPE_CD IN ('1650') 
    GROUP BY 1
    UNION ALL 
    SELECT 
        A.SBSCRPN_ID 
        ,SUM(ZEROIFNULL(A.RETURN_AMT)) AS REV_FEE_AMT
    FROM ${DB_COMMON}.FINANCE_A_RETURN_DAILY AS A 
    WHERE A.BUSINESS_DATE BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
        AND A.SUBR_TYPE  = 'Prepaid'
        AND A.USG_SRVC_TYPE_CD IN ('1601') 
    GROUP BY 1
);


CREATE TABLE ${DB_STAGE}.TEMP_SUMM_REVN_AMT_PPP_FIN_MDRRP AS
(
	SELECT
	    SUBR_ID
	    , SUM(REV_USG_AMT) AS REV_USG_AMT
	    , SUM(REV_FEE_AMT) AS REV_FEE_AMT
	FROM
	(
		SELECT 
		    SUBR_ID
		    , REV_USG_AMT
		    , CAST(0 AS DECIMAL(18,4)) AS REV_FEE_AMT 
		FROM ${DB_STAGE}.TEMP_SUM_REV_USG_PPP_FIN_MDRRP
		UNION ALL
		SELECT 
		    COALESCE(SL.SUBR_ID, VRF.SBSCRPN_ID) AS SUBR_ID
		    , CAST(0 AS DECIMAL(18,4)) AS REV_USG_AMT
		    , REV_FEE_AMT
		FROM ${DB_STAGE}.TEMP_SUMM_REVN_FEE_PPP_FIN_MDRRP AS VRF
		LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
		    ON VRF.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
	) TMP
	GROUP BY 1
);


SELECT DROP_PARTITIONS('${DB_AGG}.MNTH_DTAC_RWRD_REV_PRP','${MONTH_ID}','${MONTH_ID}','true');
SELECT PARTITION_TABLE('${DB_AGG}.MNTH_DTAC_RWRD_REV_PRP');


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	MNTH_ID
	,SUBR_ID 
	,REV_USG_AMT
	,REV_FEE_AMT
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
SELECT
	${MONTH_ID}                       AS MNTH_ID
	,SUBR_ID
	,REV_USG_AMT
	,REV_FEE_AMT
	,'${DATE_DATE} 00:00:00'::timestamp AS REC_START_DT
	,'9999-12-31 23:59:59'::timestamp   AS REC_END_DT
	,'0'                                AS REC_DELETED_FLAG
	,0                                  AS CTL_ID
	,'${PROCESS_NAME}'                  AS INS_PROC_NAME
	,'${EXECUTION_ID}'                  AS INS_TXF_BATCHID
	,NULL                               AS UPD_PROC_NAME
	,NULL                               AS UPD_TXF_BATCHID
	,DATE '${MONTH_LDATE}' 				AS BUSINESS_DATE
FROM ${DB_STAGE}.TEMP_SUMM_REVN_AMT_PPP_FIN_MDRRP;

