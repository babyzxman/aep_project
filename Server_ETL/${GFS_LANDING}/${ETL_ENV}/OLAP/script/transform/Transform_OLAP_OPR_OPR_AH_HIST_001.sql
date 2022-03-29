/***************************************************************************************
 ########################################################################################
 #  Project         :  DTAC - AEP
 #  Process name    :  OPR_AH_HIST
 #  Team            :  BI
 #  -------------------------------------------------------------------------------------
 #  Purpose         :  SQL Script for load semantic table AH_HIST
 #  -------------------------------------------------------------------------------------
 #  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
 #  SOURCE TABLE : DTPVTB.DWR_CCB_CS_CUST
 #  SOURCE TABLE : DTPVTO.DWO_CCB_AH_HIST 
 #  SOURCE TABLE : DTPVTB.DWR_CCB_SC_USER 
 #  SOURCE TABLE : DTPVTB.DWR_CCB_PY_LOCN
 #  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TAC_BRNC
 #  SOURCE TABLE : DTPVTB.DWR_CCB_PY_LOCN_TYPE
 #  -------------------------------------------------------------------------------------
 #  TARGET TABLE : DTPVTA_OPR.AH_HIST
 #  -------------------------------------------------------------------------------------
 #  DATABASE VARIABLES AND SUBSTITUTE VALUES
 #      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
 #      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
 #      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
 #      ${DB_BASE}  =  DTPVTB       ** BAST TABLE                    **
 #      ${DB_OPR}   =  DTPVTA_OPR   ** TO INSERT LOG TABLE T3        **
 #      ${DB_TRG}   =  DTPVTC    	** TO DEV T3                     **
 #      ${DB_AGG}   =  DTPVTA
 #  -------------------------------------------------------------------------------------
 #  Change History:
 #  Version   Changed By            Date            Descriptions
 #  -------------------------------------------------------------------------------------
 #  1.0       Chusakulchat R.     18-12-2020       Initial Version
 # 
 ########################################################################################
 ****************************************************************************************/

/**********************************
   CREATE TEMP TABLE VOL_AH_HIST
**********************************/
CREATE LOCAL TEMPORARY TABLE VOL_AH_HIST ON COMMIT PRESERVE ROWS AS
SELECT HIST.CUST_NUMB AS CUST_NUMB,
    HIST.SUBR_NUMB AS SUBR_NUMB,
    CASE
        WHEN (CUST.CUST_NUMB IS NULL) THEN '99'::VARCHAR(2)
        ELSE CUST.BLPD_CODE
    END AS BLPD_CODE,
    HIST.ACTY_CODE AS ACTY_CODE,
    (HIST.CRTD_DTTM)::date AS CRTD_DTTM,
    HIST.CRTD_BY AS CRTD_BY,
    HIST.HIST_DESC1 AS HIST_DESC1,
    HIST.HIST_DESC2 AS HIST_DESC2,
    HIST.ANLS_CODE1 AS ANLS_CODE1,
    HIST.ANLS_CODE2 AS ANLS_CODE2,
    HIST.ANLS_CODE3 AS ANLS_CODE3,
    CASE
        WHEN (CUST.CUST_NUMB IS NULL) THEN '99'::VARCHAR(2)
        ELSE CUST.BLPD_CODE
    END AS SECR_BLPD_CODE,
    CASE
        WHEN (xUSER.BRNC_CODE IS NULL) THEN '00'::VARCHAR(2)
        ELSE xUSER.BRNC_CODE
    END AS SECR_BRNC_CRTD,
    CASE
        WHEN (xUSER.LOCN_CODE IS NULL) THEN '00000'::VARCHAR(5)
        ELSE xUSER.LOCN_CODE
    END AS SECR_LOCN_CRTD,
    CASE
        WHEN (xUSER.LOCN_TYPE_CODE IS NULL) THEN '00'::VARCHAR(2)
        ELSE xUSER.LOCN_TYPE_CODE
    END AS SECR_LOCN_TYPE_CRT,
    CASE
        WHEN (CUST.CUST_NUMB IS NULL) THEN 'Y'::VARCHAR(1)
        ELSE 'N'::VARCHAR(1)
    END AS ERR_FLAG,
    HIST.CRTD_DTTM AS AH_CRTD_DTTM
FROM (  SELECT  CUST_NUMB
                ,SUBR_NUMB
                ,ACTY_CODE
                ,CRTD_DTTM
                ,HIST_DESC1
                ,HIST_DESC2
                ,ANLS_CODE1
                ,ANLS_CODE2
                ,ANLS_CODE3
                ,CRTD_BY
        FROM ${DB_ODS}.DWO_CCB_AH_HIST
        WHERE FILE_DATE = '${DATE_DATE}'
     ) HIST
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CUST 
    ON ((HIST.CUST_NUMB = CUST.CUST_NUMB))
LEFT JOIN (
            SELECT A.USER_CODE,
                A.LOCN_CODE,
                B.LOCN_NAME,
                B.LOCN_TYPE_CODE,
                B.BRNC_CODE
            FROM 
                ${DB_BASE}.DWR_CCB_SC_USER A
            JOIN ${DB_BASE}.DWR_CCB_PY_LOCN B 
                ON A.LOCN_CODE = B.LOCN_CODE
            JOIN ${DB_BASE}.DWR_CCB_RD_TAC_BRNC C 
                ON B.BRNC_CODE = C.BRNC_CODE
            JOIN ${DB_BASE}.DWR_CCB_PY_LOCN_TYPE D 
                ON B.LOCN_TYPE_CODE = D.LOCN_TYPE_CODE
        ) xUSER 
    ON ((UPPER(BTRIM(HIST.CRTD_BY)) = xUSER.USER_CODE))
;
-- WHERE HIST.FILE_DATE = (SELECT max(DWO_CCB_AH_HIST.FILE_DATE) AS MAX
--                         FROM ${DB_ODS}.DWO_CCB_AH_HIST
--                        );

/**********************************
 		INSERT TO TARGET TABLE
**********************************/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
    CUST_NUMB,
    SUBR_NUMB,
    BLPD_CODE,
    ACTY_CODE,
    CRTD_DTTM,
    CRTD_BY,
    HIST_DESC1,
    HIST_DESC2,
    ANLS_CODE1,
    ANLS_CODE2,
    ANLS_CODE3,
    SECR_BLPD_CODE,
    SECR_BRNC_CRTD,
    SECR_LOCN_CRTD,
    SECR_LOCN_TYPE_CRT,
    ERR_FLAG,
    AH_CRTD_DTTM,
	BUSINESS_DATE
)
SELECT 
    CUST_NUMB,
    DTPVTB.SECUREACCESS('Alphanumeric', SUBR_NUMB) SUBR_NUMB,
    BLPD_CODE,
    ACTY_CODE,
    CRTD_DTTM,
    CRTD_BY,
    HIST_DESC1,
    HIST_DESC2,
    ANLS_CODE1,
    ANLS_CODE2,
    ANLS_CODE3,
    SECR_BLPD_CODE,
    SECR_BRNC_CRTD,
    SECR_LOCN_CRTD,
    SECR_LOCN_TYPE_CRT,
    ERR_FLAG,
    AH_CRTD_DTTM,
	'${DATE_DATE}'        AS BUSINESS_DATE
FROM VOL_AH_HIST;

