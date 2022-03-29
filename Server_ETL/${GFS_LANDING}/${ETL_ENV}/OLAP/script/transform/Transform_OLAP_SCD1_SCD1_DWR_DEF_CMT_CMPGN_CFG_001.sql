/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_DEF_MAPP_HOL_CHNL_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Sasipin  s.           	 21-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_DEF_MAPP_HOL_CHNL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --DELETE => DWR_DEF_MAPP_HOL_CHNL 
----------------------------------------------------------------*/
DELETE FROM ${DB_BASE}.DWR_DEF_CMT_CMPGN_CFG
WHERE exists 
    (       SELECT null
    		FROM ${DB_ODS}.DIM_DEF_CMT_CMPGN_CFG AS ODS
            WHERE ${DB_BASE}.DWR_DEF_CMT_CMPGN_CFG.CMPGN_CD = ODS.CMPGN_CD
            AND ${DB_BASE}.DWR_DEF_CMT_CMPGN_CFG.OFFER_CD = ODS.OFFER_CD
            AND COALESCE(${DB_BASE}.DWR_DEF_CMT_CMPGN_CFG.DVC_NAME,'') = COALESCE(ODS.DVC_NAME,'')
            AND COALESCE(${DB_BASE}.DWR_DEF_CMT_CMPGN_CFG.PKG_CD,'') = COALESCE(ODS.PKG_CD,'')
            AND ODS.FILE_DATE =  '${DATE_DATE}'::DATE);

/* -------------------------------------------------------------
 -------------PREPARE TEMP TABLE
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_ODS ON COMMIT PRESERVE ROWS AS 
SELECT * 
	,ROW_NUMBER() OVER (PARTITION BY CMPGN_CD,OFFER_CD,DVC_NAME,PKG_CD ORDER BY CMT_CRTD_DTTM DESC) AS ROW_N 
FROM ${DB_ODS}.DIM_DEF_CMT_CMPGN_CFG 
WHERE FILE_DATE = '${DATE_DATE}'::DATE;


/* -------------------------------------------------------------
 --Insert => DWR_DEF_MAPP_HOL_CHNL
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
 	CMPGN_SUB_TYPE
    , CMPGN_CD
    , OFFER_CD
    , CMPGN_PERIOD_END_DT
    , CMPGN_PERIOD_XDAY
    , ACT_FLAG
    , CONTACT_DT_FR
    , CONTACT_DT_TO
    , RESP_PERIOD_XDAY
    , RESP_DT_TO
    , AND_FLAG
    , PKG_CD
    , PKG_ACT
    , RFLL_AMT
    , TOT_RFLL_AMT
    , VC_AMT
    , TOT_VC_AMT
    , VC_ONET_AMT
    , TOT_VC_ONET_AMT
    , VC_ONET_DURN
    , TOT_VC_ONET_DURN
    , VC_DURN
    , TOT_VC_DURN
    , TOT_DATA_AMT
    , TOT_DATA_TM
    , TOT_DATA_KBYTE
    , TOT_VC_DATA_AMT
    , REVN_AMT
    , TOT_REVN_AMT
    , IDD_PREFX_DIALD
    , IDD_AMT
    , TOT_IDD_AMT
    , VC_FEE_FLAG
    , DATA_FEE_FLAG
    , HIT_RATE
    , USG_RESP
    , TOT_VC_RFLL_AMT
    , TOT_VC_ONET_RFLL_AMT
    , TOT_VC_ONET_DATA_AMT
    , TOT_DATA_RFLL_AMT
    , XDAY
    , TOT_XDAY
    , REPEAT_FLAG
    , CONTINUE_DAY
    , VC_FEE_AMT
    , TOT_VC_FEE_AMT
    , DATA_FEE_AMT
    , TOT_DATA_FEE_AMT
    , VC_DATA_FEE_AMT
    , TOT_VC_DATA_FEE_AMT
    , IR_VC_DURN
    , TOT_IR_VC_DURN
    , IR_DATA_MBYTE
    , TOT_IR_DATA_MBYTE
    , PRE_TO_POST_FLAG
    , DVC_NAME
    , DEFINITION_OF_TAKERS
    , COMMUNICATION_SCRIPT
    , ACCT_TYPE
    , CMT_CRTD_DTTM
    , CMT_LAST_CHNG_DTTM   
   
	, FILE_NAME
	, FILE_DATE
	, BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT 	
CMPGN_SUB_TYPE
    , CMPGN_CD
    , OFFER_CD
    , CMPGN_PERIOD_END_DT
    , CMPGN_PERIOD_XDAY
    , ACT_FLAG
    , CONTACT_DT_FR
    , CONTACT_DT_TO
    , RESP_PERIOD_XDAY
    , RESP_DT_TO
    , AND_FLAG
    , PKG_CD
    , PKG_ACT
    , RFLL_AMT
    , TOT_RFLL_AMT
    , VC_AMT
    , TOT_VC_AMT
    , VC_ONET_AMT
    , TOT_VC_ONET_AMT
    , VC_ONET_DURN
    , TOT_VC_ONET_DURN
    , VC_DURN
    , TOT_VC_DURN
    , TOT_DATA_AMT
    , TOT_DATA_TM
    , TOT_DATA_KBYTE
    , TOT_VC_DATA_AMT
    , REVN_AMT
    , TOT_REVN_AMT
    , IDD_PREFX_DIALD
    , IDD_AMT
    , TOT_IDD_AMT
    , VC_FEE_FLAG
    , DATA_FEE_FLAG
    , HIT_RATE
    , USG_RESP
    , TOT_VC_RFLL_AMT
    , TOT_VC_ONET_RFLL_AMT
    , TOT_VC_ONET_DATA_AMT
    , TOT_DATA_RFLL_AMT
    , XDAY
    , TOT_XDAY
    , REPEAT_FLAG
    , CONTINUE_DAY
    , VC_FEE_AMT
    , TOT_VC_FEE_AMT
    , DATA_FEE_AMT
    , TOT_DATA_FEE_AMT
    , VC_DATA_FEE_AMT
    , TOT_VC_DATA_FEE_AMT
    , IR_VC_DURN
    , TOT_IR_VC_DURN
    , IR_DATA_MBYTE
    , TOT_IR_DATA_MBYTE
    , PRE_TO_POST_FLAG
    , DVC_NAME
    , DEFINITION_OF_TAKERS
    , COMMUNICATION_SCRIPT
    , ACCT_TYPE
    , CMT_CRTD_DTTM
    , CMT_LAST_CHNG_DTTM


	, FILE_NAME
	, FILE_DATE
	, '${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_ODS 
WHERE ROW_N = 1;



































