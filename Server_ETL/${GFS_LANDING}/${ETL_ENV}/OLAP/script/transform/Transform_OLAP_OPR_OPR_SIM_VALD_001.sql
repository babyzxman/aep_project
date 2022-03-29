/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_SIM_VALD
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table SIM_VALD
#
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  ---------------------------------------------------------------------
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_AREA        900
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_GRUP   8881
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_SPCL_TYPE   74187
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_SIM_VALD   31214842
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP       65821882
#  ---------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.SIM_VALD
#  ---------------------------------------------------------------------
#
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
#  1.1       Suebsakul A.          18-09-2020      Review & Revise
#  1.2       Maytavee J.           08-03-2022      Fix TELP_NUMB decryption issue 
#
########################################################################
***********************************************************************/

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMPORARY TABLE
---------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SIM_VALD ON COMMIT PRESERVE ROWS AS
    SELECT
        SIM_VALD.SEQN                            ,
--        SIM_VALD.TELP_NUMB                       ,
        DTPVTB.SECUREACCESS('Alphanumeric', SIM_VALD.TELP_NUMB) TELP_NUMB,
        SIM_VALD.CARD_NUMB                       ,
        RD.ALLC_TYPE                             ,
        RD.GOLD_TYPE                             ,
        RD.LIVE_FLAG                             ,
        RD.TELP_TYPE                             ,
        RD.AREA_CODE                             ,
        RD.AREA_DESC                             ,
        SIM_VALD.SPCL_TYPE                       ,
        RD_SPCL_TYPE.SPCL_DESC AS SPCL_TYPE_DESC ,
        SIM_VALD.TRNS_STTS                       ,
        SIM_VALD.EXPR_DATE                       ,
        SIM_VALD.CRTD_DTTM                       ,
        SIM_VALD.CRTD_BY                         ,
        SIM_VALD.LAST_CHNG_DTTM                  ,
        SIM_VALD.LAST_CHNG_BY                    ,
        RD.HLR AS HLR_CODE
    FROM
        ${DB_BASE}.DWR_CCB_RD_SIM_VALD SIM_VALD
        INNER JOIN
            (
                SELECT
                    RD_TELP.TELP_NUMB ,
                    RD_TELP.ALLC_TYPE ,
                    RD_TELP.GOLD_TYPE ,
                    RD_TELP.LIVE_FLAG ,
                    RD_TELP.TELP_TYPE ,
                    RD_TELP.AREA_CODE ,
                    RD_AREA.AREA_DESC ,
                    RD_IMSI_GRUP.HLR
                FROM
                    ( SELECT
                        TELP_NUMB ,
                        ALLC_TYPE ,
                        GOLD_TYPE ,
                        LIVE_FLAG ,
                        TELP_TYPE ,
                        AREA_CODE ,
                        IMSI_GRUP
                     FROM
                        ${DB_BASE}.DWR_CCB_RD_TELP
                     WHERE
                        LIVE_FLAG <> 'X'
                    ) RD_TELP
                    LEFT OUTER JOIN
                        (
                            SELECT  DISTINCT
                                AREA_CODE,
                                AREA_DESC
                            FROM
                                ${DB_ODS}.DIM_CCB_RD_AREA
                            WHERE
                                FILE_DATE = '${DATE_DATE}'
                        )
                        RD_AREA
                        ON RD_TELP.AREA_CODE = RD_AREA.AREA_CODE
                    LEFT OUTER JOIN
                        (
                            SELECT  DISTINCT
                                IMSI_GROUP,
                                HLR
                            FROM
                                ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP
                            WHERE
                                FILE_DATE = '${DATE_DATE}'
                        )
                        RD_IMSI_GRUP
                        ON RD_TELP.IMSI_GRUP = RD_IMSI_GRUP.IMSI_GROUP
            ) AS RD
            ON
                SIM_VALD.TELP_NUMB = RD.TELP_NUMB
        INNER JOIN
            (
                SELECT       DISTINCT
                    SPCL_TYPE,
                    SPCL_DESC
                FROM
                    ${DB_ODS}.DIM_CCB_RD_SPCL_TYPE
                WHERE
                    FILE_DATE = '${DATE_DATE}'
            )
            RD_SPCL_TYPE
            ON
                SIM_VALD.SPCL_TYPE = RD_SPCL_TYPE.SPCL_TYPE
    WHERE
        DATE_TRUNC('DAY',SIM_VALD.CRTD_DTTM)         = '${DATE_DATE}'::DATE
        OR DATE_TRUNC('DAY',SIM_VALD.LAST_CHNG_DTTM) = '${DATE_DATE}'::DATE;  -- 26,366  2021-01-17

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

-- Comment by G-Able
-- Feature on Framework 3.0
	UPDATE ${DB_OPR}.SIM_VALD 	  
	 SET TELP_NUMB = SRC.TELP_NUMB
	,CARD_NUMB = SRC.CARD_NUMB
	,ALLC_TYPE = SRC.ALLC_TYPE
	,GOLD_TYPE = SRC.GOLD_TYPE
	,LIVE_FLAG = SRC.LIVE_FLAG 
	,TELP_TYPE = SRC.TELP_TYPE
	,AREA_CODE = SRC.AREA_CODE
	,AREA_DESC = SRC.AREA_DESC
	,SPCL_TYPE = SRC.SPCL_TYPE
	,SPCL_TYPE_DESC = SRC.SPCL_TYPE_DESC
	,TRNS_STTS = SRC.TRNS_STTS
	,EXPR_DATE = SRC.EXPR_DATE
	,CRTD_DTTM = SRC.CRTD_DTTM
	,CRTD_BY = SRC.CRTD_BY
	,LAST_CHNG_DTTM = SRC.LAST_CHNG_DTTM
	,LAST_CHNG_BY = SRC.LAST_CHNG_BY
	,HLR_CODE = SRC.HLR_CODE
	,UPD_PROC_NAME = 'OPR_SIM_VALD'
	FROM  VOL_SIM_VALD SRC
WHERE SIM_VALD.SEQN = SRC.SEQN ;
-- ;

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

--DELETE ${TGTVWDB}.SIM_VALD
--WHERE CAST(CRTD_DTTM AS DATE) = DATE'${DATE_DATE}';

-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( SEQN               ,
        TELP_NUMB        ,
        CARD_NUMB        ,
        ALLC_TYPE        ,
        GOLD_TYPE        ,
        LIVE_FLAG        ,
        TELP_TYPE        ,
        AREA_CODE        ,
        AREA_DESC        ,
        SPCL_TYPE        ,
        SPCL_TYPE_DESC   ,
        TRNS_STTS        ,
        EXPR_DATE        ,
        CRTD_DTTM        ,
        CRTD_BY          ,
        LAST_CHNG_DTTM   ,
        LAST_CHNG_BY     ,
        HLR_CODE         ,
        REC_START_DT     ,
        REC_END_DT       ,
        BUSINESS_DATE
    )
SELECT
    SEQN                                        ,
--    DTPVTB.SECUREACCESS('Alphanumeric', TELP_NUMB) TELP_NUMB,
    TELP_NUMB                                   ,
    CARD_NUMB                                   ,
    ALLC_TYPE                                   ,
    GOLD_TYPE                                   ,
    LIVE_FLAG                                   ,
    TELP_TYPE                                   ,
    AREA_CODE                                   ,
    AREA_DESC                                   ,
    SPCL_TYPE                                   ,
    SPCL_TYPE_DESC                              ,
    TRNS_STTS                                   ,
    EXPR_DATE                                   ,
    CRTD_DTTM                                   ,
    CRTD_BY                                     ,
    LAST_CHNG_DTTM                              ,
    LAST_CHNG_BY                                ,
    HLR_CODE                                    ,
    '${DATE_DATE} 00:00:00' AS REC_START_DT     ,
    '9999-12-31 23:59:59'   AS REC_END_DT       ,
    '${DATE_DATE}'          AS BUSINESS_DATE
FROM
    VOL_SIM_VALD
WHERE
    DATE_TRUNC('DAY',CRTD_DTTM) = '${DATE_DATE}';  -- 226
