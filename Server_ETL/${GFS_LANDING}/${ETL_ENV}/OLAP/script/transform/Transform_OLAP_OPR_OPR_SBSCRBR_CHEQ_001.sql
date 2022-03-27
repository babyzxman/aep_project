/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SBSCRBR_CHEQ
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SBSCRBR_CHEQ
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_CUST_CHEQUE_PAYMENT         1,819 ==> 25278
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_CUST_PRINT_SRC              317466867   ==> 269,609,687
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_LOG_TRX                     766616209   ==> 797,955,568
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_LOG_TRX_DETAIL              2093260748  ==> 2,316,719,969
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_PAYMENT                     294570698  ==> 308,329,032
#  SOURCE TABLE : DTPVTA_OPR.ODS_LOCN                           2866  ==> 2868
#  SOURCE TABLE : DTPVTA.ODS_CCB_CS_CUST                        1363758
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_CHANNEL                 264
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_BANK_INFO               40078
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_DIC_PAYMENT_METHOD          54
#  SOURCE TABLE : DTPVTB.DWR_CBS_BLL_T_BME_ORGANIZATION         2868
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SBSCRBR_CHEQ
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT            ** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO            ** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT            ** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB      ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR  ** TO INSERT LOG TABLE T3        **
#      ${DB_TRG}   =  DTPVTC            ** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Chusakulchat R.       09-10-2020      Initial Version
#  1.1       Chantranon C.         20-10-2020      Initial Version
#  1.2       Manthana T.           04-03-2020      Revise Version
#########################################################################
***********************************************************************/

/*************************************************
------- CREATE TEMP TABLE VOL_PMT_CHEQUE
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_PMT_CHEQUE ON COMMIT PRESERVE ROWS AS
(
SELECT
                PMT_CHEQUE.PAYMENT_ID
                ,PMT_CHEQUE.COMP_CD
                ,PMT_CHEQUE.BANK_CODE
                ,PMT_CHEQUE.BANK_BRANCH_CODE
                ,PMT_CHEQUE.CHECK_DATE
                ,PMT_CHEQUE.CHECK_NO
                ,PMT_CHEQUE.CHECK_STATUS
                ,PMT_CHEQUE.ENTRY_DATE
                ,PMT_CHEQUE.LAST_STATUS_DATE
                ,PMT_CHEQUE.DEPT_ID
                ,PMT_CHEQUE.RETURN_BANK_CODE
                ,PMT_CHEQUE.RETURN_DEPT_ID
                ,PMT_CHEQUE.ORIGINAL_AMT
                ,PMT_CHEQUE.RETURN_REASON_CODE
                ,PMT_CHEQUE.RETURN_DATE
FROM ${DB_BASE}.DWR_CBS_AR_CUST_CHEQUE_PAYMENT PMT_CHEQUE
WHERE
        ( PMT_CHEQUE.ENTRY_DATE::DATE  =  DATE '${DATE_DATE}'
         OR
        ( PMT_CHEQUE.LAST_STATUS_DATE::DATE  = DATE '${DATE_DATE}' AND PMT_CHEQUE.CHECK_STATUS IN ('R','C')  )
        )
);


/*************************************************
------- CREATE TEMP TABLE VOL_AR_PAYMENT
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_AR_PAYMENT  ON COMMIT PRESERVE ROWS AS
(
SELECT
                DTPVTB.secureaccess('AlphaNumeric',PRI_IDENTITY) AS PRI_IDENTITY
                ,PAYMENT_DATE
                ,TRANS_ID
                ,CHANNEL_ID
                ,PAID_FLAG
                ,PAYMENT_ID
                ,PAYMENT_METHOD_ID
                ,STATUS
                ,COMP_CD
                ,PAYMENT_AMT
                ,CASE  WHEN  (INSTR(EXT_PROPERTY, CHR(34) || 'PAYMENT_ID' || CHR(34),1, 1)) > 0
                        THEN  SUBSTR(EXT_PROPERTY, INSTR(EXT_PROPERTY,
                        CHR(34) || 'PAYMENT_ID' || CHR(34), 1, 1) + 14, INSTR(EXT_PROPERTY,
                        ',', INSTR(EXT_PROPERTY, CHR(34) || 'PAYMENT_ID' || CHR(34),
                        1, 1), 1) - INSTR(EXT_PROPERTY, CHR(34) || 'PAYMENT_ID' || CHR(34),1, 1) - 15)
                ELSE NULL
                END PAYMENT_ID_JSON
FROM ${DB_BASE}.DWR_CBS_AR_PAYMENT
WHERE EXT_PROPERTY LIKE '%PAYMENT_ID%'
);


/*************************************************
------- CREATE TEMP TABLE VOL_PAYMENT_NOT8001
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_PAYMENT_NOT8001  ON COMMIT PRESERVE ROWS AS
(
SELECT
                IM_AR_PAYMENT.PRI_IDENTITY
                ,IM_AR_PAYMENT.PAYMENT_DATE
                ,IM_AR_PAYMENT.TRANS_ID
                ,IM_AR_PAYMENT.CHANNEL_ID
                ,IM_AR_PAYMENT.PAID_FLAG
                ,IM_AR_PAYMENT.PAYMENT_ID
                ,IM_AR_PAYMENT.PAYMENT_METHOD_ID
                ,IM_AR_PAYMENT.STATUS
                ,IM_AR_PAYMENT.COMP_CD
                ,IM_AR_PAYMENT.PAYMENT_AMT
                ,V.PAYMENT_ID  PAYMENT_ID_X
FROM VOL_AR_PAYMENT AS IM_AR_PAYMENT
INNER JOIN VOL_PMT_CHEQUE V
ON  CAST( V.PAYMENT_ID AS INT) = IM_AR_PAYMENT.PAYMENT_ID_JSON
AND V.COMP_CD = IM_AR_PAYMENT.COMP_CD
AND IM_AR_PAYMENT.PAYMENT_METHOD_ID  <> 8001
);


/*************************************************
------- CREATE TEMP TABLE VOL_PAYMENT_8001
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_PAYMENT_8001  ON COMMIT PRESERVE ROWS AS
(
SELECT
                IM_AR_PAYMENT.PRI_IDENTITY
                ,IM_AR_PAYMENT.PAYMENT_DATE
                ,IM_AR_PAYMENT.TRANS_ID
                ,IM_AR_PAYMENT.CHANNEL_ID
                ,IM_AR_PAYMENT.PAID_FLAG
                ,IM_AR_PAYMENT.PAYMENT_ID
                ,IM_AR_PAYMENT.PAYMENT_METHOD_ID
                ,IM_AR_PAYMENT.STATUS
                ,IM_AR_PAYMENT.COMP_CD
                ,IM_AR_PAYMENT.PAYMENT_AMT
                ,V.PAYMENT_ID  PAYMENT_ID_X
FROM VOL_AR_PAYMENT AS IM_AR_PAYMENT
INNER JOIN VOL_PMT_CHEQUE V
ON  CAST( V.PAYMENT_ID AS INT) = IM_AR_PAYMENT.PAYMENT_ID_JSON
AND V.COMP_CD = IM_AR_PAYMENT.COMP_CD  -- o row
AND IM_AR_PAYMENT.PAYMENT_METHOD_ID  = 8001
);


/*************************************************
------- CREATE TEMP TABLE VOL_PMT_TRX
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_PMT_TRX ON COMMIT PRESERVE ROWS AS
(
SELECT
                AR_LOG_TRX.LOG_ID
                ,AR_LOG_TRX.RECEIPT_NO
                ,AR_LOG_TRX.TRANS_TYPE
                ,AR_LOG_TRX.REASON_CODE
                ,IM_AR_PAYMENT.*
FROM
        (
                SELECT
                        COALESCE(A.PRI_IDENTITY,B.PRI_IDENTITY) PRI_IDENTITY
                        ,COALESCE(A.PAYMENT_DATE,B.PAYMENT_DATE) PAYMENT_DATE
                        ,COALESCE(A.TRANS_ID, B.TRANS_ID)  TRANS_ID
                        ,COALESCE(A.CHANNEL_ID,B.CHANNEL_ID) CHANNEL_ID
                        ,COALESCE(A.PAID_FLAG,B.PAID_FLAG) PAID_FLAG
                        ,COALESCE(A.PAYMENT_ID,B.PAYMENT_ID) PAYMENT_ID
                        ,COALESCE(A.PAYMENT_METHOD_ID,B.PAYMENT_METHOD_ID) PAYMENT_METHOD_ID
                        ,COALESCE(A.STATUS,B.STATUS) STATUS
                        ,COALESCE(A.COMP_CD ,B.COMP_CD) COMP_CD
                        ,COALESCE(A.PAYMENT_ID_X,B.PAYMENT_ID_X)  PAYMENT_ID_X
                        ,COALESCE((B.PAYMENT_AMT / 10000.00 ),0) WHTX_AMNT
                FROM VOL_PAYMENT_NOT8001 AS A
                FULL OUTER JOIN VOL_PAYMENT_8001 AS B
                ON A.TRANS_ID = B.TRANS_ID
                WHERE COALESCE(A.STATUS,B.STATUS)  IN ('N','R')
        ) AS IM_AR_PAYMENT
INNER JOIN  ${DB_BASE}.DWR_CBS_AR_LOG_TRX  AS  AR_LOG_TRX
ON IM_AR_PAYMENT.TRANS_ID = AR_LOG_TRX.TRANS_ID
AND IM_AR_PAYMENT.COMP_CD = AR_LOG_TRX.COMP_CD
);  -- 2m



/*************************************************
------- CREATE TEMP TABLE VOL_AR_LOG_TRX_DETAIL
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_AR_LOG_TRX_DETAIL ON COMMIT PRESERVE ROWS AS
(
SELECT
                AR_LOG_TRX.RECEIPT_NO
                ,AR_LOG_TRX_DETAIL.LOG_ID
                ,AR_LOG_TRX_DETAIL.COMP_CD
                ,AR_LOG_TRX_DETAIL.INVOICE_NO
                ,AR_LOG_TRX_DETAIL.INVOICE_TRANS_TYPE
                ,SUM(AR_LOG_TRX_DETAIL.TRX_AMT/10000.0000) TRX_AMT
                ,SUM(AR_LOG_TRX_DETAIL.TAX_AMT/10000.0000) TAX_AMT
                ,SUM( CASE WHEN AR_LOG_TRX_DETAIL.INVOICE_SERVICE_TYPE = 5201  THEN AR_LOG_TRX_DETAIL.TRX_AMT/10000.0000 ELSE 0 END ) WHTX
FROM    ${DB_BASE}.DWR_CBS_AR_LOG_TRX_DETAIL  AR_LOG_TRX_DETAIL
INNER   JOIN VOL_PMT_TRX  AR_LOG_TRX
ON      AR_LOG_TRX_DETAIL.LOG_ID = AR_LOG_TRX.LOG_ID
AND     AR_LOG_TRX_DETAIL.COMP_CD = AR_LOG_TRX.COMP_CD
GROUP BY 1,2,3,4,5
);


/*************************************************
------- CREATE TEMP TABLE VOL_AR_CUST_PRINT_SRC
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_AR_CUST_PRINT_SRC ON COMMIT PRESERVE ROWS AS
(
SELECT
                ODS_AR_CUST_PRINT_SRC.INNER_SERIAL_NO
                ,ODS_AR_CUST_PRINT_SRC.COMP_CD
                ,ODS_AR_CUST_PRINT_SRC.CHANNEL_ID
                ,ODS_AR_CUST_PRINT_SRC.RECEIPT_NO
                ,ODS_AR_CUST_PRINT_SRC.PRINT_TYPE_ID
                ,CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'BANK_NAME' || CHR(34),1, 1)) > 0
                        THEN  SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'BANK_NAME' || CHR(34),
                                1, 1) + 13 , INSTR(EXT_ATTR  ,
                                ',', INSTR(EXT_ATTR, CHR(34) || 'BANK_NAME' || CHR(34),
                                1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'BANK_NAME' || CHR(34),
                                1, 1) - 14 )
                ELSE NULL
                END BANK_NAME
                ,CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'BANK_BRANCH_NAME' || CHR(34),1, 1)) > 0
                        THEN  SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'BANK_BRANCH_NAME' || CHR(34),
                                1, 1) + 20, INSTR(EXT_ATTR,
                                ',', INSTR(EXT_ATTR, CHR(34) || 'BANK_BRANCH_NAME' || CHR(34),
                                1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'BANK_BRANCH_NAME' || CHR(34),
                                1, 1) - 21)
                ELSE NULL
                END BRNC_NAME
                ,CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'LOCATIONID' || CHR(34),1, 1)) > 0
                        THEN  SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'LOCATIONID' || CHR(34),
                        1, 1) + 14, INSTR(EXT_ATTR,
                        '","', INSTR(EXT_ATTR, CHR(34) || 'LOCATIONID' || CHR(34),
                        1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'LOCATIONID' || CHR(34),
                        1, 1) - 14)
                ELSE NULL
                END LOCN_CODE
                ,CASE  WHEN  (INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1)) > 0
                        THEN  SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 'ACCT_CODE' || CHR(34),
                  1, 1) + 13, INSTR(EXT_ATTR,
                  '","', INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),
                  1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),
                  1, 1) - 13)
                ELSE NULL
                END CUST_NUMB
                ,ODS_AR_CUST_PRINT_SRC.RECEIPT_NO AS RCPT_NUMB
                ,ODS_AR_CUST_PRINT_SRC.TRANS_TYPE  AS  TRNS_TYPE_CODE_CHEQ_MSTR
                ,ODS_AR_CUST_PRINT_SRC.CREATE_DATE AS  RCPT_DATE
                ,CASE  WHEN INNER_SERIAL_NO  IS NOT NULL THEN '0' ELSE  '1' END AS PMT_CLASS_CD
                ,ODS_AR_CUST_PRINT_SRC.RECEIPT_NO AS  PMT_RCPT_HOST_NUM
                ,SRC_TRANS_OPER_ID AS CRTD_BY_PARTY_ID
                ,SRC_TRANS_DEPT_ID  AS LOCN_CODE_PARTY_ID
FROM ${DB_BASE}.DWR_CBS_AR_CUST_PRINT_SRC ODS_AR_CUST_PRINT_SRC
INNER JOIN VOL_PMT_TRX AS VOL_PMT_TRX
ON  CAST(VOL_PMT_TRX.LOG_ID AS FLOAT) = ODS_AR_CUST_PRINT_SRC.INNER_SERIAL_NO
AND VOL_PMT_TRX.COMP_CD = ODS_AR_CUST_PRINT_SRC.COMP_CD
WHERE PRINT_TYPE_ID = '1'
AND ODS_AR_CUST_PRINT_SRC.RECEIPT_NO LIKE 'PS%'
);



/*************************************************
------- CREATE TEMP TABLE VOL_CUST
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_CUST  ON COMMIT PRESERVE ROWS AS
(
SELECT
                CUST.CUST_NUMB
                ,CUST.TITL
                ,DTPVTB.secureaccess('Unicode',CUST.FRST_NAME) AS SUBR_FIRST_NM
                ,DTPVTB.secureaccess('Unicode',CUST.LAST_NAME) AS SUBR_LAST_NM
FROM VOL_AR_CUST_PRINT_SRC AS AR_CUST_PRINT_SRC
INNER JOIN ${DB_AGG}.ODS_CCB_CS_CUST  CUST
ON CUST.CUST_NUMB = AR_CUST_PRINT_SRC.CUST_NUMB
);

SELECT RELEASE_JVM_MEMORY();



/*************************************************
------- CREATE TEMP TABLE VOL_DBI
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_DBI  ON COMMIT PRESERVE ROWS AS
(
SELECT DISTINCT
                DBI.BANK_CODE, COMP_CD
                ,DBI.BANK_NAME
FROM  ${DB_BASE}.DWR_CBS_AR_DIC_BANK_INFO DBI
);



/*************************************************
------- CREATE TEMP TABLE VOL_BME_ORG
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_BME_ORG  ON COMMIT PRESERVE ROWS AS
(
SELECT DISTINCT
                ORGNAME
                ,COMP_CD
                ,ORGDESC
FROM  ${DB_BASE}.DWR_CBS_BLL_T_BME_ORGANIZATION BME_ORG
);



/*************************************************
------- CREATE TEMP TABLE VOL_PAYMENT_METH
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_PAYMENT_METH  ON COMMIT PRESERVE ROWS AS
(
SELECT  DISTINCT
                PAYMENT_METH.PAYMENT_METHOD_ID
                ,COMP_CD
                ,PAYMENT_METH.PAYMENT_METHOD_TYPE
                ,PAYMENT_METH.DESCRIPTION
FROM ${DB_BASE}.DWR_CBS_AR_DIC_PAYMENT_METHOD PAYMENT_METH
);


DELETE FROM ${DB_OPR}.SBSCRBR_CHEQ
WHERE CHEQ_RETN_DATE = DATE '${DATE_DATE}';


DELETE FROM ${DB_OPR}.SBSCRBR_CHEQ
WHERE PAYMENT_ID IN (
                        SELECT  IM_AR_PAYMENT.PAYMENT_ID
                        FROM VOL_PMT_CHEQUE  PMT_CHEQUE
                        INNER JOIN VOL_PMT_TRX  IM_AR_PAYMENT
                        ON PMT_CHEQUE.PAYMENT_ID  = IM_AR_PAYMENT.PAYMENT_ID_X
                        AND PMT_CHEQUE.COMP_CD = IM_AR_PAYMENT.COMP_CD
                        WHERE PMT_CHEQUE.CHECK_STATUS = 'R' )
AND STATUS = 'N' ;

/*************************************************
------- DISINCT
*************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_CHEQ ON COMMIT PRESERVE ROWS AS
(
SELECT DISTINCT
                PMT_CHEQUE.BANK_CODE
                ,IM_AR_CUST_PRINT_SRC.BANK_NAME
                ,PMT_CHEQUE.BANK_BRANCH_CODE AS  BRNC_CODE
                ,IM_AR_CUST_PRINT_SRC.BRNC_NAME
                ,IM_AR_CUST_PRINT_SRC.LOCN_CODE
                ,LOCN.LOCN_NM AS LOCN_NAME
                ,IM_AR_CUST_PRINT_SRC.COMP_CD AS COMP_CODE
                ,IM_AR_CUST_PRINT_SRC.CUST_NUMB
                ,IM_AR_PAYMENT.PRI_IDENTITY AS SUBR_NUMB
                ,PMT_CHEQUE.CHECK_DATE AS CHEQ_DATE
                ,PMT_CHEQUE.CHECK_NO   AS CHEQ_NUMB
                ,PMT_CHEQUE.ORIGINAL_AMT/10000.0000  AS CHEQ_AMNT
                ,(AR_LOG_TRX_DETAIL.TRX_AMT) * (-1)  AS RCPT_ALLC_AMNT
                ,(CASE WHEN AR_LOG_TRX_DETAIL.WHTX > 0 THEN AR_LOG_TRX_DETAIL.WHTX ELSE  IM_AR_PAYMENT.WHTX_AMNT END)  AS  RCPT_ALLC_WHTX
                ,CHECK_STATUS AS CHEQ_STTS
                ,CASE  WHEN PMT_CHEQUE.CHECK_STATUS = 'R'  THEN PMT_CHEQUE.RETURN_DATE::DATE
                        WHEN PMT_CHEQUE.CHECK_STATUS = 'N'  THEN PMT_CHEQUE.ENTRY_DATE::DATE
                        ELSE PMT_CHEQUE.LAST_STATUS_DATE::DATE
                END  AS CHEQ_RETN_DATE
                ,PMT_CHEQUE.RETURN_REASON_CODE AS RSN_TYPE_CD
                ,PMT_CHEQUE.RETURN_REASON_CODE AS RSN_TYPE_DESC
                ,IM_AR_CUST_PRINT_SRC.RCPT_NUMB
                ,AR_LOG_TRX_DETAIL.INVOICE_NO AS SLED_NUMB
                ,TRIM(IM_AR_PAYMENT.TRANS_TYPE) AS  PAY_GRP_CODE
                ,IM_AR_CUST_PRINT_SRC.TRNS_TYPE_CODE_CHEQ_MSTR
                ,CASE  WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='C' THEN 'credit card'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='D' THEN 'debit card'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='E' THEN 'cheque'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='A' THEN 'cash (Default)'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='V' THEN 'voucher'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='W' THEN 'Top-up'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='B' THEN 'Bank transfer'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='F' THEN 'Coupoun'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='P' THEN 'Postal order'
                        WHEN PAYMENT_METH.PAYMENT_METHOD_TYPE='J' THEN 'Payment After Adjustment'
                END ||','||PAYMENT_METH.DESCRIPTION ||','|| DC.CHANNEL_NAME  AS TRNS_TYPE_DESC_CHEQ_MSTR
                ,'29'  AS BLPD_CODE
                ,'PCN'  AS BLPD_DESC
                ,COALESCE(CUST.TITL,'') || COALESCE(CUST.SUBR_FIRST_NM,'') || COALESCE(CUST.SUBR_LAST_NM ,'')  CUST_INFO
                ,CAST(IM_AR_PAYMENT.PAYMENT_DATE AS DATE) AS PMT_DTM
                ,IM_AR_CUST_PRINT_SRC.RCPT_DATE
                ,IM_AR_PAYMENT.TRANS_ID AS PMT_REF_NUM
                ,IM_AR_PAYMENT.CHANNEL_ID
                ,IM_AR_PAYMENT.PAID_FLAG
                ,IM_AR_PAYMENT.PAYMENT_ID
                ,IM_AR_CUST_PRINT_SRC.PMT_CLASS_CD
                ,TRIM(IM_AR_PAYMENT.PAYMENT_METHOD_ID) AS  PMT_METH_TYPE_CD
                ,TRIM(IM_AR_PAYMENT.STATUS)  AS STATUS
                ,IM_AR_PAYMENT.REASON_CODE
                ,IM_AR_CUST_PRINT_SRC.PMT_RCPT_HOST_NUM
                ,IM_AR_CUST_PRINT_SRC.CRTD_BY_PARTY_ID
                ,IM_AR_CUST_PRINT_SRC.LOCN_CODE_PARTY_ID
                ,DC.CHANNEL_NAME  PMT_CHNL_NM
                ,PMT_CHEQUE.DEPT_ID
                ,PMT_CHEQUE.RETURN_BANK_CODE
                ,DBI.BANK_NAME RETURN_BANK_NAME
                ,PMT_CHEQUE.RETURN_DEPT_ID
                ,BME_ORG.ORGDESC RETURN_DEPT_NAME
FROM VOL_PMT_CHEQUE  PMT_CHEQUE
INNER JOIN VOL_PMT_TRX  IM_AR_PAYMENT
ON PMT_CHEQUE.PAYMENT_ID  = IM_AR_PAYMENT.PAYMENT_ID_X
AND PMT_CHEQUE.COMP_CD = IM_AR_PAYMENT.COMP_CD
INNER  JOIN  VOL_AR_CUST_PRINT_SRC AS  IM_AR_CUST_PRINT_SRC
ON  CAST(IM_AR_PAYMENT.LOG_ID AS FLOAT) = IM_AR_CUST_PRINT_SRC.INNER_SERIAL_NO
AND IM_AR_PAYMENT.COMP_CD = IM_AR_CUST_PRINT_SRC.COMP_CD
INNER JOIN ${DB_OPR}.ODS_LOCN AS LOCN
ON LOCN.LOCN_CD = IM_AR_CUST_PRINT_SRC.LOCN_CODE
AND LOCN.COMP_CD = IM_AR_CUST_PRINT_SRC.COMP_CD
INNER JOIN  ${DB_BASE}.DWR_CBS_AR_DIC_CHANNEL  DC
ON  DC.CHANNEL_ID =  IM_AR_CUST_PRINT_SRC.CHANNEL_ID
AND DC.COMP_CD  = IM_AR_CUST_PRINT_SRC.COMP_CD
LEFT JOIN VOL_AR_LOG_TRX_DETAIL  AR_LOG_TRX_DETAIL     ---------------Coperate Receipt
ON AR_LOG_TRX_DETAIL.RECEIPT_NO = IM_AR_CUST_PRINT_SRC.RECEIPT_NO
AND AR_LOG_TRX_DETAIL.COMP_CD = IM_AR_CUST_PRINT_SRC.COMP_CD
AND IM_AR_CUST_PRINT_SRC.PRINT_TYPE_ID = '1'
LEFT JOIN VOL_CUST AS  CUST
ON CUST.CUST_NUMB = IM_AR_CUST_PRINT_SRC.CUST_NUMB
LEFT JOIN  VOL_DBI AS DBI
ON    PMT_CHEQUE.RETURN_BANK_CODE =  DBI.BANK_CODE
AND DBI.COMP_CD  = PMT_CHEQUE.COMP_CD
LEFT JOIN  VOL_BME_ORG AS BME_ORG
ON     PMT_CHEQUE.RETURN_DEPT_ID =  BME_ORG.ORGNAME
AND  BME_ORG .COMP_CD = PMT_CHEQUE.COMP_CD
LEFT JOIN VOL_PAYMENT_METH AS  PAYMENT_METH
ON IM_AR_PAYMENT.PAYMENT_METHOD_ID =PAYMENT_METH.PAYMENT_METHOD_ID
AND IM_AR_PAYMENT.COMP_CD =  PAYMENT_METH.COMP_CD
);


/*************************************************
------- INSERT TO TARGET TABLE
*************************************************/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
                BANK_CODE
                ,BANK_NAME
                ,BRNC_CODE
                ,BRNC_NAME
                ,LOCN_CODE
                ,LOCN_NAME
                ,COMP_CODE
                ,CUST_NUMB
                ,SUBR_NUMB
                ,CHEQ_DATE
                ,CHEQ_NUMB
                ,CHEQ_AMNT
                ,RCPT_ALLC_AMNT
                ,RCPT_ALLC_WHTX
                ,CHEQ_STTS
                ,CHEQ_RETN_DATE
                ,RSN_TYPE_CD
                ,RSN_TYPE_DESC
                ,RCPT_NUMB
                ,SLED_NUMB
                ,PAY_GRP_CODE
                ,TRNS_TYPE_CODE_CHEQ_MSTR
                ,TRNS_TYPE_DESC_CHEQ_MSTR
                ,BLPD_CODE
                ,BLPD_DESC
                ,CUST_INFO
                ,PMT_DTM
                ,RCPT_DATE
                ,PMT_REF_NUM
                ,CHANNEL_ID
                ,PAID_FLAG
                ,PAYMENT_ID
                ,PMT_CLASS_CD
                ,PMT_METH_TYPE_CD
                ,STATUS
                ,REASON_CODE
                ,PMT_RCPT_HOST_NUM
                ,CRTD_BY_PARTY_ID
                ,LOCN_CODE_PARTY_ID
                ,PMT_CHNL_NM
                ,DEPT_ID
                ,RETURN_BANK_CODE
                ,RETURN_BANK_NAME
                ,RETURN_DEPT_ID
                ,RETURN_DEPT_NAME
                ,BUSINESS_DATE
)
SELECT
                BANK_CODE
                ,BANK_NAME
                ,BRNC_CODE
                ,BRNC_NAME
                ,LOCN_CODE
                ,LOCN_NAME
                ,COMP_CODE
                ,CUST_NUMB
                ,SUBR_NUMB
                ,CHEQ_DATE
                ,CHEQ_NUMB
                ,CHEQ_AMNT
                ,RCPT_ALLC_AMNT
                ,RCPT_ALLC_WHTX
                ,CHEQ_STTS
                ,CHEQ_RETN_DATE
                ,RSN_TYPE_CD
                ,RSN_TYPE_DESC
                ,RCPT_NUMB
                ,SLED_NUMB
                ,PAY_GRP_CODE
                ,TRNS_TYPE_CODE_CHEQ_MSTR
                ,TRNS_TYPE_DESC_CHEQ_MSTR
                ,BLPD_CODE
                ,BLPD_DESC
                ,CUST_INFO
                ,PMT_DTM
                ,RCPT_DATE
                ,PMT_REF_NUM
                ,CHANNEL_ID
                ,PAID_FLAG
                ,PAYMENT_ID
                ,PMT_CLASS_CD
                ,PMT_METH_TYPE_CD
                ,STATUS
                ,REASON_CODE
                ,PMT_RCPT_HOST_NUM
                ,CRTD_BY_PARTY_ID
                ,LOCN_CODE_PARTY_ID
                ,PMT_CHNL_NM
                ,DEPT_ID
                ,RETURN_BANK_CODE
                ,RETURN_BANK_NAME
                ,RETURN_DEPT_ID
                ,RETURN_DEPT_NAME
                ,'${DATE_DATE}' BUSINESS_DATE
FROM VOL_CHEQ;
