/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_D_CARD
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CARD
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DWO_CCB_RD_CARD		18821199	| DTPVTB.DWR_CCB_RD_CARD		351602925
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_CARD_TYPE	2100		|
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL		583631		|
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_DETL	1401625		|
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_PRFX	47532		|
#  SOURCE TABLE : DTPVTO.DIM_CCB_SC_USER		5410663		| DTPVTB.DWR_CCB_SC_USER		0
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_GRUP	8632		|
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_TAC_BRNC	462			| DTPVTB.DWR_CCB_RD_TAC_BRNC	6
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_CARD_SRVC	102			|
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_CARD_STTS	328			|
#  SOURCE TABLE : DTPVTA_OPR.MAST_RD_CARD_STYL	0			|
#  SOURCE TABLE : DTPVTO.DIM_CCB_PY_LOCN_TYPE	1455		| DTPVTB.DWR_CCB_PY_LOCN_TYPE	15
#  SOURCE TABLE : DTPVTO.DIM_CCB_PY_LOCN		146931		|
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.CARD
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_OPR}   =  DTPVTC    	** TO DEV T3                     **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Ploykwan.N          22-09-2020      Initial Version
#  1.1       Chusakulchat.R      22-09-2020      Initial Version
#  2.0       Suebsakul.A         23-09-2020      Change statement for vertica
#
########################################################################
***********************************************************************/

-- Create Temp Table
CREATE LOCAL TEMPORARY TABLE V_RD_CARD ON COMMIT PRESERVE ROWS AS
	SELECT
		CARD.CARD_NUMB                      AS CARD_NUMB      ,
		CARD.IMSI_NUMB                      AS IMSI_NUMB      ,
		SUBSTR(CARD.IMSI_NUMB,1,8)          AS IMSI_PRFX      ,
		CARD.LIVE_FLAG                      AS LIVE_FLAG      ,
		CARD.ALLC_TYPE                      AS ALLC_TYPE      ,
		CARD.DEAL_NUMB                      AS DEAL_NUMB      ,
		TRIM(CARD.CARD_STTS)                AS CARD_STTS      ,
		CARD.CARD_TYPE                      AS CARD_TYPE      ,
		TRIM(CARD.CARD_STYL)                AS CARD_STYL      ,
		TRIM(CARD.CARD_SRVC)                AS CARD_SRVC      ,
		CARD.PIN_NUMB_1                     AS PIN_NUMB_1     ,
		CARD.PIN_NUMB_2                     AS PIN_NUMB_2     ,
		CARD.PUK_NUMB_1                     AS PUK_NUMB_1     ,
		CARD.PUK_NUMB_2                     AS PUK_NUMB_2     ,
		CARD.BTCH_NUMB                      AS BTCH_NUMB      ,
		CARD.CRTD_BY                        AS CRTD_BY        ,
		CARD.LAST_CHNG_BY                   AS LAST_CHNG_BY   ,
		COALESCE(CARD.DEAL_NUMB,'99999999') AS SECR_DEAL_NUMB ,
		CAST(CARD.CRTD_DTTM AS DATE)        AS CRTD_DATE      ,
		CARD.DMMY_FLAG                      AS DMMY_FLAG
	FROM
		${DB_BASE}.DWR_CCB_RD_CARD AS CARD
	WHERE
		DATE_TRUNC('DAY',CARD.LAST_CHNG_DTTM) = '${DATE_DATE}';

-- Create Temp Table
CREATE LOCAL TEMPORARY TABLE V_USER_LOCN ON COMMIT PRESERVE ROWS AS
    SELECT
        A.USER_CODE     ,
        A.LOCN_CODE     ,
        B.LOCN_NAME     ,
        B.LOCN_TYPE_CODE,
        B.BRNC_CODE
    FROM
        ${DB_BASE}.DWR_CCB_SC_USER A
        JOIN
            ${DB_BASE}.DWR_CCB_PY_LOCN B
            ON
                A.LOCN_CODE = B.LOCN_CODE
        JOIN
            ${DB_BASE}.DWR_CCB_RD_TAC_BRNC C
            ON
                B.BRNC_CODE = C.BRNC_CODE
        JOIN
            ${DB_BASE}.DWR_CCB_PY_LOCN_TYPE D
            ON
                B.LOCN_TYPE_CODE = D.LOCN_TYPE_CODE
    ;

-- Create Temp Table	
CREATE LOCAL TEMPORARY TABLE V_IMSI_PRFX_GRUP ON COMMIT PRESERVE ROWS AS
	SELECT
		A.IMSI_PRFX      ,
		A.IMSI_GRUP      ,
		A.DUMM_FLAG      ,
		B.HLR AS HLR_CODE,
		B.LONG_DESC
	FROM
		${DB_ODS}.DIM_CCB_RD_IMSI_PRFX AS A
		JOIN
			${DB_ODS}.DIM_CCB_RD_IMSI_GRUP AS B
			ON
				A.IMSI_GRUP      = B.IMSI_GROUP
				AND A.EFFC_DATE <= (CURRENT_DATE - 1)
				AND
				(
					EXPR_DATE IS NULL
					OR EXPR_DATE >= (CURRENT_DATE - 1)
				)
	GROUP BY
		1,
		2,
		3,
		4,
		5;

-- Create Temp Table
CREATE LOCAL TEMPORARY TABLE V_CARD_DEMG ON COMMIT PRESERVE ROWS AS 
	SELECT
		ROW_NUMBER () OVER () CARD_DEMG_KEY,
		A.CARD_SRVC                        ,
		A.LONG_DESC                        ,
		B.CARD_STTS                        ,
		B.LONG_DESC LONG_DESC1             ,
		C.CARD_STYL                        ,
		C.LONG_DESC LONG_DESC2
	FROM
		${DB_ODS}.DIM_CCB_RD_CARD_SRVC A,
		${DB_ODS}.DIM_CCB_RD_CARD_STTS B,
		${DB_ODS}.DIM_CCB_RD_CARD_STYL C 
	GROUP BY
		2,
		3,
		4,
		5,
		6,
		7;

-- Create Temp Table
CREATE LOCAL TEMPORARY TABLE V_TGT_CARD ON COMMIT PRESERVE ROWS AS
	SELECT
		CARD.*                                                     ,
		DEAL.DEAL_MAST                      AS DEAL_MAST           ,
		DEAL.DEAL_NAME                      AS DEAL_NAME           ,
		CARD_TYPE.LONG_DESC                 AS CARD_TYPE_DESC      ,
		CARD_DEMG.CARD_DEMG_KEY             AS CARD_DEMG_KEY       ,
		NULL                                AS ACTN_TYPE           ,
		PRFX_GRUP.HLR_CODE                  AS HLR_CODE            ,
		COALESCE(LOCN1.BRNC_CODE,'00')      AS SECR_BRNC_CRTD      ,
		COALESCE(LOCN2.BRNC_CODE,'00')      AS SECR_BRNC_CHNG      ,
		COALESCE(LOCN1.LOCN_CODE,'00000')   AS SECR_LOCN_CRTD      ,
		COALESCE(LOCN2.LOCN_CODE,'00000')   AS SECR_LOCN_CHNG      ,
		COALESCE(LOCN1.LOCN_TYPE_CODE,'00') AS SECR_LOCN_TYPE_CRTD ,
		COALESCE(LOCN2.LOCN_TYPE_CODE,'00') AS SECR_LOCN_TYPE_CHNG
	FROM
		V_RD_CARD AS CARD
		LEFT JOIN
			V_CARD_DEMG CARD_DEMG
			ON
				CARD.CARD_SRVC     = CARD_DEMG.CARD_SRVC
				AND CARD.CARD_STTS = CARD_DEMG.CARD_STTS
				AND CARD.CARD_STYL = CARD_DEMG.CARD_STYL
		LEFT JOIN
			V_USER_LOCN AS LOCN1
			ON
				CARD.CRTD_BY = LOCN1.USER_CODE
		LEFT JOIN
			V_USER_LOCN AS LOCN2
			ON
				CARD.LAST_CHNG_BY = LOCN2.USER_CODE
		LEFT JOIN
			(SELECT
				CARD_TYPE,
				LONG_DESC
			FROM
				${DB_ODS}.DIM_CCB_RD_CARD_TYPE
			GROUP BY
				CARD_TYPE,
				LONG_DESC) AS CARD_TYPE
			ON
				CARD.CARD_TYPE = CARD_TYPE.CARD_TYPE
		LEFT JOIN
			(SELECT
				DEAL_NUMB, DEAL_MAST
			FROM
				${DB_ODS}.DIM_CCB_RD_DEAL_DETL
			GROUP BY
				DEAL_NUMB, DEAL_MAST) AS DEAL_DETL
			ON
				CARD.DEAL_NUMB = DEAL_DETL.DEAL_NUMB
		LEFT JOIN
			(SELECT
				T.DEAL_MAST,
				T.DEAL_NAME
			FROM
				(
					SELECT
						DEAL_MAST,
						DEAL_NAME,
						ROW_NUMBER () OVER (PARTITION BY DEAL_MAST ORDER BY
											FILE_ID DESC) AS RN
					FROM
						${DB_ODS}.DIM_CCB_RD_DEAL
				) T
			WHERE
				T.RN = 1) AS DEAL
			ON
				DEAL_DETL.DEAL_MAST = DEAL.DEAL_MAST
		LEFT JOIN
			V_IMSI_PRFX_GRUP AS PRFX_GRUP
			ON
				CARD.IMSI_PRFX = PRFX_GRUP.IMSI_PRFX;

-- INSERT INTO READY to TARGET
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( CARD_NUMB             ,
        IMSI_NUMB           ,
        IMSI_PRFX           ,
        LIVE_FLAG           ,
        ALLC_TYPE           ,
        DEAL_NUMB           ,
        DEAL_MAST           ,
        DEAL_NAME           ,
        CARD_TYPE           ,
        CARD_TYPE_DESC      ,
        CARD_DEMG_KEY       ,
        PIN_NUMB_1          ,
        PIN_NUMB_2          ,
        PUK_NUMB_1          ,
        PUK_NUMB_2          ,
        BTCH_NUMB           ,
        ACTN_TYPE           ,
        HLR_CODE            ,
        CRTD_BY             ,
        LAST_CHNG_BY        ,
        SECR_DEAL_NUMB      ,
        SECR_BRNC_CRTD      ,
        SECR_BRNC_CHNG      ,
        SECR_LOCN_CRTD      ,
        SECR_LOCN_CHNG      ,
        SECR_LOCN_TYPE_CRTD ,
        SECR_LOCN_TYPE_CHNG ,
        CRTD_DATE           ,
        CARD_STYL           ,
        DMMY_FLAG           ,
        REC_START_DT        ,
        REC_END_DT          ,
        CTL_ID              ,
        INS_PROC_NAME       ,
        INS_TXF_BATCHID     ,
		BUSINESS_DATE
    )
SELECT
    CARD_NUMB                               ,
    IMSI_NUMB                               ,
    IMSI_PRFX                               ,
    LIVE_FLAG                               ,
    ALLC_TYPE                               ,
    DEAL_NUMB                               ,
    DEAL_MAST                               ,
    DEAL_NAME                               ,
    CARD_TYPE                               ,
    CARD_TYPE_DESC                          ,
    CARD_DEMG_KEY                           ,
    PIN_NUMB_1                              ,
    PIN_NUMB_2                              ,
    PUK_NUMB_1                              ,
    PUK_NUMB_2                              ,
    BTCH_NUMB                               ,
    ACTN_TYPE                               ,
    HLR_CODE                                ,
    CRTD_BY                                 ,
    LAST_CHNG_BY                            ,
    SECR_DEAL_NUMB                          ,
    SECR_BRNC_CRTD                          ,
    SECR_BRNC_CHNG                          ,
    SECR_LOCN_CRTD                          ,
    SECR_LOCN_CHNG                          ,
    SECR_LOCN_TYPE_CRTD                     ,
    SECR_LOCN_TYPE_CHNG                     ,
    CRTD_DATE                               ,
    CARD_STYL                               ,
    DMMY_FLAG                               ,
    '${DATE_DATE}'        AS REC_START_DT   ,
    '9999-12-31 23:59:59' AS REC_END_DT     ,
    '${CTL_ID}'           AS CTL_ID         ,
    '${PROCESS_NAME}'     AS INS_PROC_NAME  ,
    0                     AS INS_TXF_BATCHID,
    '${DATE_DATE}'        AS BUSINESS_DATE
FROM
    V_TGT_CARD;

