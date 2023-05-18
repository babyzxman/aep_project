/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_ESIM_ACTV
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table ESIM_ACTV
#  --------------------------------------------------------------------
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_CARD        353522940
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_PRFX   47532
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP        677152
#  SOURCE TABLE : DTPVTA_OPR.ESIM_ACTV          56969
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_GRUP   8632
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.ESIM_ACTV
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_TRG}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Chusakulchat R.       18-09-2020      Initial Version
#  1.1       Suebsakul A.          29-09-2020      Review SQL Statement
#  1.2       Chantanat M.          18-05-2023      CHANGE ALLC_TYPE E2 >> ALLC_TYPE = 'N' to  ALLC_TYPE IN ('A' , 'M', 'N')
########################################################################
***********************************************************************/

/**********************************
        DELETE TARGET TABLE
**********************************/
DELETE FROM ${DB_OPR}.ESIM_ACTV
WHERE CAST(ACTV_DATE AS DATE) = DATE'${DATE_DATE}';

/**********************************
 CREATE TEMP TABLE V_IMSI_PRFX_GRUP
**********************************/
CREATE LOCAL TEMPORARY TABLE V_IMSI_PRFX_GRUP ON COMMIT PRESERVE ROWS AS
      SELECT
            A.IMSI_PRFX,
            B.HLR
      FROM ( SELECT IMSI_PRFX, IMSI_GRUP, EXPR_DATE, EFFC_DATE
             FROM ${DB_ODS}.DIM_CCB_RD_IMSI_PRFX 
             WHERE FILE_DATE = '${DATE_DATE}'
             AND EFFC_DATE <= '${DATE_DATE}'
           ) A
      JOIN ( SELECT HLR, IMSI_GROUP
             FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP
             WHERE FILE_DATE = '${DATE_DATE}'
           ) B
        ON A.IMSI_GRUP      = B.IMSI_GROUP
        AND
           (
            A.EXPR_DATE IS NULL
            OR A.EXPR_DATE   >= '${DATE_DATE}'
           )
      GROUP BY 1,2;

/**********************************
 CREATE TEMP TABLE V_ESIM_ACTV
**********************************/
CREATE LOCAL TEMPORARY TABLE V_ESIM_ACTV ON COMMIT PRESERVE ROWS AS
SELECT
    CARD.CARD_NUMB                        AS CARD_NUMB ,
	CARD.IMSI_NUMB                        AS IMSI_NUMB ,
	IMSI_NUMB_1_8 			  			  AS IMSI_PRFX ,
    IMSI.HLR                              AS HLR       ,
    SUBSTR(IMSI.HLR , LENGTH(IMSI.HLR)-2) AS IMSI_GRP  ,
    CARD.LIVE_FLAG                        AS LIVE_FLAG ,
    CARD.ALLC_TYPE                        AS ALLC_TYPE ,
    CARD.DEAL_NUMB                        AS DEAL_NUMB ,
    CARD.CARD_TYPE                        AS CARD_TYPE ,
    TRIM(CARD.CARD_STYL)                  AS CARD_STYL ,
    CAST(CARD.CRTD_DTTM AS      DATE)     AS CRTD_DATE ,
    CAST(CARD.LAST_CHNG_DTTM AS DATE)     AS ACTV_DATE ,
    CARD.LAST_CHNG_BY                     AS ACTV_BY   ,
    CARD.DMMY_FLAG                        AS DMMY_FLAG ,
    TELP.GOLD_TYPE                        AS GOLD_TYPE ,
    TELP.TELP_NUMB                        AS SUBR_NUMB ,
    '${DATE_DATE} 00:00:00'               AS REC_START_DT,
    '9999-12-31 23:59:59'                 AS REC_END_DT,
    '${DATE_DATE}'                        AS BUSINESS_DATE
FROM ( SELECT   *
                ,SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', IMSI_NUMB),1,8) AS IMSI_NUMB_1_8
       FROM ${DB_BASE}.DWR_CCB_RD_CARD 
       WHERE
            LIVE_FLAG = 'Y'
        AND CARD_STYL IN ('E2' , 'E3')
        AND
            (
                (
                    CARD_STYL     = 'E2'
                    --AND ALLC_TYPE = 'N'
					AND ALLC_TYPE IN ('A' , 'M', 'N')  
                )
                OR
                (
                    CARD_STYL = 'E3'
                    AND ALLC_TYPE IN ('A' , 'M')
                )
            )
        AND CAST(LAST_CHNG_DTTM AS DATE) = DATE'${DATE_DATE}' 
     ) CARD
    LEFT OUTER JOIN
        V_IMSI_PRFX_GRUP IMSI
        ON
            CARD.IMSI_NUMB_1_8 = IMSI.IMSI_PRFX
    LEFT OUTER JOIN
        ${DB_BASE}.DWR_CCB_RD_TELP TELP
        ON
            CARD.CARD_NUMB     = TELP.CARD_NUMB
            AND TELP.LIVE_FLAG = 'Y'
    LEFT OUTER JOIN
        ${DB_OPR}.ESIM_ACTV TGT
        ON
            CARD.CARD_NUMB = TGT.CARD_NUMB
WHERE TGT.CARD_NUMB  IS NULL;


/**********************************
 INSERT TO TARGET TABLE
 **********************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( CARD_NUMB      ,
        IMSI_NUMB    ,
        IMSI_PRFX    ,
        HLR          ,
        IMSI_GRP     ,
        LIVE_FLAG    ,
        ALLC_TYPE    ,
        DEAL_NUMB    ,
        CARD_TYPE    ,
        CARD_STYL    ,
        CRTD_DATE    ,
        ACTV_DATE    ,
        ACTV_BY      ,
        DMMY_FLAG    ,
        GOLD_TYPE    ,
        SUBR_NUMB    ,
        REC_START_DT ,
        REC_END_DT   ,
        BUSINESS_DATE
    )
SELECT CARD_NUMB     ,
        DTPVTB.SECUREACCESS('Alphanumeric', IMSI_NUMB) IMSI_NUMB,
        IMSI_PRFX    ,
        HLR          ,
        IMSI_GRP     ,
        LIVE_FLAG    ,
        ALLC_TYPE    ,
        DEAL_NUMB    ,
        CARD_TYPE    ,
        CARD_STYL    ,
        CRTD_DATE    ,
        ACTV_DATE    ,
        ACTV_BY      ,
        DMMY_FLAG    ,
        GOLD_TYPE    ,
        DTPVTB.SECUREACCESS('Alphanumeric', SUBR_NUMB) SUBR_NUMB,
        CAST(REC_START_DT AS TIMESTAMP) REC_START_DT,
        CAST(REC_END_DT AS TIMESTAMP) REC_END_DT,
        '${DATE_DATE}' AS BUSINESS_DATE
FROM V_ESIM_ACTV ;


