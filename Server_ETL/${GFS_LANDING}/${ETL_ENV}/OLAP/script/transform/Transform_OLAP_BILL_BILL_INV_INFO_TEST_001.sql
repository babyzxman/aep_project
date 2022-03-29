/* #######################################################################
#  Script        :  Transform_OLAP_BILL_BILL_INV_INFO_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Khachornpop Wongphakam
#  SA            :  Owat Sornprasom
#  Description   :  Transaction inter connection
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.TEMP_IC_CALLER_DAIL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  ${DB_BASE}
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Khachornpop W.        2020-10-26         Initial Version
#  1.1       Naruebej H.           2020-12-22         Tune: Table - VOL_MAP_INV_PMT_LAST_PMT change between inv_info and sub query xxx from left to inner join and Add PMT_ID to segmentation
#                                                         : Create sepalate info temp table from ${DB_BASE}.DEF_INV_ADJ table as VOL_INV_METH_CHNL and VOL_DEF_INV_AD table
#  1.2       Kanokwan R.           2021-08-19         Add Column in ${DB_AGG}.INV_INFO - FBB_AMNT,FBB_AMNT_EXC_VAT         
#  ---------------------------------------------------------------------
######################################################################## */
CREATE LOCAL TEMPORARY TABLE VOL_INV_3BB ON COMMIT PRESERVE ROWS AS (
SELECT VIC.INV_ID
      ,BUS.CHRG_AMT - BUS.DISC_AMT + BUS.TAX_AMT AS DFC_AMNT
      ,BUS.CHRG_AMT - BUS.DISC_AMT AS DFC_AMNT_EXC_VAT
	  
FROM  ${DB_COMMON}.BILL_T_INVOICE AS VIC

INNER JOIN ${DB_COMMON}.BILL_A_BILL_USAGE_SUMMARY_TEST AS BUS
ON         VIC.INV_ID = BUS.INV_ID
AND        BUS.USG_SRVC_TYPE_CD = '1826'

WHERE VIC.BUSINESS_DATE = DATE'${DATE_DATE}'
AND   VIC.INV_RSN_TYPE_CD NOT IN ('DIV')    /*Exclude: Debit note befor invoice*/
AND   VIC.INV_TYPE_CD IN ('0','1')  

GROUP BY 1,2,3
)SEGMENTED BY HASH(INV_ID) ALL NODES;


INSERT INTO ${DB_AGG}.INV_INFO_TEST
(         INV_ID
      ,HOST_INV_NUM
      ,INV_TYPE
      ,INV_MNTH
      ,INV_MNTH_VAL
      ,INV_DATE
      ,INV_DUE_DATE
      ,INV_STRT_DATE
      ,INV_END_DATE
      ,INV_RSN_TYPE
      ,INV_RSN_TYPE_DESC
      ,INV_RSN_GRP_CD
      ,INV_RSN_GRP_DESC
      ,INV_AMNT
      ,FBB_AMNT	  --- Add New column

      ,INV_AMNT_EXC_VAT
      ,FBB_AMNT_EXC_VAT	  --- Add New column

      ,BILL_TYPE
      ,BILL_CYCL
      ,SUBR_NUMB
      ,SBSCRPN_ID
      ,ACCT_ID
      ,SECN_CUST_NUMB
      ,PARTY_ID
      ,SUBR_TYPE_CD
      ,SUBR_TYPE_DESC
      ,AREA_CD
      ,AREA_DESC
      ,BLPD_CD
      ,BLPD_DESC
      ,PAID_FLAG
      ,DAY_ID
      ,COMP_CD
      ,COMP_SHRT_NM
      ,NO_OF_SUBR
      ,BILL_SHRE_FLAG
      ,INV_GNRTD_DT
      ,ACCT_CLASS_CD
      ,PROCESS_DATE
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
      ,EXECUTION_ID 
      ,PROCESS_NAME 
      ,DW_LAST_UPDATE_TIME
	  	  ,DFC_AMNT
		  	  ,DFC_AMNT_EXC_VAT
)
SELECT INV_ID
      ,NULL AS HOST_INV_NUM
      ,NULL AS INV_TYPE
      ,NULL AS INV_MNTH
      ,NULL AS INV_MNTH_VAL
      ,NULL AS INV_DATE
      ,NULL AS INV_DUE_DATE
      ,NULL AS INV_STRT_DATE
      ,NULL AS INV_END_DATE
      ,NULL AS INV_RSN_TYPE
      ,NULL AS INV_RSN_TYPE_DESC
      ,NULL AS INV_RSN_GRP_CD
      ,NULL AS INV_RSN_GRP_DESC
      ,NULL AS INV_AMNT
      ,NULL AS FBB_AMNT  --- Add New column

      ,NULL AS INV_AMNT_EXC_VAT
      ,NULL AS FBB_AMNT_EXC_VAT  --- Add New column

      ,NULL AS BILL_TYPE
      ,NULL AS BILL_CYCL
      ,NULL AS ACCS_METH_VAL
      ,NULL AS SBSCRPN_ID
      ,NULL AS ACCT_ID
      ,NULL AS SECN_CUST_NUMB
      ,NULL AS PARTY_ID
      ,NULL AS SUBR_TYPE_CD
      ,NULL AS SUBR_TYPE_DESC
      ,NULL AS AREA_CD
      ,NULL AS AREA_DESC
      ,NULL AS BLPD_CD
      ,NULL AS BLPD_DESC
      ,NULL AS PAID_FLAG
      ,NULL AS DAY_ID
      ,NULL AS COMP_CD
      ,NULL AS COMP_SHRT_NM
      ,NULL AS NO_OF_SUBR
      ,NULL AS BILL_SHRE_FLAG
      ,NULL AS INV_GNRTD_DT
      ,NULL AS ACCT_CLASS_CD
      ,CAST(CURRENT_TIMESTAMP AS TIMESTAMP(6)) AS PROCESS_DATE
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}' AS BUSINESS_DATE
      ,${EXECUTION_ID} AS EXECUTION_ID 
      ,'${PROCESS_NAME}' PROCESS_NAME 
      ,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME
	  	  ,DFC_AMNT
		  	  ,DFC_AMNT_EXC_VAT
	  
FROM  VOL_INV_3BB AS VOL
;