-- ======================================================================================================================
-- Script Name    : Transform_OLAP_BILL_BILL_FCT_MNTH_BILL_SUBR_001.sql
-- Project        : OLAP - BILLING
-- Area           : BILLING
-- Source table   :
--                :
--                :
--                :
--                :
--                :
--                :
--                :
--                :
-- Target table   :${DB_AGG}.FCT_MNTH_BILL_SUBR
-- Author         : Naruebej H.
-- Change History :
-- Change Date                           Changed By             Change Description
-- --------------------------------  ---------------------  ---------------------------------------------------------------------------------
-- 19/08/2014 : Create Version 1.0
-- 19/08/2021 : Create Version 1.1      Kanokwan R.        Modify Column FIX_PMT_AMT &  
--                                                         Add New Column in ${DB_AGG}.FCT_MNTH_BILL - FBB_AMT,FBB_TAX_AMT,FIX_PMT_FBB_AMT
--======================================================================================================================

CREATE LOCAL TEMPORARY TABLE VOL_BILL_STMT_CBS ON COMMIT PRESERVE ROWS AS
SELECT BSC.INV_ID
     ,BSC.INV_TYPE_CD
     ,SUM(CASE WHEN USG_SRVC_TYPE_CD = '1826' THEN BUSC.CHRG_AMT ELSE 0 END ) AS DFC_AMT
     ,SUM(CASE WHEN USG_SRVC_TYPE_CD = '1826' THEN BUSC.TAX_AMT ELSE 0 END ) AS DFC_TAX_AMT
     ,SUM(CASE WHEN BUSC.USG_SRVC_TYPE_CD NOT IN ('1826') THEN
     CASE WHEN DOM.USG_SRVC_PROD_ID IS NOT NULL AND COALESCE(DOM.CALL_NATION,'X') = 'Domestic' AND DOM.CALL_TYPE_CAT <> 'CPA applications'
                          AND COALESCE(DOM.CALL_TYPE_GRP,'X') <> 'RBT' AND BUSC.SUB_ACCT_TYPE_CD = '3000'
                     THEN ZEROIFNULL(BUSC.CHRG_AMT)
                     WHEN DOM.USG_SRVC_PROD_ID IS NULL AND (MP1.OFFER_ID IS NOT NULL OR MP2.PROD_ID IS NOT NULL) AND BUSC.SUB_ACCT_TYPE_CD = '3000'
                          AND BUSC.USG_SRVC_TYPE_CD NOT IN ('3940','3920','3941') 
                          AND (MP2.PACK_NM IS NULL OR UPPER(MP2.PACK_NM) NOT LIKE 'MULTI%SIM%')
                     THEN ZEROIFNULL(BUSC.CHRG_AMT)
                     ELSE 0 END
     ELSE 0 END) AS DOM_REVN_AMT
    ,SUM(CASE WHEN BUSC.USG_SRVC_TYPE_CD = '1826' THEN
     CASE WHEN DOM.USG_SRVC_PROD_ID IS NOT NULL AND COALESCE(DOM.CALL_NATION,'X') = 'Domestic' AND DOM.CALL_TYPE_CAT <> 'CPA applications'
                          AND COALESCE(DOM.CALL_TYPE_GRP,'X') <> 'RBT' AND BUSC.SUB_ACCT_TYPE_CD = '3000'
                     THEN ZEROIFNULL(BUSC.CHRG_AMT)
                     WHEN DOM.USG_SRVC_PROD_ID IS NULL AND (MP1.OFFER_ID IS NOT NULL OR MP2.PROD_ID IS NOT NULL) AND BUSC.SUB_ACCT_TYPE_CD = '3000'
                          AND BUSC.USG_SRVC_TYPE_CD NOT IN ('3940','3920','3941') 
                          AND (MP2.PACK_NM IS NULL OR UPPER(MP2.PACK_NM) NOT LIKE 'MULTI%SIM%')
                     THEN ZEROIFNULL(BUSC.CHRG_AMT)
                     ELSE 0 END
     ELSE 0 END) AS DOM_REVN_FBB_AMT	 
	 ,SUM(CASE WHEN BUSC.SUB_ACCT_TYPE_CD = '3000' AND (BUSC.CHRG_CBS_OFFER_ID BETWEEN 12997000 AND 12997999 OR BUSC.CHRG_CBS_OFFER_ID BETWEEN 21995000 AND 21999999)
                THEN ZEROIFNULL(BUSC.CHRG_AMT)+ ZEROIFNULL(BUSC.TAX_AMT) - ZEROIFNULL(BUSC.DISC_AMT)
                ELSE 0 END) AS FBB_AMT
	 ,SUM(CASE WHEN BUSC.SUB_ACCT_TYPE_CD = '3000' AND (BUSC.CHRG_CBS_OFFER_ID BETWEEN 12997000 AND 12997999 OR BUSC.CHRG_CBS_OFFER_ID BETWEEN 21995000 AND 21999999)
                THEN ZEROIFNULL(BUSC.TAX_AMT)
                ELSE 0 END) AS FBB_TAX_AMT								
	 ,SUM(CASE WHEN BUSC.SUB_ACCT_TYPE_CD = '3000'
               THEN ZEROIFNULL(BUSC.CHRG_AMT)+ ZEROIFNULL(BUSC.TAX_AMT) - ZEROIFNULL(BUSC.DISC_AMT) 
               ELSE 0 END) AS TOTL_BILL_AMT  
     ,SUM(CASE WHEN BUSC.SUB_ACCT_TYPE_CD = '3000'
               THEN ZEROIFNULL(BUSC.TAX_AMT)
               ELSE 0 END) AS TOTL_TAX_AMT 

FROM DTPVTC.BILL_T_INVOICE AS BSC

JOIN DTPVTC.BILL_A_BILL_USAGE_SUMMARY_TEST AS BUSC
ON  BSC.INV_ID = BUSC.INV_ID
AND BUSC.BILL_MNTH = ${PREV_MONTH_ID}
AND BUSC.BILL_CYCL = ${CYCLE_NO}

LEFT OUTER JOIN DTPVTA.MAPP_PACK AS MP1
ON  MP1.OFFER_ID = BUSC.CHRG_MAIN_OFFER_ID
AND REGEXP_LIKE(TRIM(MP1.SERV_TYPE), '^BB with pocket|^BB.* without pocket|^Combo with pocket|^Combo.* without pocket|^CUG|^FnF|^GPRS time based with pocket|^GPRS time based without pocket$|^GPRS volume based with pocket$|^GPRS volume based without pocket$|^Main Offer \(Postpaid\)|^Main Offer \(Prepaid\)|^MMS with pocket|^MMS without pocket|^Smart Content with pocket|^Smart Content without pocket|^SMS with pocket|^SMS without pocket|^Suspension package|^Voice with pocket|^Voice without pocket|^Wi-Fi with pocket|^Wi-Fi.* without pocket')

LEFT OUTER JOIN DTPVTA.MAPP_PACK AS MP2
ON  MP2.PROD_ID = BUSC.CHRG_SPLMNTRY_OFFER_ID
AND REGEXP_LIKE(TRIM(MP2.SERV_TYPE), '^BB with pocket|^BB.* without pocket|^Combo with pocket|^Combo.* without pocket|^CUG|^FnF|^GPRS time based with pocket|^GPRS time based without pocket$|^GPRS volume based with pocket$|^GPRS volume based without pocket$|^Main Offer \(Postpaid\)|^Main Offer \(Prepaid\)|^MMS with pocket|^MMS without pocket|^Smart Content with pocket|^Smart Content without pocket|^SMS with pocket|^SMS without pocket|^Suspension package|^Voice with pocket|^Voice without pocket|^Wi-Fi with pocket|^Wi-Fi.* without pocket')

LEFT OUTER JOIN DTPVTA.DIM_CALL_TYPE AS DOM
ON  DOM.USG_SRVC_PROD_ID = BUSC.USG_SRVC_TYPE_CD  
AND SRC_FLAG = 'U'

WHERE BSC.INV_TYPE_CD = '0'     
AND   BSC.BILL_TYPE_CD IN ('0','1','2')
AND   BSC.BILL_MNTH = ${PREV_MONTH_ID}
AND   BSC.BILL_CYCL = ${CYCLE_NO}
GROUP BY 1,2
;

truncate table DTPVTA.FCT_MNTH_BILL_SUBR_TEST;

INSERT INTO DTPVTA.FCT_MNTH_BILL_SUBR_TEST 
(      BILL_STMT_ID
      ,OFFER_ID
      ,DT
      ,HOST_INV_NUM
      ,MNTH_ID
      ,BILL_MNTH_VAL 
      ,SUBR_ID
      ,SBSCRPN_ID
      ,ACCT_ID
      ,INV_TYPE_CD
      ,BILL_TYPE_CD
      ,BILL_SHRE_FLAG
      ,COMP_CD
      ,COMP_SHRT_NM
      ,TOTL_BILL_AMT
	  ,FBB_AMT

      ,TOTL_TAX_AMT
	  ,FBB_TAX_AMT

      ,FIX_PMT_AMT
	  ,FIX_PMT_FBB_AMT
      ,MNLY_FEE_AMT
      ,ACTUAL_AMT
      ,POP_TO_PRE_AMT
      ,SPND_DISC_AMT
      ,CORP_DISC_AMT
      ,BIRTH_MNTH_DISC_AMT
      ,OTH_DISC_AMT
      ,BILL_CYCL
      ,FIX_PMT_AMT_MAIN
      ,ADVANCE_PAY_AMT
      ,DOM_REVN_AMT

      ,DOM_AVG3_REVN_AMT
      ,AVG3M_VC_DOM_MOU
      ,AVG3M_VC_ONNET_DOM_MOU
      ,AVG3M_VC_OFFNET_DOM_MOU
      ,AVG3M_DATA_VOL_DOM_MB
      ,AVG3M_DATA_TIME_DOM_MN
      ,MNTH1_ID
      ,MNTH1_VC_DOM_MOU
      ,MNTH1_DATA_VOL_DOM_MB
      ,MNTH2_ID
      ,MNTH2_VC_DOM_MOU
      ,MNTH2_DATA_VOL_DOM_MB
      ,MNTH3_ID
      ,MNTH3_VC_DOM_MOU
      ,MNTH3_DATA_VOL_DOM_MB
      ,USG_EXCESS_DOM_AMT
      ,USG_EXCESS_DOM_VC_AMT
      ,USG_EXCESS_DOM_DATA_AMT
      ,USG_EXCESS_DOM_SMS_AMT
      ,USG_EXCESS_DOM_MMS_AMT
      ,USG_EXCESS_DOM_OTH_AMT
      ,USG_EXCESS_IR_AMT
      ,USG_EXCESS_IDD_AMT
      ,INSTALL_DISC_AMT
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
      ,Process_name
      ,DW_LAST_UPDATE_TIME
	  	  ,DFC_AMT
		  	  ,DFC_TAX_AMT
			  	  ,DOM_REVN_FBB_AMT
)
SELECT VOL_BILL.INV_ID AS BILL_STMT_ID
      ,NULL AS OFFER_ID
      ,NULL AS DT
      ,NULL AS HOST_INV_NUM
      ,${MONTH_ID} AS MNTH_ID
      ,${MONTH_ID} AS MNTH_ID
      ,NULL AS SUBR_ID
      ,NULL AS SBSCRPN_ID
      ,NULL AS ACCT_ID
      ,CAST(INV_TYPE_CD AS INT) AS INV_TYPE_CD
      ,NULL AS BILL_TYPE_CD
      ,NULL AS BILL_SHRE_FLAG
      ,NULL AS COMP_CD
      ,NULL AS COMP_SHRT_NM
      ,VOL_BILL.TOTL_BILL_AMT
      ,VOL_BILL.FBB_AMT 

      ,VOL_BILL.TOTL_TAX_AMT
	  ,VOL_BILL.FBB_TAX_AMT 

      ,NULL AS FIX_PMT_AMT
      ,NULL AS FIX_PMT_FBB_AMT
      ,NULL AS MNLY_FEE_AMT
      ,NULL AS ACTUAL_AMT
      ,NULL AS POP_TO_PRE_AMT
      ,NULL AS SPND_DISC_AMT
      ,NULL AS CORP_DISC_AMT
      ,NULL AS BIRTH_MNTH_DISC_AMT
      ,NULL AS OTH_DISC_AMT
      ,NULL AS BILL_CYCL
      ,NULL AS FIX_PMT_AMT_MAIN
      ,NULL AS ADVANCE_PAY_AMT
      ,VOL_BILL.DOM_REVN_AMT

      ,NULL AS DOM_AVG3_REVN_AMT
      ,NULL AS AVG3M_VC_DOM_MOU
      ,NULL AS AVG3M_VC_ONNET_DOM_MOU
      ,NULL AS AVG3M_VC_OFFNET_DOM_MOU
      ,NULL AS AVG3M_DATA_VOL_DOM_MB
      ,NULL AS AVG3M_DATA_TIME_DOM_MN
      ,NULL AS MNTH1_ID
      ,NULL AS MNTH1_VC_DOM_MOU
      ,NULL AS MNTH1_DATA_VOL_DOM_MB
      ,NULL AS MNTH2_ID
      ,NULL AS MNTH2_VC_DOM_MOU
      ,NULL AS MNTH2_DATA_VOL_DOM_MB
      ,NULL AS MNTH3_ID
      ,NULL AS MNTH3_VC_DOM_MOU
      ,NULL AS MNTH3_DATA_VOL_DOM_MB
      ,NULL AS USG_EXCESS_DOM_AMT
      ,NULL AS USG_EXCESS_DOM_VC_AMT
      ,NULL AS USG_EXCESS_DOM_DATA_AMT
      ,NULL AS USG_EXCESS_DOM_SMS_AMT
      ,NULL AS USG_EXCESS_DOM_MMS_AMT
      ,NULL AS USG_EXCESS_DOM_OTH_AMT
      ,NULL AS USG_EXCESS_IR_AMT
      ,NULL AS USG_EXCESS_IDD_AMT
      ,NULL AS INSTALL_DISC_AMT
    ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS REC_START_DT 
    ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT 
    ,0 AS REC_DELETED_FLAG
    ,'0' AS CTL_ID
    ,'${PROCESS_NAME}' AS INS_PROC_NAME 
    ,0 AS INS_TXF_BATCHID 
    ,NULL AS UPD_PROC_NAME 
    ,NULL AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    ,${EXECUTION_ID} AS EXECUTION_ID
    ,'${PROCESS_NAME}' AS PROCESS_NAME
    ,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME
		  ,VOL_BILL.DFC_AMT
		  	  ,VOL_BILL.DFC_TAX_AMT
			  	  ,VOL_BILL.DOM_REVN_FBB_AMT
	  
FROM  VOL_BILL_STMT_CBS AS VOL_BILL
; 



