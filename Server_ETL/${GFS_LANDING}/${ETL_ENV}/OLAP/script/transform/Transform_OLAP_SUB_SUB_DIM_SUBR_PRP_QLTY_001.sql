/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_SUBR_PRP_QLTY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_SUBR_PRP_QLTY.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.DIM_SUBR_PRP_QLTY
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
#  1.0		Nattawut K.	           25-02-2021	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_PRTNR ;

CREATE TABLE ${DB_STAGE}.VOL_PRTNR AS
(
        SELECT DISTINCT A.PRTNR_ID
               ,COALESCE(PRTNR_CHNL_SUB_TYPE,'Other') AS PRTNR_CHNL_SUB_TYPE
               ,B.DTR_CD
        FROM ${DB_AGG}.MAST_DMS_PRTNR_INFO AS A
	LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_HRCY AS B
	ON A.PRTNR_ID = B.PRTNR_ID
);
------------------------------------------------
SELECT COUNT(*) FROM ${DB_STAGE}.VOL_PRTNR ; 
------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_RFLL ;

CREATE TABLE ${DB_STAGE}.VOL_RFLL AS 
(
        SELECT SUBR_ID,
               SUM(COALESCE(NO_OF_RFLL,0) * COALESCE(RFLL_SELL_AMT,0)) RFLL_AMT
        FROM   ${DB_AGG}.FCT_DAIL_RFLL    RFLL
        LEFT JOIN ${DB_AGG}.DIM_RFLL_TYPE    DRFLL_T
        ON     RFLL.RFLL_TYPE_CD= DRFLL_T.RFLL_TYPE_CD
/* Refill >= 20 Baht in 10 Days after Activation */
        WHERE  RFLL_DT BETWEEN DATE'${DATE_DATE}' - 10 + 1 AND DATE'${DATE_DATE}'
        AND   (DRFLL_T.DIRECT_RFLL_FLG= 'Y' 
        OR     DRFLL_T.RFLL_TYPE_CD IN (8,9))
        GROUP BY    1
) ;
-----------------------------------------------------
SELECT COUNT(*) FROM ${DB_STAGE}.VOL_RFLL;
-----------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_SUBR_PRP ;

CREATE TABLE ${DB_STAGE}.VOL_SUBR_PRP AS 
SELECT SUBR.SUBR_ID,
        SUBR.SWTCH_ON_DT AS FIRST_SWTCH_ON_DT,
        AMSH.SUBR_NUMB AS MSISDN,
        CASE WHEN ACTIVATION_FLAG= 1 THEN 'A'
             WHEN PORT_IN_FLAG= 1 THEN 'P'
        END    ACTVN_FLG,
        --SUBR.CORP_FLAG,
        --SUBR.ACTVN_CLLCNTR_FLAG,
		SIM_SPCL.SPCL_TYPE_CD AS SIM_SPCL_TYPE_CD,
		SUBR.DMS_PRTNR_ID,
		SUBR.SWON_PRTNR_ID,
		SUBR.SIM_PROVNC_CD,
		SUBR.SIM_AMPHUR_CD,
		SUBR.SIM_TMBN_CD,
		SUBR.SWON_PROVNC_CD,
		SUBR.SWON_AMPHUR_CD,
		SUBR.SWON_TMBN_CD
        FROM ${DB_AGG}.DAIL_NET_ADD_SUBR SUBR
        INNER JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AMSH
        ON SUBR.CURR_SBSCRPN_ID = AMSH.SBSCRPN_ID
        AND SUBR.SWTCH_ON_DT = AMSH.SWON_DTTM::date 
        INNER JOIN ${DB_BASE}.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST SIM_SPCL
        ON AMSH.SUBR_NUMB = SIM_SPCL.MSISDN
        AND AMSH.SWON_DTTM BETWEEN  SIM_SPCL.RCRD_STRT_DT AND SIM_SPCL.RCRD_END_DT
        
/* get data 10 day for qty ,but get day -1 ,-2 ,-10 for location*/
        WHERE SUBR.SWTCH_ON_DT BETWEEN DATE'${DATE_DATE}'- 10 AND DATE'${DATE_DATE}'
        AND (ACTIVATION_FLAG= 1 OR PORT_IN_FLAG= 1)
        AND SUBR.ACCT_TYPE_CD= 0

        LIMIT 1 OVER (PARTITION BY SUBR.SUBR_ID ORDER BY AMSH.SUBR_NUMB DESC);

-----------------------------------------------------
SELECT COUNT(*) FROM ${DB_STAGE}.VOL_RFLL;
-----------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_MAIN ;

CREATE TABLE ${DB_STAGE}.VOL_MAIN AS 
 (
       SELECT DSUB_P.SUBR_ID,
              CASE WHEN COALESCE(DSUB_P.ACTVN_FLG,'#')= 'A' 
                        THEN CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
                                       THEN CASE WHEN LOCN.FRST_USG_DT IS NOT NULL
                                                      THEN LOCN.FRST_USG_PROVNC_CD
                                                 ELSE LOCN.L1W_PROVNC_CD
                                            END
                                  WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x')='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
                                       THEN CASE WHEN COALESCE(DSUB_P.SIM_PROVNC_CD,'-1') <> '-1'
                                                      THEN DSUB_P.SIM_PROVNC_CD
                                                 WHEN LOCN.FRST_USG_DT IS NOT NULL
                                                      THEN LOCN.FRST_USG_PROVNC_CD
                                                 WHEN LOCN.ACCT_TYPE_CD= 1
                                                      THEN LOCN.L4W_PROVNC_CD
                                                 WHEN LOCN.ACCT_TYPE_CD= 0
                                                      THEN LOCN.L1W_PROVNC_CD
                                            END      
                                  WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event')
                                       THEN CASE WHEN COALESCE(DSUB_P.SIM_PROVNC_CD,'-1') <> '-1'
                                                      THEN DSUB_P.SIM_PROVNC_CD
                                                 ELSE COALESCE(DSUB_P.SWON_PROVNC_CD,'-1')                                                   
                                            END                                   
                                  ELSE '-1' 
                             END 
                   ELSE COALESCE(DSUB_P.SWON_PROVNC_CD,'-1')
              END AS PROVNC_CD ,
              CASE WHEN COALESCE(DSUB_P.ACTVN_FLG,'#')= 'A' 
                        THEN CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
                                       THEN CASE WHEN LOCN.FRST_USG_DT IS NOT NULL
                                                      THEN LOCN.FRST_USG_AMPHUR_CD
                                                 ELSE LOCN.L1W_AMPHUR_CD
                                            END
                                  WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x')='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
                                       THEN CASE WHEN COALESCE(DSUB_P.SIM_AMPHUR_CD,'-1') <> '-1'
                                                      THEN DSUB_P.SIM_AMPHUR_CD
                                                 WHEN LOCN.FRST_USG_DT IS NOT NULL
                                                      THEN LOCN.FRST_USG_AMPHUR_CD
                                                 WHEN LOCN.ACCT_TYPE_CD= 1
                                                      THEN LOCN.L4W_AMPHUR_CD
                                                 WHEN LOCN.ACCT_TYPE_CD= 0
                                                      THEN LOCN.L1W_AMPHUR_CD
                                            END
                                  WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event')
                                       THEN CASE WHEN COALESCE(DSUB_P.SIM_PROVNC_CD,'-1') <> '-1'
                                                      THEN DSUB_P.SIM_AMPHUR_CD
                                                 ELSE COALESCE(DSUB_P.SWON_AMPHUR_CD,'-1')                                                   
                                            END
                                  ELSE '-1' 
                             END 
                   ELSE COALESCE(DSUB_P.SWON_AMPHUR_CD,'-1')
              END AS AMPHUR_CD,
              CASE WHEN COALESCE(DSUB_P.ACTVN_FLG,'#')= 'A' 
                        THEN CASE WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') NOT IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event','Van') 
                                       THEN CASE WHEN LOCN.FRST_USG_DT IS NOT NULL
                                                      THEN LOCN.FRST_USG_TMBN_CD
                                                 ELSE LOCN.L1W_TMBN_CD
                                            END
                                  WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x')='Van' OR COALESCE(PRTN.DTR_CD,PRTN2.DTR_CD,'x') IN ('50028118')  -- 50028118:SMART VAN PROJECT (FREE SIM PROJECT)
                                       THEN CASE WHEN COALESCE(DSUB_P.SIM_TMBN_CD,'-1') <> '-1'
                                                      THEN DSUB_P.SIM_TMBN_CD
                                                 WHEN LOCN.FRST_USG_DT IS NOT NULL
                                                      THEN LOCN.FRST_USG_TMBN_CD
                                                 WHEN LOCN.ACCT_TYPE_CD= 1
                                                      THEN LOCN.L4W_TMBN_CD
                                                 WHEN LOCN.ACCT_TYPE_CD= 0
                                                      THEN LOCN.L1W_TMBN_CD
                                            END
                                  WHEN COALESCE(PRTN.PRTNR_CHNL_SUB_TYPE,PRTN2.PRTNR_CHNL_SUB_TYPE,'x') IN ('Telesales','Key Account','Service Hall','dtac Center','Area Distribution','Event')
                                       THEN CASE WHEN COALESCE(DSUB_P.SIM_TMBN_CD,'-1') <> '-1'
                                                      THEN DSUB_P.SIM_TMBN_CD
                                                 ELSE COALESCE(DSUB_P.SWON_TMBN_CD,'-1')                                                   
                                            END
                                  ELSE '-1' 
                             END 
                   ELSE COALESCE(DSUB_P.SWON_TMBN_CD,'-1')
              END AS TMBN_CD
             ,LOCN.ACCT_CLASS_CD
             ,LOCN.COMP_CD
             ,CASE WHEN (CAST(LOCN.SWTCH_ON_DT AS DATE) - ( COALESCE(CAST(LOCN.PREV_DTAC_SWTCH_ON_DT AS DATE) ,CAST(LOCN.SWTCH_ON_DT AS DATE))) +1 )<= 90 
                        THEN 'Newbies'
                   ELSE 'Existing' 
              END AS AOU_SEG
             ,COALESCE(PRTN.PRTNR_ID,PRTN2.PRTNR_ID)    PRTNR_ID
             ,DSUB_P.MSISDN
             ,DSUB_P.FIRST_SWTCH_ON_DT
/* Refill >= 20 Baht in 10 Days after Activation OR SIM special type*/
             ,CASE WHEN COALESCE(RFLL.RFLL_AMT,0) >= 20 OR CTC.SPCL_TYPE_CD IS NOT NULL 
                        THEN DATE'${DATE_DATE}'
                   ELSE NULL
              END    QUALITY_DATE
             ,RFLL.RFLL_AMT
             ,TGT.SUBR_ID TGT_SUBR_ID
             --,COALESCE(DSUB_P.CORP_FLAG,'N') AS CORP_FLAG
             --,COALESCE(DSUB_P.ACTVN_CLLCNTR_FLAG,'N') AS ACTVN_CLLCNTR_FLAG
       FROM   ${DB_STAGE}.VOL_SUBR_PRP DSUB_P
       LEFT JOIN ${DB_AGG}.SNP_DAIL_SUBR_LOCN LOCN
       ON   DSUB_P.SUBR_ID= LOCN.SUBR_ID
       AND  DATE'${DATE_DATE}'= LOCN.DT
       LEFT JOIN ${DB_AGG}.DIM_SUBR_PRP_QLTY TGT
       ON   DSUB_P.SUBR_ID= TGT.SUBR_ID
       LEFT JOIN ${DB_STAGE}.VOL_RFLL RFLL
       ON   DSUB_P.SUBR_ID= RFLL.SUBR_ID
       LEFT JOIN ${DB_STAGE}.VOL_PRTNR PRTN
       ON   PRTN.PRTNR_ID= DSUB_P.DMS_PRTNR_ID
       LEFT JOIN ${DB_STAGE}.VOL_PRTNR PRTN2
       ON   PRTN2.PRTNR_ID= DSUB_P.SWON_PRTNR_ID
	   LEFT JOIN ${DB_ODS}.DIM_DEF_CLSTR_PROD_CODE AS CTC
	   ON  DSUB_P.SIM_SPCL_TYPE_CD = CTC.SPCL_TYPE_CD
	   AND CTC.FILE_DATE = DATE'${DATE_DATE}'
/* Refill >= 20 Baht in 10 Days after Activation */
       WHERE DSUB_P.FIRST_SWTCH_ON_DT BETWEEN DATE'${DATE_DATE}'- 10 + 1 AND DATE'${DATE_DATE}'
       --AND SNP_D.DT BETWEEN DATE'${DATE_DATE}'-25 AND DATE'${DATE_DATE}'
       --AND SNP_D.ACCT_TYPE_CD= '0'  /*Prepaid */
 )    ;
 
 UPDATE ${DB_AGG}.DIM_SUBR_PRP_QLTY
SET    RFLL_QLTY_DT = NULL
      ,UPD_PROC_NAME = 'SUB_DIM_SUBR_PRP_QLTY'
WHERE  CAST(RFLL_QLTY_DT AS DATE)= DATE'${DATE_DATE}';

    UPDATE ${DB_AGG}.DIM_SUBR_PRP_QLTY
    SET    RFLL_QLTY_DT = SRC.QUALITY_DATE
          ,RFLL_AMNT_QLTY = SRC.RFLL_AMT
          ,UPD_PROC_NAME = 'SUB_DIM_SUBR_PRP_QLTY'
    FROM   ${DB_STAGE}.VOL_MAIN SRC
    WHERE  DIM_SUBR_PRP_QLTY.SUBR_ID = SRC.SUBR_ID
    AND    COALESCE(RFLL_QLTY_DT,DATE'${DATE_DATE}' + 1) > DATE'${DATE_DATE}';


    UPDATE ${DB_AGG}.DIM_SUBR_PRP_QLTY
    SET    PROVNC_CD= COALESCE(SRC.PROVNC_CD,'-1')
          ,AMPHUR_CD= COALESCE(SRC.AMPHUR_CD,'-1')
          ,TMBN_CD= COALESCE(SRC.TMBN_CD,'-1')
          ,PRTNR_ID= SRC.PRTNR_ID
          ,UPD_PROC_NAME = 'SUB_DIM_SUBR_PRP_QLTY'
    FROM   ${DB_STAGE}.VOL_MAIN SRC
    WHERE  DIM_SUBR_PRP_QLTY.SUBR_ID = SRC.SUBR_ID
	AND	   SRC.FIRST_SWTCH_ON_DT = DATE'${DATE_DATE}' - 10 + 1
    AND    SRC.SUBR_ID IS NOT NULL;


 INSERT INTO ${DB_AGG}.DIM_SUBR_PRP_QLTY
 (
            SUBR_ID,
            PROVNC_CD ,
            AMPHUR_CD ,
            TMBN_CD,
            ACCT_CLASS_CD,
            COMP_CD,
            AOU_SEG,
            PRTNR_ID,
            MSISDN,
            SWTCH_ON_DT,
            RFLL_QLTY_DT,
            RFLL_AMNT_QLTY,
            --CORP_FLAG,
            --ACTVN_CLLCNTR_FLAG,
            REC_START_DT,
            REC_END_DT,
            REC_DELETED_FLAG,
            CTL_ID,
            INS_PROC_NAME,
            INS_TXF_BATCHID,
            UPD_PROC_NAME,
            UPD_TXF_BATCHID,
	    BUSINESS_DATE,
            EXECUTION_ID,
	    PROCESS_NAME,
	    DW_LAST_UPDATE_TIME
			
 )
SELECT      SUBR_ID,
            COALESCE(PROVNC_CD,'-1') ,
            COALESCE(AMPHUR_CD,'-1') ,
            COALESCE(TMBN_CD,'-1'),
            ACCT_CLASS_CD,
            COMP_CD,
            AOU_SEG,
            PRTNR_ID,
            MSISDN,
            FIRST_SWTCH_ON_DT,
            QUALITY_DATE,
            RFLL_AMT,
            --CORP_FLAG,
            --ACTVN_CLLCNTR_FLAG,
            CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT,
            CAST('9999-12-31 23:59:59' AS TIMESTAMP(0)) AS REC_END_DT,
            '0' AS REC_DELETED_FLAG,
            '0' AS CTL_ID,
            'SUB_DIM_SUBR_PRP_QLTY' AS INS_PROC_NAME,
            CAST(NULL AS INT) AS INS_TXF_BATCHID,
            NULL AS UPD_PROC_NAME,
            CAST(NULL AS INT) AS UPD_TXF_BATCHID,
            '${DATE_DATE}'::DATE AS BUSINESS_DATE,
            ${EXECUTION_ID}::INT AS EXECUTION_ID,
	    'SUB_DIM_SUBR_PRP_QLTY' AS PROCESS_NAME ,
	    CAST(CURRENT_TIMESTAMP AS TIMESTAMP(0)) AS DW_LAST_UPDATE_TIME 
			
			
FROM        ${DB_STAGE}.VOL_MAIN
WHERE       TGT_SUBR_ID IS NULL;