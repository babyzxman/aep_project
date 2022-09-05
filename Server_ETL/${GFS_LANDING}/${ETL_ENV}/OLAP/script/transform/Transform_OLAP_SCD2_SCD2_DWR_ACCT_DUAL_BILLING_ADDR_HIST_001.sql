/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_ACCT_DUAL_BILLING_ADDR_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_ACCT_DUAL_BILLING_ADDR_HIST.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_ACCT_DUAL_BILLING_ADDR_HIST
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
#  1.0        Kanokwan R.        2020-09-21       Initial Version
#  2.0        Sunisa N.          2022-08-26       Add column TMBN_CD,TMBM_NM
#  ---------------------------------------------------------------------
########################################################################*/

/* --------------------------
   --- PROCESS DUAL BILL
-----------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DUAL_BILL ON COMMIT PRESERVE ROWS AS 
(
SELECT DUAL_ADDR.SCND_CUST_NUMB AS ACCT_ID
      ,DUAL_ADDR.ADR1 AS ADDR_LINE1
      ,DUAL_ADDR.ADR2 AS ADDR_LINE2
      ,'-99' AS ADDR_LINE3
      ,DUAL_ADDR.ADDR_POST_CODE||'-'||DUAL_ADDR.PSCD_SEQN_NUMB AS AMPR_CD
      ,CS_PSCD.AMPR_DESC AS AMPR_NM
      ,CS_PSCD.PVNC_CODE AS PVNC_CD
      ,CS_PVNC.PVNC_DESC AS PVNC_NM
      ,DUAL_ADDR.ADDR_POST_CODE AS PSTL_CD
      ,DUAL_ADDR.PSCD_SEQN_NUMB AS PSTL_CD_SQNC
      ,DUAL_ADDR.CNTY_CODE AS CNTRY_CD
      ,CS_CNTY.CNTY_DESC AS CNTRY_NM
      ,NULL AS REGN_CD --wait to table MAST_REGION
      ,NULL AS REGN_NM --wait to table MAST_REGION
      ,DUAL_ADDR.SUBR_NUMB AS MBL_NMBR
	  ,'Dual' AS ACCT_CTGRY
	  ,CASE WHEN DUAL_ADDR.ADDR_TYPE = '02' THEN 'MAILING ADDRESS'
            WHEN DUAL_ADDR.ADDR_TYPE = '04' THEN 'WRITEOFF ADDRESS'
       END AS ADDR_TYP
      ,CASE WHEN BILLING_ADDR.ACCT_ID IS NULL THEN DUAL_ADDR.CRTD_DTTM 
            ELSE DUAL_ADDR.LAST_CHNG_DTTM 
       END AS RCRD_STRT_DT
	  ,DUAL_ADDR.FILE_NAME AS FILE_NAME
	  ,DUAL_ADDR.FILE_DATE AS FILE_DATE
 	   
FROM ${DB_ODS}.DWO_CCB_CS_DUAL_ADDR DUAL_ADDR

LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST
ON CS_CUST.CUST_NUMB = DUAL_ADDR.CUST_NUMB

LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_CS_PSCD  
            WHERE FILE_DATE = ( SELECT MAX(FILE_DATE) FROM DTPVTO.DIM_CCB_CS_PSCD )          
            ) AS CS_PSCD
ON DUAL_ADDR.ADDR_POST_CODE = CS_PSCD.POST_CODE
AND DUAL_ADDR.PSCD_SEQN_NUMB = CS_PSCD.PSCD_SEQN_NUMB
AND DUAL_ADDR.CNTY_CODE = CS_PSCD.CNTY_CODE

LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_CS_PVNC  
            WHERE FILE_DATE = ( SELECT MAX(FILE_DATE) FROM DTPVTO.DIM_CCB_CS_PVNC )          
            ) AS CS_PVNC
ON  CS_PSCD.CNTY_CODE = CS_PVNC.CNTY_CODE
AND CS_PSCD.PVNC_CODE = CS_PVNC.PVNC_CODE

LEFT JOIN ${DB_BASE}.DWR_ACCT_DUAL_BILLING_ADDR_HIST BILLING_ADDR
ON BILLING_ADDR.ACCT_ID = DUAL_ADDR.CUST_NUMB 

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_CNTY CS_CNTY
ON DUAL_ADDR.CNTY_CODE = CS_CNTY.CNTY_CODE
AND CS_CNTY.FILE_DATE = '${DATE_DATE}'::DATE

--LEFT JOIN MAST_REGION
--ON CS_PSCD.PVNC_CODE = MAST_REGION.PVNC_CODE

WHERE DUAL_ADDR.ADDR_TYPE =  '02'
AND DUAL_ADDR.FILE_DATE = '${DATE_DATE}'::DATE 
ORDER BY DUAL_ADDR.SCND_CUST_NUMB,DUAL_ADDR.ADDR_TYPE
)
SEGMENTED BY HASH(ACCT_ID,ADDR_TYP) ALL NODES KSAFE 1;

SELECT ANALYZE_STATISTICS ('TEMP_DUAL_BILL');

/*
--------------------------
--- Get Tumbon Name
--------------------------
*/
SELECT RELEASE_JVM_MEMORY();
CREATE LOCAL TEMPORARY TABLE TEMP_ADDR_PRE ON COMMIT PRESERVE ROWS AS
(
SELECT ACCT_ID
      ,ADDR_TYP
      ,REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(
       CASE WHEN PVNC_NM <> 'กรุงเทพมหานคร'
            THEN REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(' '||COALESCE(${DB_BASE}.SECUREACCESS('UNICODE', TRIM(ADDR_LINE2)),''),'[[:space:]]+',' ')
                 ,' ต ',' ต.'),' อ ',' อ.'),'\. ','.'),' อ\.',' อำเภอ'),'อำเภอ',' อำเภอ'),' ม\.',' หมู่'),' ซ\.',' ซอย'),' ถ\.',' ถนน')
                 ,' ต\.',' ตำบล'),'ตำบล',' ตำบล'),'ตำบล ','ตำบล'),' แขวง ',' ตำบล'),' เขต ',' อำเภอ'),' แขวง',' '),'[$|&|#|(|)|.]',' ')
            ELSE REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(' '||COALESCE(${DB_BASE}.SECUREACCESS('UNICODE', TRIM(ADDR_LINE2)),''),'[[:space:]]+',' ')
                 ,' ต ',' ต.'),' อ ',' อ.'),'\. ','.'),' อ\.',' เขต'),'อำเภอ','เขต'),'เขต',' เขต'),' ม\.',' หมู่'),' ซ\.',' ซอย'),' ถ\.',' ถนน')
                 ,' ต\.',' แขวง'),'ตำบล','แขวง'),'แขวง',' แขวง'),'แขวง\.','แขวง'),'แขวง ','แขวง'),'[$|&|#|(|)|.]',' ')
       END,'[[:space:]]+',' '),'ตำบลตำบล','ตำบล'),'แขวงแขวง','แขวง'),'.*\ ซอย',' ซอย') ,'.*\ ถนน',' ถนน')||' '||
       REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(
       CASE WHEN PVNC_NM <> 'กรุงเทพมหานคร'
            THEN REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(' '||COALESCE(${DB_BASE}.SECUREACCESS('UNICODE', TRIM(ADDR_LINE1)),''),'[[:space:]]+',' ')
                ,' ต ',' ต.'),' อ ',' อ.'),'\. ','.'),' อ\.',' อำเภอ'),'อำเภอ',' อำเภอ'),' ม\.',' หมู่'),' ซ\.',' ซอย'),' ถ\.',' ถนน')
                ,' ต\.',' ตำบล'),'ตำบล',' ตำบล'),'ตำบล ','ตำบล'),' แขวง ',' ตำบล'),' เขต ',' อำเภอ'),' แขวง',' '),'[$|&|#|(|)|.]',' ')
            ELSE REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
                 REGEXP_REPLACE(' '||COALESCE(${DB_BASE}.SECUREACCESS('UNICODE', TRIM(ADDR_LINE1)),''),'[[:space:]]+',' ')
                 ,' ต ',' ต.'),' อ ',' อ.'),'\. ','.'),' อ\.',' เขต'),'อำเภอ','เขต'),'เขต',' เขต'),' ม\.',' หมู่'),' ซ\.',' ซอย'),' ถ\.',' ถนน')
                 ,' ต\.',' แขวง'),'ตำบล','แขวง'),'แขวง',' แขวง'),'แขวง\.','แขวง'),'แขวง ','แขวง'),'[$|&|#|(|)|.]',' ')
       END,'[[:space:]]+',' '),'ตำบลตำบล','ตำบล'),'แขวงแขวง','แขวง'),'.*\ ซอย',' ซอย') ,'.*\ ถนน',' ถนน')||' ' AS ADDR_LINE
      ,CASE WHEN PVNC_NM <> 'กรุงเทพมหานคร'
             AND REPLACE(REPLACE(REPLACE(TRIM(AMPR_NM),'อ.','อำเภอ'),'กิ่งอำเภอ','อำเภอ'),'กิ่ง อำเภอ','อำเภอ')  NOT LIKE 'อำเภอ%'
            THEN 'อำเภอ'||TRIM(AMPR_NM)
            ELSE REPLACE(REPLACE(REPLACE(TRIM(AMPR_NM),'อ.','อำเภอ'),'กิ่งอำเภอ','อำเภอ'),'กิ่ง อำเภอ','อำเภอ')
       END AS AMPR_NM
      ,PVNC_NM
FROM  TEMP_DUAL_BILL

ORDER BY 1,2
)SEGMENTED BY HASH(ACCT_ID,ADDR_TYP) ALL NODES KSAFE 1 ;

SELECT RELEASE_JVM_MEMORY();

CREATE LOCAL TEMPORARY TABLE TEMP_TMBN_PRE ON COMMIT PRESERVE ROWS AS
(
SELECT
      PRE.*
     ,REPLACE(SPLIT_PART(
      CASE
           --WHEN ADDR_LINE LIKE '% ต.%'  THEN  REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(TRIM(ADDR_LINE),'[[:space:]]+',' '),'ต. ','ต.'),'.*ต\.','ต.')
           WHEN ADDR_LINE LIKE '% ตำบล%' THEN  REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(TRIM(ADDR_LINE),'[[:space:]]+',' '),'ตำบล ','ตำบล'),'.*ตำบล','ตำบล')
           WHEN ADDR_LINE LIKE '% แขวง%' THEN  REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(TRIM(ADDR_LINE),'[[:space:]]+',' '),'แขวง ','แขวง'),'.*แขวง','แขวง')
      END,' ',1),'ตำบล','')   AS CUT_TMBN_NM
     ,MAST.PROVINCE_CD||MAST.AMPHUR_CD||MAST.TUMBON_CD AS MAST_TMBN_CD
     ,CASE WHEN PVNC_NM ='กรุงเทพมหานคร' THEN MAST.TUMBON_TH ELSE 'ต.'||MAST.TUMBON_TH END AS MAST_TMBN_NM
FROM  TEMP_ADDR_PRE PRE
LEFT JOIN ${DB_AGG}.CLSTR_MAST MAST
ON  ( PRE.PVNC_NM = MAST.PROVINCE_TH
      OR UPPER(PRE.PVNC_NM) = MAST.PROVINCE_EN
    )
AND ( PRE.AMPR_NM = MAST.AMPHUR_TH
      OR UPPER(PRE.AMPR_NM) = MAST.AMPHUR_EN
      OR PRE.AMPR_NM||PRE.PVNC_NM  = MAST.AMPHUR_TH
      OR SPLIT_PART(REGEXP_REPLACE(PRE.AMPR_NM,'[$|&|#|(|-]',' '),' ',1) = MAST.AMPHUR_TH
      OR SPLIT_PART(REGEXP_REPLACE(PRE.AMPR_NM,'[$|&|#|(|-]',' '),' ',2) = MAST.AMPHUR_TH
    )
AND (    REGEXP_REPLACE(REGEXP_REPLACE(ADDR_LINE,' ตำบล',' '),' แขวง',' ')
         LIKE '% '||CASE WHEN PROVINCE_TH ='กรุงเทพมหานคร' THEN REPLACE(MAST.TUMBON_TH,'แขวง','') ELSE REPLACE(MAST.TUMBON_TH,'.','') END||' '||'%'
      OR REGEXP_REPLACE(REGEXP_REPLACE(ADDR_LINE,' ตำบล',' '),' แขวง',' ') LIKE '% '||MAST.TUMBON_EN||' '||'%'
      OR REGEXP_REPLACE(REGEXP_REPLACE(ADDR_LINE,' ตำบล',' '),' แขวง',' ') LIKE '% '||'ต.'||REPLACE(MAST.TUMBON_TH,'กระ','กะ') ||' '||'%'
      OR REGEXP_REPLACE(REGEXP_REPLACE(ADDR_LINE,' ตำบล',' '),' แขวง',' ') LIKE '% '||'ตำบล'||REPLACE(MAST.TUMBON_TH,'กระ','กะ')||' '||'%'
    )
LIMIT 1 OVER(PARTITION BY ACCT_ID,ADDR_TYP
ORDER BY
CASE WHEN REGEXP_INSTR(ADDR_LINE,' '||CASE WHEN PROVINCE_TH ='กรุงเทพมหานคร' THEN MAST.TUMBON_TH ELSE 'ตำบล'||REPLACE(MAST.TUMBON_TH,'.','') END||' ',1) >0
     THEN REGEXP_INSTR(ADDR_LINE,' '||CASE WHEN PROVINCE_TH ='กรุงเทพมหานคร' THEN MAST.TUMBON_TH ELSE 'ตำบล'||REPLACE(MAST.TUMBON_TH,'.','') END||' ',1)
     ELSE REGEXP_INSTR(REGEXP_REPLACE(REGEXP_REPLACE(ADDR_LINE,' ตำบล',' '),' แขวง',' ')
         ,' '||CASE WHEN PROVINCE_TH ='กรุงเทพมหานคร' THEN REPLACE(MAST.TUMBON_TH,'แขวง','') ELSE REPLACE(MAST.TUMBON_TH,'.','') END||' ',1) +1000
END
ASC)
)SEGMENTED BY HASH(ACCT_ID,ADDR_TYP) ALL NODES KSAFE 1 ;

/* ----------------------------------
   --- Process Dual Bill
-------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DUAL_BILL_T1 ON COMMIT PRESERVE ROWS AS 
SELECT DUAL_BILL.*
      ,TMBN.MAST_TMBN_CD AS TMBN_CD
      ,TMBN.MAST_TMBN_NM AS TMBN_NM

FROM TEMP_DUAL_BILL DUAL_BILL
/*
LEFT JOIN ( SELECT * 
            FROM ${DB_BASE}.DWR_ACCT_DUAL_BILLING_ADDR_HIST 
            WHERE ACCT_CTGRY = 'Dual' AND RCRD_END_DT = '9999-12-31 23:59:59' 
		  ) AS PREV
ON DUAL_BILL.ACCT_ID = PREV.ACCT_ID
AND ( PREV.ADDR_LINE1||PREV.ADDR_LINE2 <> DUAL_BILL.ADDR_LINE1||DUAL_BILL.ADDR_LINE2 OR PREV.MBL_NMBR  <> DUAL_BILL.MBL_NMBR ) 
*/
LEFT JOIN TEMP_TMBN_PRE TMBN
ON   DUAL_BILL.ACCT_ID = TMBN.ACCT_ID
AND  DUAL_BILL.ADDR_TYP = TMBN.ADDR_TYP
;

/* -------------------------------------------------------------
 --Insert/Update => DWR_ACCT_DUAL_BILLING_ADDR_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID 
,ADDR_LINE1
,ADDR_LINE2
,ADDR_LINE3
,TMBN_CD
,TMBN_NM
,AMPR_CD
,AMPR_NM
,PVNC_CD
,PVNC_NM
,PSTL_CD
,PSTL_CD_SQNC
,CNTRY_CD
,CNTRY_NM
,REGN_CD
,REGN_NM
,MBL_NMBR
,ACCT_CTGRY
,ADDR_TYP
,FILE_NAME
,FILE_DATE
,RCRD_STRT_DT
)
SELECT distinct 
       ACCT_ID 
      ,ADDR_LINE1
      ,ADDR_LINE2
      ,ADDR_LINE3
      ,TMBN_CD
      ,TMBN_NM
      ,AMPR_CD
      ,AMPR_NM
      ,PVNC_CD
      ,PVNC_NM
      ,PSTL_CD
      ,PSTL_CD_SQNC
      ,CNTRY_CD
      ,CNTRY_NM
      ,REGN_CD
      ,REGN_NM
      ,MBL_NMBR
      ,ACCT_CTGRY
      ,ADDR_TYP
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
	  
FROM TEMP_DUAL_BILL_T1 ;
