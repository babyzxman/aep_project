/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SBSCRBR_WHT
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SBSCRBR_WHT
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_CUST_PRINT_SRC            259782552
#  SOURCE TABLE : DTPVTB.DWR_CBS_AR_LOG_REQUEST               16752761         
#  SOURCE TABLE : DTPVTA.ODS_CCB_CS_CUST                      308,396,898   => 311419987     
#  SOURCE TABLE : DTPVTA.ODS_CCB_CS_DUAL_MAST                 15476
#  SOURCE TABLE : DTPVTA.ODS_LOCN                             2867
#  SOURCE TABLE : DTPVTB.DWR_CBS_BLL_T_BME_ORGANIZATION
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SBSCRBR_WHT                      3744154
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_OPR}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Ploykwan N.          17-11-2020      Initial Version
########################################################################
***********************************************************************/

-----------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------- VOL_AR_CUST_PRINT_SRC -----------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_AR_CUST_PRINT_SRC ON COMMIT PRESERVE ROWS AS
(
      SELECT  COMP_CD AS COMP_CD
            , CREATE_DATE AS TRANS_DATE
            , CREATE_DATE AS PAYMENT_DATE 
            , RECEIPT_NO AS RCPT_NUMB
            , DTPVTB.SECUREACCESS('AlphaNumeric', MSISDN) SUBR_NUMB 
            , TRANS_TYPE AS TRANS_TYPE
            , 'N' AS RCPT_STAT_CD 
            , 'Normal' AS RCPT_STAT_NM
            , CASE WHEN IFNULL(TO_CHAR((INSTR(REPLACE(EXT_ATTR,'}',','), CHR(34) || 'WHT_AMT' || CHR(34),1, 1))),'0') > 0
       		 THEN SUBSTR( REPLACE(EXT_ATTR,'}',','), INSTR(REPLACE(EXT_ATTR,'}',','),CHR(34) || 'WHT_AMT' || CHR(34),1, 1) + 11,
            		INSTR(REPLACE(EXT_ATTR,'}',','),CHR(34) , INSTR(REPLACE(EXT_ATTR,'}',','), CHR(34) || 'WHT_AMT' || CHR(34) ,
            		1, 1)  , 4)  - ( (INSTR(REPLACE(EXT_ATTR,'}',','), CHR(34), INSTR(REPLACE(EXT_ATTR,'}',','),  '"WHT_AMT"' ,
            		1, 1)  , 3)  ) + 1 )  )
       		 ELSE '0'  
   		  END AS RCPT_WHT_AMT
            , SRC_TRANS_OPER_ID AS TRANS_BY   

            , CASE WHEN (INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1)) > 0 
                   THEN SUBSTR( EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 
                        'ACCT_CODE' || CHR(34),1, 1) + 13, INSTR(EXT_ATTR, '","', INSTR(EXT_ATTR, CHR(34)|| 
                        'ACCT_CODE' || CHR(34), 1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1) - 13)
                   ELSE NULL 
             END AS CUST_NUMB

            , CASE WHEN  IFNULL(NULLIFZERO(INSTR(EXT_ATTR,
                        ',', INSTR(EXT_ATTR, CHR(34) || 'VAT_NUMBER' || CHR(34),
                        1, 1), 1)), LENGTH(EXT_ATTR)) - INSTR(EXT_ATTR,
                        CHR(34) || 'VAT_NUMBER' || CHR(34), 1, 1) - 15 >=0 
                   THEN 
                   CASE  WHEN INSTR(EXT_ATTR, CHR(34) || 'VAT_NUMBER' || CHR(34),1, 1) > 0 
                         THEN    
                              TRIM(SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,
                              CHR(34) || 'VAT_NUMBER' || CHR(34), 1, 1) + 14, IFNULL(NULLIFZERO(INSTR(EXT_ATTR,
                              ',', INSTR(EXT_ATTR, CHR(34) || 'VAT_NUMBER' || CHR(34),
                              1, 1), 1)), LENGTH(EXT_ATTR)) - INSTR(EXT_ATTR,
                              CHR(34) || 'VAT_NUMBER' || CHR(34), 1, 1) - 15)) 
                         ELSE  NULL 
                   END  
              END AS  CORP_TAX_ID
            , SRC_TRANS_DEPT_ID AS SRC_TRANS_DEPT_ID
            , TRX_AMT/10000.0000 AS RCPT_AMNT
            , TAX_AMT/10000.0000 AS RCPT_VAT 
      FROM ${DB_BASE}.DWR_CBS_AR_CUST_PRINT_SRC 
      WHERE CAST(CREATE_DATE AS DATE) =  DATE'${DATE_DATE}'
      AND TRANS_TYPE IN ('PMA' , 'PPM')
      AND PRINT_TYPE_ID = 1  -- 166,309  2021-02-16
);


---------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------  VOL_AR_LOG_REQUEST  -------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_AR_LOG_REQUEST ON COMMIT PRESERVE ROWS AS
(
      SELECT *
      FROM(
            SELECT ROW_NUMBER() OVER(PARTITION BY RCPT_NUMB ORDER BY LAST_UPDATED_DATE DESC) RN, *
            FROM (
                        SELECT LAST_UPDATED_DATE AS LAST_UPDATED_DATE 
                              , LAST_UPDATED_OPER_ID  AS TRANS_BY
                              , TRANS_TYPE AS TRANS_TYPE
                              , CASE WHEN (INSTR(REPLACE(EXT_PROPERTY,'}',','), CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1)) > 0 
                                     THEN  SUBSTR( REPLACE(EXT_PROPERTY,'}',','), INSTR(REPLACE(EXT_PROPERTY,'}',','),CHR(34) || 'RECEIPT_NO' || 
                                           CHR(34),1, 1) + 14, INSTR(REPLACE(EXT_PROPERTY,'}',','), ',', INSTR(REPLACE(EXT_PROPERTY,'}',','), CHR(34) || 
                                           'RECEIPT_NO' || CHR(34), 1, 1), 1) - INSTR(REPLACE(EXT_PROPERTY,'}',','), CHR(34) || 'RECEIPT_NO' || CHR(34),1, 1) - 15)  
                               END AS RCPT_NUMB
                              , LAST_UPDATED_DEPT_ID AS LAST_UPDATED_DEPT_ID
                        FROM ${DB_BASE}.DWR_CBS_AR_LOG_REQUEST 
                        WHERE CAST(LAST_UPDATED_DATE AS DATE) = DATE'${DATE_DATE}'
                        AND TRANS_TYPE IN ('PMR' , 'VOO')
                        AND STATUS = 'F'  -- 104  2021-02-16
                  ) X
          ) LOG_REQUEST
      WHERE LOG_REQUEST.RN = 1  -- 96   2021-02-16
);


----------------------------------------------------------------------------------------------------------------------------
----------------------------------------   VOL_AR_LOG_REQUEST_CV   ---------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_AR_LOG_REQUEST_CV ON COMMIT PRESERVE ROWS AS
(
      SELECT A.COMP_CD AS COMP_CD
            , B.LAST_UPDATED_DATE  AS TRANS_DATE
            , A.CREATE_DATE AS PAYMENT_DATE 
            , B.RCPT_NUMB AS RCPT_NUMB
            , DTPVTB.SECUREACCESS('AlphaNumeric', A.MSISDN) SUBR_NUMB
            , B.TRANS_TYPE AS TRANS_TYPE
            , B.RCPT_STAT_CD
            , CASE WHEN B.RCPT_STAT_CD = 'V' THEN 'Void' 
                   WHEN B.RCPT_STAT_CD = 'C' THEN 'Cancel'
              END  RCPT_STAT_NM          
            , A.WHT_AMT AS RCPT_WHT_AMT
            , B.TRANS_BY      
            , A.ACCT_CODE AS CUST_NUMB  
            , A.VAT_NUMBER AS  CORP_TAX_ID 
            , B.LAST_UPDATED_DEPT_ID AS LAST_UPDATED_DEPT_ID
            , A.SRC_TRANS_DEPT_ID AS SRC_TRANS_DEPT_ID
            , (A.TRX_AMT/10000.0000)*-1 AS RCPT_AMNT
            , (A.TAX_AMT/10000.0000)*-1 AS RCPT_VAT
      FROM
      (     
            SELECT  LAST_UPDATED_DATE, RCPT_NUMB, TRANS_TYPE, TRANS_BY, LAST_UPDATED_DEPT_ID,
                  CASE  WHEN TRANS_TYPE = 'VOO' THEN 'V'
                        WHEN TRANS_TYPE = 'PMR' THEN 'C'
                  END  RCPT_STAT_CD
            FROM VOL_AR_LOG_REQUEST
            WHERE TRANS_TYPE IN ('PMR' , 'VOO')  -- 147
      ) B

      JOIN
      (
            SELECT COMP_CD, RECEIPT_NO, CREATE_DATE, MSISDN, TRX_AMT, TAX_AMT, SRC_TRANS_DEPT_ID,

                  CASE  WHEN IFNULL(TO_CHAR((INSTR(REPLACE(EXT_ATTR,'}',','), CHR(34) || 'WHT_AMT' || CHR(34),1, 1))),'0') > 0
                        THEN SUBSTR( REPLACE(EXT_ATTR,'}',','), INSTR(REPLACE(EXT_ATTR,'}',','),CHR(34) || 'WHT_AMT' || CHR(34),1, 1) + 11,
                              INSTR(REPLACE(EXT_ATTR,'}',','),CHR(34) , INSTR(REPLACE(EXT_ATTR,'}',','), CHR(34) || 'WHT_AMT' || CHR(34) ,
                              1, 1)  , 4)  - ( (INSTR(REPLACE(EXT_ATTR,'}',','), CHR(34), INSTR(REPLACE(EXT_ATTR,'}',','),  '"WHT_AMT"' ,
                              1, 1)  , 3)  ) + 1 )  )
                        ELSE '0'  
                  END WHT_AMT,
                  CASE  WHEN (INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1)) > 0 
                        THEN SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,CHR(34) || 
                              'ACCT_CODE' || CHR(34),1, 1) + 13, INSTR(EXT_ATTR, '","', INSTR(EXT_ATTR, CHR(34)|| 
                              'ACCT_CODE' || CHR(34), 1, 1), 1) - INSTR(EXT_ATTR, CHR(34) || 'ACCT_CODE' || CHR(34),1, 1) - 13)
                        ELSE NULL 
                  END ACCT_CODE,
                  CASE  WHEN  IFNULL(NULLIFZERO(INSTR(EXT_ATTR,',', INSTR(EXT_ATTR, CHR(34) || 'VAT_NUMBER' || CHR(34),
                              1, 1), 1)), LENGTH(EXT_ATTR)) - INSTR(EXT_ATTR, CHR(34) || 'VAT_NUMBER' || CHR(34), 1, 1) - 15 >=0 
                        THEN 
                        CASE  WHEN INSTR(EXT_ATTR, CHR(34) || 'VAT_NUMBER' || CHR(34),1, 1) > 0 
                              THEN TRIM(SUBSTR(EXT_ATTR, INSTR(EXT_ATTR,
                                    CHR(34) || 'VAT_NUMBER' || CHR(34), 1, 1) + 14, IFNULL(NULLIFZERO(INSTR(EXT_ATTR,
                                    ',', INSTR(EXT_ATTR, CHR(34) || 'VAT_NUMBER' || CHR(34),
                                    1, 1), 1)), LENGTH(EXT_ATTR)) - INSTR(EXT_ATTR,
                                    CHR(34) || 'VAT_NUMBER' || CHR(34), 1, 1) - 15)) 
                              ELSE  NULL 
                        END  
                  END VAT_NUMBER

            FROM ${DB_BASE}.DWR_CBS_AR_CUST_PRINT_SRC
            WHERE PRINT_TYPE_ID = 1  -- 271,404,974
      ) A
      ON A.RECEIPT_NO = B.RCPT_NUMB  -- 96
);


---------------------------------------------------------------------------------------------------------
------------------------------------------ VOL_CORP_TAX -------------------------------------------------
---------------------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_CORP_TAX ON COMMIT PRESERVE ROWS AS
(
            SELECT 
                  COMP_CD
                  ,CMNY_CODE
                  ,COMP_NAME_THA
                  ,ADDR_1_THA
                  ,CORP_TAX_ID
                  ,RCRD_STRT_DT
                  ,RCRD_END_DT
            FROM ${DB_BASE}.DWR_AR_CFG_PARAM_COMP_CODE_HIST
            where CMNY_CODE In ('01','02') -- 2
);


------------------------------------------------------------------------------------------------------------------
--------------------------------------------  Cancel & Void ------------------------------------------------------
------------------------------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_WTH_CN_VOID ON COMMIT PRESERVE ROWS AS
(
      SELECT A.COMP_CD AS COMP_CD
            , A.TRANS_DATE AS TRANS_DATE
            , A.PAYMENT_DATE AS PAYMENT_DATE
            , A.RCPT_NUMB AS RCPT_NUMB
            , IFNULL(B.CUST_NUMB,E.CUST_NUMB) AS CUST_NUMB
            , A.SUBR_NUMB AS SUBR_NUMB  -- decode
            , A.TRANS_TYPE AS TRANS_TYPE
            , A.RCPT_STAT_CD AS RCPT_STAT_CD
            , A.RCPT_STAT_NM AS RCPT_STAT_NM
            , D.LOCN_CD AS LOCN_CD
            , D.LOCN_NM AS LOCN_NM
            , RCPT_AMNT AS RCPT_AMNT
            , RCPT_VAT AS RCPT_VAT
            , (RCPT_WHT_AMT/10000.0000)*-1  AS RCPT_WHT_AMT
            , TRANS_BY AS TRANS_BY
            , LAST_UPDATED_DEPT_ID AS CANCL_LOCN_CD
            , PRG.LOCN_NM AS CANCL_LOCN_NM
            , CASE WHEN  B.ACCT_CLSS = 'I' THEN DTPVTB.SECUREACCESS('AlphaNumeric', B.ID_NUMB) ELSE A.CORP_TAX_ID END  CORP_TAX_ID  -- decode
           -- , IFNULL((IFNULL(B.TITL,'') || IFNULL(B.FRST_NAME,'') ||' '||IFNULL(B.LAST_NAME ,'')),(IFNULL(E.TITL,'') || IFNULL(E.FRST_NAME,'') ||' '||IFNULL(E.LAST_NAME ,''))) AS CUST_NAME -- decode 
            , IFNULL(B.TITL,'') CS_TITL
            , DTPVTB.SECUREACCESS('Unicode', B.FRST_NAME) CS_FRST_NAME
		, DTPVTB.SECUREACCESS('Unicode', B.LAST_NAME) CS_LAST_NAME
            , IFNULL(E.TITL,'') CUST_TITL
            , DTPVTB.SECUREACCESS('Unicode', E.FRST_NAME) CUST_FRST_NAME
		, DTPVTB.SECUREACCESS('Unicode', E.LAST_NAME) CUST_LAST_NAME
            , NULL AS LOCN_TYPE_CD
            , NULL AS LOCN_TYPE_NM              
            , IFNULL(PRG.BRNC_CD,'000A') AS BRNCH_CD 
            , IFNULL(PRG.BRNC_NM,'Bangkok') AS BRNCH_NM
            , CORP_TAX.CORP_TAX_ID  AS COMP_TAX_ID
            , CORP_TAX.COMP_NAME_THA AS COMP_NAME_TH
            , CORP_TAX.ADDR_1_THA AS COMP_ADDR_TH
      FROM VOL_AR_LOG_REQUEST_CV A -- 96
      LEFT JOIN
      (     SELECT CUST_NUMB, ACCT_CLSS, ID_NUMB, TITL, FRST_NAME, LAST_NAME, COMP_CODE
            FROM ${DB_AGG}.ODS_CCB_CS_CUST
      ) B 
         ON A.CUST_NUMB = B.CUST_NUMB
         AND A.COMP_CD = B.COMP_CODE  -- 96  13m
      LEFT JOIN ${DB_AGG}.ODS_CCB_CS_DUAL_MAST C 
         ON A.CUST_NUMB = C.SCND_CUST_NUMB  -- 96  11m
      LEFT JOIN ${DB_AGG}.ODS_LOCN D   
         ON A.SRC_TRANS_DEPT_ID = D.LOCN_CD
         AND A.COMP_CD= D.COMP_CD  -- 96   7m
      LEFT JOIN
      (     SELECT CUST_NUMB, TITL, FRST_NAME, LAST_NAME, COMP_CODE
            FROM ${DB_AGG}.ODS_CCB_CS_CUST
      ) E
         ON C.CUST_NUMB = E.CUST_NUMB   -- 96   7m
      LEFT JOIN ${DB_BASE}.DWR_CBS_BLL_T_BME_ORGANIZATION BME_ORG
         ON BME_ORG.ORGNAME = A.SRC_TRANS_DEPT_ID 
         AND BME_ORG.COMP_CD = A.COMP_CD  -- 96 6m
      LEFT JOIN
      (     SELECT
                  COMP_CD, LOCN_NM, BRNC_CD, BRNC_NM, ORGID
            FROM ${DB_AGG}.ODS_LOCN 
      ) PRG
         ON BME_ORG.ORGID = PRG.ORGID
         AND BME_ORG.COMP_CD = PRG.COMP_CD --  96  6m
      LEFT JOIN VOL_CORP_TAX CORP_TAX 
         ON CORP_TAX.COMP_CD = A.COMP_CD 
         AND A.PAYMENT_DATE BETWEEN CORP_TAX.RCRD_STRT_DT AND CORP_TAX.RCRD_END_DT  -- 96   5m
);  -- 8


--------------------------------------------------------------------------------------------------------
--------------------------------------- Normal ---------------------------------------------------------
--------------------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE VOL_WTH_NORMAL ON COMMIT PRESERVE ROWS AS
(
      SELECT A.COMP_CD AS COMP_CD
            , A.TRANS_DATE AS TRANS_DATE
            , A.PAYMENT_DATE AS PAYMENT_DATE
            , A.RCPT_NUMB AS RCPT_NUMB
            , IFNULL(C.CUST_NUMB,F.CUST_NUMB) AS CUST_NUMB
            , A.SUBR_NUMB AS SUBR_NUMB
            , A.TRANS_TYPE AS TRANS_TYPE
            , A.RCPT_STAT_CD AS RCPT_STAT_CD
            , A.RCPT_STAT_NM AS RCPT_STAT_NM
            , E.LOCN_CD AS LOCN_CD
            , E.LOCN_NM AS LOCN_NM
            , A.RCPT_AMNT AS RCPT_AMNT
            , A.RCPT_VAT AS RCPT_VAT
            , A.RCPT_WHT_AMT/10000.0000  AS RCPT_WHT_AMT
            , A.TRANS_BY AS TRANS_BY  
            , NULL AS CANCL_LOCN_CD
            , NULL AS CANCL_LOCN_NM
            , CASE WHEN  C.ACCT_CLSS = 'I' THEN DTPVTB.SECUREACCESS('AlphaNumeric', C.ID_NUMB) ELSE A.CORP_TAX_ID END  CORP_TAX_ID
           -- , IFNULL((IFNULL(C.TITL,'') || IFNULL(C.FRST_NAME,'') ||' '||IFNULL(C.LAST_NAME ,'')),(IFNULL(F.TITL,'') || IFNULL(F.FRST_NAME,'') ||' '||IFNULL(F.LAST_NAME ,''))) AS CUST_NAME
            , IFNULL(C.TITL,'') CS_TITL
            , DTPVTB.SECUREACCESS('Unicode', C.FRST_NAME) CS_FRST_NAME
		, DTPVTB.SECUREACCESS('Unicode', C.LAST_NAME) CS_LAST_NAME
            , IFNULL(F.TITL,'') CUST_TITL
            , DTPVTB.SECUREACCESS('Unicode', F.FRST_NAME) CUST_FRST_NAME
		, DTPVTB.SECUREACCESS('Unicode', F.LAST_NAME) CUST_LAST_NAME
            , NULL AS LOCN_TYPE_CD
            , NULL AS LOCN_TYPE_NM
            , IFNULL(PRG.BRNC_CD,'000A') AS BRNCH_CD
            , IFNULL(PRG.BRNC_NM,'Bangkok') AS BRNCH_NM 
            , CORP_TAX.CORP_TAX_ID  AS COMP_TAX_ID
            , CORP_TAX.COMP_NAME_THA AS COMP_NAME_TH
            , CORP_TAX.ADDR_1_THA AS COMP_ADDR_TH
      FROM VOL_AR_CUST_PRINT_SRC A  -- 166,309
      LEFT JOIN
      (     SELECT RCPT_NUMB, TRANS_TYPE
            FROM VOL_AR_LOG_REQUEST_CV
            WHERE RCPT_NUMB IS  NULL
            AND TRANS_TYPE = 'VOO'
      ) B
         ON A.RCPT_NUMB = B.RCPT_NUMB    --  166,309
      LEFT JOIN
      (     SELECT CUST_NUMB, COMP_CODE, ACCT_CLSS, ID_NUMB, TITL, FRST_NAME, LAST_NAME
            FROM ${DB_AGG}.ODS_CCB_CS_CUST
      ) C
         ON A.CUST_NUMB = C.CUST_NUMB
         AND A.COMP_CD = C.COMP_CODE -- 166,309  15m
      LEFT JOIN ${DB_AGG}.ODS_CCB_CS_DUAL_MAST D
         ON A.CUST_NUMB = D.SCND_CUST_NUMB  -- 166,309  12m
      LEFT JOIN ${DB_AGG}.ODS_LOCN E 
         ON A.SRC_TRANS_DEPT_ID = E.LOCN_CD
         AND A.COMP_CD= E.COMP_CD  -- 166,309 15m
      LEFT JOIN
      (     SELECT CUST_NUMB, TITL, FRST_NAME, LAST_NAME
            FROM ${DB_AGG}.ODS_CCB_CS_CUST
      )  F
         ON D.CUST_NUMB = F.CUST_NUMB  -- 166,309 16m
      LEFT JOIN ${DB_BASE}.DWR_CBS_BLL_T_BME_ORGANIZATION BME_ORG 
         ON BME_ORG.ORGNAME = A.SRC_TRANS_DEPT_ID 
         AND BME_ORG.COMP_CD = A.COMP_CD   -- 166,309 19m  
      LEFT JOIN
      (     SELECT COMP_CD, LOCN_NM, BRNC_CD, BRNC_NM, ORGID
            FROM ${DB_AGG}.ODS_LOCN
      ) PRG
         ON BME_ORG.ORGID = PRG.ORGID
         AND BME_ORG.COMP_CD = PRG.COMP_CD  --  166,309 4m
      LEFT JOIN VOL_CORP_TAX CORP_TAX
         ON CORP_TAX.COMP_CD = A.COMP_CD 
         AND A.PAYMENT_DATE BETWEEN CORP_TAX.RCRD_STRT_DT AND CORP_TAX.RCRD_END_DT  -- 166,309  3m
      
);  -- 22m

-- DELETE FROM ${TGTVWDB}.SBSCRBR_WHT
-- WHERE TRANS_DATE = DATE '${BUSINESSDATE}';


--------------------------- INSERT TO TARGET "VOL_WTH_CN_VOID" ------------------------------

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      COMP_CD
      ,TRANS_DATE
      ,PAYMENT_DATE
      ,RCPT_NUMB
      ,CUST_NUMB
      ,SUBR_NUMB
      ,TRANS_TYPE
      ,RCPT_STAT_CD
      ,RCPT_STAT_NM
      ,LOCN_CD
      ,LOCN_NM
      ,RCPT_AMNT
      ,RCPT_VAT
      ,RCPT_WHT_AMT
      ,TRANS_BY
      ,CANCL_LOCN_CD
      ,CANCL_LOCN_NM
      ,CORP_TAX_ID
      ,CUST_NAME
      ,LOCN_TYPE_CD
      ,LOCN_TYPE_NM
      ,BRNCH_CD
      ,BRNCH_NM
      ,COMP_TAX_ID
      ,COMP_NAME_TH
      ,COMP_ADDR_TH
      ,BUSINESS_DATE
)
SELECT 
      COMP_CD
      ,TRANS_DATE
      ,PAYMENT_DATE
      ,RCPT_NUMB
      ,CUST_NUMB
      ,SUBR_NUMB
      ,TRANS_TYPE
      ,RCPT_STAT_CD
      ,RCPT_STAT_NM
      ,LOCN_CD
      ,LOCN_NM
      ,RCPT_AMNT
      ,RCPT_VAT
      ,RCPT_WHT_AMT
      ,TRANS_BY
      ,CANCL_LOCN_CD
      ,CANCL_LOCN_NM
      ,CORP_TAX_ID
      ,TRIM(IFNULL((IFNULL(CS_TITL,'') || IFNULL(CS_FRST_NAME,'') ||' '||IFNULL(CS_LAST_NAME ,'')),(IFNULL(CUST_TITL,'') || IFNULL(CUST_FRST_NAME,'') ||' '||IFNULL(CUST_LAST_NAME ,'')))) AS CUST_NAME
      ,LOCN_TYPE_CD
      ,LOCN_TYPE_NM
      ,BRNCH_CD
      ,BRNCH_NM
      ,COMP_TAX_ID
      ,COMP_NAME_TH
      ,COMP_ADDR_TH
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM VOL_WTH_CN_VOID
WHERE RCPT_WHT_AMT <> 0;  -- 13


--------------------------- INSERT TO TARGET "VOL_WTH_NORMAL" ------------------------------

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      COMP_CD
      ,TRANS_DATE
      ,PAYMENT_DATE
      ,RCPT_NUMB
      ,CUST_NUMB
      ,SUBR_NUMB
      ,TRANS_TYPE
      ,RCPT_STAT_CD
      ,RCPT_STAT_NM
      ,LOCN_CD
      ,LOCN_NM
      ,RCPT_AMNT
      ,RCPT_VAT
      ,RCPT_WHT_AMT
      ,TRANS_BY
      ,CANCL_LOCN_CD
      ,CANCL_LOCN_NM
      ,CORP_TAX_ID
      ,CUST_NAME
      ,LOCN_TYPE_CD
      ,LOCN_TYPE_NM
      ,BRNCH_CD
      ,BRNCH_NM
      ,COMP_TAX_ID
      ,COMP_NAME_TH
      ,COMP_ADDR_TH
      ,BUSINESS_DATE
)
SELECT 
      COMP_CD
      ,TRANS_DATE
      ,PAYMENT_DATE
      ,RCPT_NUMB
      ,CUST_NUMB
      ,SUBR_NUMB
      ,TRANS_TYPE
      ,RCPT_STAT_CD
      ,RCPT_STAT_NM
      ,LOCN_CD
      ,LOCN_NM
      ,RCPT_AMNT
      ,RCPT_VAT
      ,RCPT_WHT_AMT
      ,TRANS_BY
      ,CANCL_LOCN_CD
      ,CANCL_LOCN_NM
      ,CORP_TAX_ID  -- decode
      ,TRIM(IFNULL((IFNULL(CS_TITL,'') || IFNULL(CS_FRST_NAME,'') ||' '||IFNULL(CS_LAST_NAME ,'')),(IFNULL(CUST_TITL,'') || IFNULL(CUST_FRST_NAME,'') ||' '||IFNULL(CUST_LAST_NAME ,'')))) AS CUST_NAME
      ,LOCN_TYPE_CD
      ,LOCN_TYPE_NM
      ,BRNCH_CD
      ,BRNCH_NM
      ,COMP_TAX_ID
      ,COMP_NAME_TH
      ,COMP_ADDR_TH
      ,'${DATE_DATE}' AS BUSINESS_DATE
FROM VOL_WTH_NORMAL
WHERE RCPT_WHT_AMT <> 0; -- 2,887
