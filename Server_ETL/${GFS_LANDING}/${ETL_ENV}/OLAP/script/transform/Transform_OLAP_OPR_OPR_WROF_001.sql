/***************************************************************************************
########################################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_OPR_WROF_001.sql
#  Team            :  BI
#  -------------------------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table WROF
#  -------------------------------------------------------------------------------------
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_LOG_TRX_DETAIL         2012435709
#               : DTPVTB.DWR_CBS_AR_LOG_TRX                1407484
#               : DTPVTB.DWR_CBS_AR_INVOICE                351310435
#               : DTPVTB.DWR_CBS_AR_CUST_PRINT_SRC         311826878
#               : DTPVTA.ODS_CCB_CS_CUST                   348464
#               : DTPVTA.DIM_CALL_TYPE                     7465
#               : DTPVTA_OPR.ODS_LOCN                      2862
#  -------------------------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.WROF
#  -------------------------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	  ** TO READ FROM T2 TABLE           **
#      ${DB_BASE}  =  DTPVTB          ** TO READ FROM T2 TABLE           **
#      ${DB_ODS}   =  DTPVTO    	  ** FROM ODS WORK DB                **
#      ${DB_TMP}   =  DTPVTT    	  ** TO CREATE TEMP TABLE            **
#      ${DB_OPR}   =  DTPVTA_OPR      ** TO INSERT LOG TABLE T3          **
#      ${DB_AGG}   =  DTPVTA    	  **                                 **
#  -------------------------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  -------------------------------------------------------------------------------------
#  1.0       Ploykwan N.          19-10-2020       Initial Version
#  1.1       Chantranon C.         20-10-2020      Initial Version
# 
########################################################################################
****************************************************************************************/


CREATE LOCAL TEMPORARY TABLE VOL_LOG_DWO ON COMMIT PRESERVE ROWS AS
(
    SELECT
        T.LOG_ID                                       ,
        A.LOG_TRX_DETAIL_ID                            ,
        T.COMP_CD                                      ,
        T.ENTRY_DATE                                   ,
        A.PRI_IDENTITY                                 ,
        A.INVOICE_NO                                   ,
        A.INVOICE_TRANS_TYPE                           ,
        A.INVOICE_SERVICE_TYPE                         ,
        A.TRX_AMT                                      ,
        A.TAX_AMT                                      ,
        SUBSTR(AR_INVOICE.BILL_CYCLE_ID,1,4) BILL_YR   ,
        SUBSTR(AR_INVOICE.BILL_CYCLE_ID,5,2) BILL_MNTH ,
	    AR_INVOICE.CLAIMABLE_FLAG 
    FROM
    (
        SELECT LOG_ID,
               COMP_CD,
               ENTRY_DATE,
               TRANS_TYPE
        FROM ${DB_BASE}.DWR_CBS_AR_LOG_TRX
        WHERE TRANS_TYPE IN ('DWO')
        AND CAST(ENTRY_DATE AS DATE) = DATE '${DATE_DATE}'  -- 5  2020-12-26
    ) T 
	  
    INNER JOIN
    (
        SELECT  COMP_CD,
                LOG_ID,
                LOG_TRX_DETAIL_ID,
                PRI_IDENTITY,
                INVOICE_NO,
                INVOICE_ID,
                INVOICE_TRANS_TYPE,
                INVOICE_SERVICE_TYPE,
                TRX_AMT,
                TAX_AMT
        FROM ${DB_BASE}.DWR_CBS_AR_LOG_TRX_DETAIL
        WHERE INVOICE_SERVICE_TYPE NOT IN ('7101','7201','5101','5201')  -- 1,532,676,134  250ms
    ) A 
    ON T.LOG_ID   = A.LOG_ID
    AND T.COMP_CD = A.COMP_CD
		
    LEFT JOIN
    (
        SELECT  COMP_CD,
                BILL_CYCLE_ID,
                INVOICE_ID,
                CASE WHEN (INSTR(EXT_PROPERTY, CHR(34) || 'CLAIMABLE_FLAG' || CHR(34),1, 1)) > 0
                     THEN TRIM(SUBSTR(EXT_PROPERTY, INSTR(EXT_PROPERTY,CHR(34) || 'CLAIMABLE_FLAG' || CHR(34), 1, 1) + 18,
                          INSTR(REPLACE(EXT_PROPERTY,'}',','),',', INSTR(EXT_PROPERTY, CHR(34) || 'CLAIMABLE_FLAG' || CHR(34),
                          1, 1), 1) - INSTR(EXT_PROPERTY, CHR(34) || 'CLAIMABLE_FLAG' || CHR(34),1, 1) - 19))
                     ELSE NULL
                END CLAIMABLE_FLAG 
        FROM ${DB_BASE}.DWR_CBS_AR_INVOICE  -- 365,585,415  485ms
    ) AR_INVOICE 
    ON A.INVOICE_ID  = AR_INVOICE.INVOICE_ID
    AND A.COMP_CD = AR_INVOICE.COMP_CD  -- 1,913 
);


CREATE LOCAL TEMPORARY TABLE VOL_CUST_INFO ON COMMIT PRESERVE ROWS AS
( 
    SELECT
        PRINT_REQ_SERIAL_NO                       ,
        TO_NUMBER(INNER_SERIAL_NO) INNER_SERIAL_NO_CAST,
        MSISDN                                    ,
        COMP_CD                                   ,
        RECEIPT_NO                                ,

        CASE WHEN (INSTR(EXT_ATTR, CHR(34) || 'SRCINVOICENO' || CHR(34),1, 1)) > 0
             THEN TRIM(SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'SRCINVOICENO' || CHR(34), 1, 1) + 16
                  ,INSTR(REPLACE(EXT_ATTR,'}',','),',', INSTR(EXT_ATTR, CHR(34) || 'SRCINVOICENO' || CHR(34),1, 1), 1)
                  - INSTR(EXT_ATTR, CHR(34) || 'SRCINVOICENO' || CHR(34),1, 1) - 17))
             ELSE NULL
        END  AS INVOICENO,

        CASE WHEN (INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1)) > 0
             THEN TRIM(SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'ACCT_CODE' || CHR(34), 1, 1) + 13
                  ,INSTR(REPLACE(EXT_ATTR,'}',','),',', INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1), 1)
                 - INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1) - 14))
             ELSE NULL
        END AS CUST_NUMB,

        CASE WHEN (INSTR(EXT_ATTR, CHR(34) || 'SERVICE_TYPE' || CHR(34),1, 1)) > 0
             THEN TRIM(SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'SERVICE_TYPE' || CHR(34), 1, 1) + 16
                  ,INSTR(REPLACE(EXT_ATTR,'}',','),',', INSTR(EXT_ATTR, CHR(34) || 'SERVICE_TYPE' || CHR(34),1, 1), 1)
                  - INSTR(EXT_ATTR, CHR(34) || 'SERVICE_TYPE' || CHR(34),1, 1) - 17))
             ELSE NULL
        END  AS SERVICE_TYPE,

        SRC_TRANS_OPER_ID,
        SRC_TRANS_DEPT_ID,
        DOCUMENT_TYPE    ,

        CASE WHEN (INSTR(EXT_ATTR, CHR(34) || 'IS_CORPOR' || CHR(34),1, 1)) > 0
            THEN TRIM(SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'IS_CORPOR' || CHR(34), 1, 1) + 13
                 ,INSTR(REPLACE(EXT_ATTR,'}',','),',', INSTR(EXT_ATTR, CHR(34) || 'IS_CORPOR' || CHR(34),1, 1), 1)
                 - INSTR(EXT_ATTR, CHR(34) || 'IS_CORPOR' || CHR(34),1, 1) - 14))
            ELSE NULL
        END  AS IS_CORPOR

    FROM ${DB_BASE}.DWR_CBS_AR_CUST_PRINT_SRC
    WHERE PRINT_TYPE_ID  = '1'
    AND CAST(CREATE_DATE AS DATE) = DATE '${DATE_DATE}'  -- 197,296
);

-- DELETE FROM ${TGTVWDB}.WROF
-- WHERE WROF_DATE = DATE '${BUSINESSDATE}';

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(   CEO_APV_DATE   ,
    WROF_DATE      ,
    DOC_NUM        ,
    WROF_AMT       ,
    CUST_NUMB      ,
    CUST_NAME      ,
    ADJ_USER       ,
    ADJ_LOCN_CD    ,
    ADJ_LOCN_NM    ,
    ADJ_BRNCH_CD   ,
    ADJ_BRNCH_NM   ,
    DOC_TYPE       ,
    GOV_FLAG       ,
    DEBT_CHGE      ,
    SRVC_TYPE      ,
    DEPT_NUM       ,
    BILL_MNTH      ,
    BILL_YR        ,
    PRNT_DEPT_ID   ,
    TAX_RATE       ,
    INV_AMT        ,
    INV_TAX_AMT    ,
    COMP_CODE      ,
    BUSINESS_DATE
)
SELECT
    CAST(A.ENTRY_DATE AS DATE)    CEO_APV_DATE                                                          ,
    CAST(A.ENTRY_DATE AS DATE)    WROF_DATE                                                             ,
    D.RECEIPT_NO                  DOC_NUM                                                               ,
    0                          AS WROF_AMT                                                              ,
    CAST(D.CUST_NUMB AS INT)   CUST_NUMB                                                                ,
    IFNULL(CUST.TITL,'') || IFNULL(DTPVTB.SECUREACCESS('Unicode', CUST.FRST_NAME),'') || IFNULL(DTPVTB.SECUREACCESS('Unicode', CUST.LAST_NAME),'')    CUST_NAME     ,
    D.SRC_TRANS_OPER_ID                                                                      ADJ_USER      ,
    LOCN.LOCN_CD                                                                             ADJ_LOCN_CD   ,
    LOCN.LOCN_NM                                                                             ADJ_LOCN_NM   ,
    IFNULL(LOCN.BRNC_CD,'000A')                                                            ADJ_BRANCH_CD ,
    IFNULL(LOCN.BRNC_NM,'Bangkok')                                                         ADJ_BRANCH_NM ,
    D.DOCUMENT_TYPE                                                                          DOC_TYPE      ,
    A.CLAIMABLE_FLAG                                                                      AS GOV_FLAG      ,
    A.INVOICE_TRANS_TYPE                                                                     DEBT_CHGE     ,
    C.USG_SRVC_PROD_NM                                                                       SRVC_TYPE     ,
    A.INVOICE_NO                                                                             DEPT_NUM      ,
    A.BILL_MNTH                                                                                            ,
    A.BILL_YR                                                                                              ,
    0 AS PRINT_DEPT_ID                                                                                     ,
    A.TAX_RATE                                                                                             ,
    SUM((A.TRX_AMT)/10000.0000)  INV_AMT                                                                   ,
    SUM((A.TAX_AMT)/10000.0000 ) INV_TAX_AMT                                                               ,
    A.COMP_CD                                                                                COMP_CODE     ,
    '${DATE_DATE}'  AS BUSINESS_DATE
	
FROM ( SELECT  	COMP_CD,LOG_ID,ENTRY_DATE,CLAIMABLE_FLAG,INVOICE_TRANS_TYPE,INVOICE_NO,BILL_MNTH,BILL_YR,
                TAX_AMT,TRX_AMT,INVOICE_SERVICE_TYPE,PRI_IDENTITY,
                CASE WHEN ABS(TAX_AMT)/10000.0000 > 0 THEN 7
                     WHEN ABS(TRX_AMT)   /10000.0000 >= 1 AND ABS(TAX_AMT)/10000.0000  = 0 THEN 0
                     WHEN ABS(TRX_AMT)   /10000.0000 < 1 AND ABS(TAX_AMT)/10000.0000 = 0 THEN 99
                END  AS TAX_RATE, 
				IFNULL(DTPVTB.SECUREACCESS('AlphaNumeric', PRI_IDENTITY),'0') TRIM_PRI_IDENTITY
        FROM VOL_LOG_DWO
    ) A
	
    LEFT JOIN
    (	SELECT  COMP_CD,INNER_SERIAL_NO_CAST  AS INNER_SERIAL_NO,INVOICENO,RECEIPT_NO,SRC_TRANS_OPER_ID,DOCUMENT_TYPE,SERVICE_TYPE,
                IS_CORPOR,MSISDN,CUST_NUMB,SRC_TRANS_DEPT_ID, 
				CAST(
				(CASE WHEN IFNULL(IS_CORPOR,'0') not in ('1') THEN IFNULL(DTPVTB.SECUREACCESS('AlphaNumeric', MSISDN),'0') ELSE '0' END) 
				AS NUMBER) IS_CORPOR_MSISDN
        FROM VOL_CUST_INFO
    ) D
    ON 	D.INNER_SERIAL_NO      	= A.LOG_ID
    AND D.COMP_CD              	= A.COMP_CD
    AND A.INVOICE_NO           	= D.INVOICENO
    AND A.INVOICE_SERVICE_TYPE 	= D.SERVICE_TYPE
    AND D.IS_CORPOR_MSISDN 		= A.TRIM_PRI_IDENTITY
			
	
    LEFT JOIN ${DB_AGG}.ODS_CCB_CS_CUST CUST
    ON CUST.CUST_NUMB = D.CUST_NUMB
		
		
    LEFT JOIN
    (	SELECT  DISTINCT
                USG_SRVC_PROD_SRC_CD,
                USG_SRVC_PROD_NM
        FROM ${DB_AGG}.DIM_CALL_TYPE
        WHERE SRC_FLAG = 'U'
    ) C
    ON C.USG_SRVC_PROD_SRC_CD = A.INVOICE_SERVICE_TYPE
			
			
    LEFT JOIN ${DB_OPR}.ODS_LOCN AS LOCN 
    ON LOCN.LOCN_CD     = D.SRC_TRANS_DEPT_ID
    AND LOCN.COMP_CD = D.COMP_CD
	
	
GROUP BY
    1 ,
    2 ,
    3 ,
    4 ,
    5 ,
    6 ,
    7 ,
    8 ,
    9 ,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    23;
