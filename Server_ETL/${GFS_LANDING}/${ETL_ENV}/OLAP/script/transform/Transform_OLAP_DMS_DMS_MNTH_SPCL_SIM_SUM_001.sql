/*#######################################################################
#  Script          :  Transform_OLAP_DMS_DMS_MNTH_SPCL_SIM_SUM_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DMS_MNTH_SPCL_SIM_SUM.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  DMS
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_SPCL_SIM_SUM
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
#  1.0		.	        		09-02-2021	   		Initial Version
#  2.0	      Krailas.S			09-12-2021	   		Add column SIM_SPCL_TYPE
#  3.0        Anon Y.           01-01-2022         	Add group by SIM_SPCL_TYPE
#  4.0        Nathawoot K. 		19-12-2022			Add column OPEX_TYPE
#  ---------------------------------------------------------------------
########################################################################*/
--------------------------------------------------------------------
-- CHECK ALREADY RUN ON PERIOD					--> check in sql
SELECT CASE WHEN COUNT(*) >= 1 THEN THROW_ERROR(CONCAT('FAIL: PROCESS ALREADY RUN ON PERIOD ',TO_CHAR(DATE'${DATE_DATE}', 'YYYYMM'))) END
FROM  ${DB_STAGE}.${RTG_TABLE_NAME}
WHERE MNTH_ID = TO_CHAR(DATE'${DATE_DATE}', 'YYYYMM') :: INT
LIMIT 1 ;

------------------
-- SUMMARY DATA --
------------------
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MNTH_SPCL_SIM_SUM;
CREATE TABLE ${DB_STAGE}.VOL_MNTH_SPCL_SIM_SUM AS
SELECT A.PART_CODE
      ,A.SIM_TYPE
      ,A.SIM_PRICE
      ,A.SELL_PRICE
      ,A.TAX_RATE
      ,A.ORG_NM
      ,SUM(A.NO_OF_SELL_SIM) AS NO_OF_SELL_SIM
      ,SUM(A.NO_OF_CNCL_SIM) AS NO_OF_CNCL_SIM
      ,SUM(A.NO_OF_ACTV_SIM) AS NO_OF_ACTV_SIM
      ,SUM(A.NO_OF_EXPR_SIM) AS NO_OF_EXPR_SIM
      ,SUM(A.PREV_BAL) AS PREV_BAL
      ,SUM(A.PREV_BAL + (A.NO_OF_SELL_SIM - A.NO_OF_CNCL_SIM - A.NO_OF_ACTV_SIM - A.NO_OF_EXPR_SIM)) AS CURR_BAL
	  ,SIM_SPCL_TYPE 
	  ,OPEX_TYPE
FROM  (SELECT PART_CODE
             ,SIM_TYPE
             ,SIM_PRICE
             ,SELL_PRICE
             ,TAX_RATE
             ,ORG_NM
             ,COUNT(*) AS NO_OF_SELL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_CNCL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_ACTV_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_EXPR_SIM
             ,CAST(0 AS INTEGER) AS PREV_BAL
			 ,MAP_SPCL_TYPE_CD AS SIM_SPCL_TYPE 
			 ,OPEX_TYPE
       FROM  ${DB_AGG}.DAIL_SPCL_SIM_TXN
       WHERE TXN_DTTM BETWEEN CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM'),'-01 00:00:00')::TIMESTAMP AND CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM-DD'),' 23:59:59')::TIMESTAMP
       GROUP BY 1,2,3,4,5,6,12,13

       UNION ALL
       SELECT PART_CODE
             ,SIM_TYPE
             ,SIM_PRICE
             ,SELL_PRICE
             ,TAX_RATE
             ,ORG_NM
             ,CAST(0 AS INTEGER) AS NO_OF_SELL_SIM
             ,COUNT(*) AS NO_OF_CNCL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_ACTV_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_EXPR_SIM
             ,CAST(0 AS INTEGER) AS PREV_BAL
			 ,MAP_SPCL_TYPE_CD AS SIM_SPCL_TYPE 
			 ,OPEX_TYPE
       FROM  ${DB_AGG}.DAIL_SPCL_SIM_TXN
       WHERE CNCL_DT BETWEEN CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM'),'-01 00:00:00')::TIMESTAMP AND CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM-DD'),' 23:59:59')::TIMESTAMP
       AND   ((SWON_DTTM IS NULL AND SIM_EXPR_UPD_DT IS NULL)
              OR TO_CHAR(ACTY_UPD_DT , 'YYYYMM')::INT >= TO_CHAR(DATE'${DATE_DATE}','YYYYMM')::INT)
       GROUP BY 1,2,3,4,5,6,12,13

       UNION ALL
       SELECT PART_CODE
             ,SIM_TYPE
             ,SIM_PRICE
             ,SELL_PRICE
             ,TAX_RATE
             ,ORG_NM
             ,CAST(0 AS INTEGER) AS NO_OF_SELL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_CNCL_SIM
             ,COUNT(*) AS NO_OF_ACTV_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_EXPR_SIM
             ,CAST(0 AS INTEGER) AS PREV_BAL
			 ,MAP_SPCL_TYPE_CD AS SIM_SPCL_TYPE 
			 ,OPEX_TYPE
       FROM  ${DB_AGG}.DAIL_SPCL_SIM_TXN
       WHERE ACTY_UPD_DT BETWEEN CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM'),'-01 00:00:00')::TIMESTAMP AND CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM-DD'),' 23:59:59')::TIMESTAMP
       AND   SWON_DTTM IS NOT NULL
       AND   (CNCL_DT IS NULL OR TO_CHAR(CNCL_DT ,'YYYYMM')::INT > TO_CHAR(DATE'${DATE_DATE}','YYYYMM')::INT)
       GROUP BY 1,2,3,4,5,6,12,13

       UNION ALL
       SELECT PART_CODE
             ,SIM_TYPE
             ,SIM_PRICE
             ,SELL_PRICE
             ,TAX_RATE
             ,ORG_NM
             ,CAST(0 AS INTEGER) AS NO_OF_SELL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_CNCL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_ACTV_SIM
             ,COUNT(*) AS NO_OF_EXPR_SIM
             ,CAST(0 AS INTEGER) AS PREV_BAL
			 ,MAP_SPCL_TYPE_CD AS SIM_SPCL_TYPE 
			 ,OPEX_TYPE
       FROM  ${DB_AGG}.DAIL_SPCL_SIM_TXN
       WHERE ACTY_UPD_DT BETWEEN CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM'),'-01 00:00:00')::TIMESTAMP AND CONCAT(TO_CHAR(DATE'${DATE_DATE}', 'YYYY-MM-DD'),' 23:59:59')::TIMESTAMP
       AND   SIM_EXPR_UPD_DT IS NOT NULL
       AND   (CNCL_DT IS NULL OR TO_CHAR(CNCL_DT , 'YYYYMM')::INT > TO_CHAR(DATE'${DATE_DATE}','YYYYMM')::INT)
       GROUP BY 1,2,3,4,5,6,12,13

       UNION ALL
       SELECT PART_CODE
             ,SIM_TYPE
             ,SIM_PRICE
             ,SELL_PRICE
             ,TAX_RATE
             ,ORG_NM
             ,CAST(0 AS INTEGER) AS NO_OF_SELL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_CNCL_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_ACTV_SIM
             ,CAST(0 AS INTEGER) AS NO_OF_EXPR_SIM
             ,CURR_BAL AS PREV_BAL
	     ,SIM_SPCL_TYPE 
		 ,OPEX_TYPE
       FROM  ${DB_AGG}.MNTH_SPCL_SIM_SUM
       WHERE MNTH_ID = TO_CHAR(ADD_MONTHS(DATE'${DATE_DATE}',-1),'YYYYMM') :: INT
      ) A
GROUP BY 1,2,3,4,5,6,13,14
;
--DROP PARTITIONS
SELECT DROP_PARTITIONS ('${DB_AGG}.MNTH_SPCL_SIM_SUM', TO_CHAR(DATE'${DATE_DATE}', 'YYYYMM') :: INT, TO_CHAR(DATE'${DATE_DATE}', 'YYYYMM') :: INT);

--INSERT INTO ${DB_COMMON}.MNTH_SPCL_SIM_SUM
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( 
       MNTH_ID
      ,PART_CODE
      ,SIM_TYPE
      ,SIM_PRICE
      ,SELL_PRICE
      ,TAX_RATE
      ,NO_OF_SELL_SIM
      ,NO_OF_CNCL_SIM
      ,NO_OF_ACTV_SIM
      ,NO_OF_EXPR_SIM
      ,PREV_BAL
      ,CURR_BAL
      ,ORG_NM
	  ,SIM_SPCL_TYPE 
	  ,OPEX_TYPE
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,BUSINESS_DATE
	  
)
SELECT TO_CHAR(DATE'${DATE_DATE}','YYYYMM')::INT AS MNTH_ID
      ,PART_CODE
      ,SIM_TYPE
      ,SIM_PRICE
      ,SELL_PRICE
      ,TAX_RATE
      ,NO_OF_SELL_SIM
      ,NO_OF_CNCL_SIM
      ,NO_OF_ACTV_SIM
      ,NO_OF_EXPR_SIM
      ,PREV_BAL
      ,CURR_BAL
      ,ORG_NM
	  ,SIM_SPCL_TYPE 
	  ,OPEX_TYPE
      ,CONCAT(TO_CHAR(DATE'${DATE_DATE}','YYYY-MM-DD'),' 23:59:59') :: TIMESTAMP AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
	  ,'${DATE_DATE}' AS BUSINESS_DATE
	  
FROM  ${DB_STAGE}.VOL_MNTH_SPCL_SIM_SUM 
WHERE NO_OF_SELL_SIM <> 0
OR    NO_OF_ACTV_SIM <> 0
OR    NO_OF_EXPR_SIM <> 0
OR    PREV_BAL <> 0
OR    CURR_BAL <> 0 ;


DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MNTH_SPCL_SIM_SUM;