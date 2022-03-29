/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_CARD_RESV_SUMM
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CARD_RESV_SUMM
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_CARD     	  351602930	       
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_GRUP	  9130
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_PRFX	  63145	    
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP       	  777152
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL          619231     
#  SOURCE TABLE : DTPVTO.DIM_CCB_CS_PSCD          5669666
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP_DMMY  	  10220000
#  SOURCE TABLE : DTPVTB.DEF_PVNC_AREA   	      77
#  SOURCE TABLE : DTPVTA_OPR.CARD_RESV_SUMM       933
#  SOURCE TABLE : DTPVTA_OPR.MAST_SPCL_TYPE       835
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DLRV_PCN      2353763
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.CARD_RESV_SUMM
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_TRG}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Ploykwan.N          28-09-2020      Initial Version
#  1.1       Suebsakul.A         30-09-2020      Review
#
########################################################################
***********************************************************************/


-- BEGIN TRANSACTION;
-----------------------------------------
---- TEMP TARGET TABLE (PHYSICAL TEMP TABLE)
-----------------------------------------
--CREATE LOCAL TEMPORARY TABLE V_CARD_RESV_SUMM

DROP TABLE IF EXISTS ${DB_STAGE}.V_CARD_RESV_SUMM CASCADE;

CREATE TABLE ${DB_STAGE}.V_CARD_RESV_SUMM
(
        BLPD_TYPE  VARCHAR(20) NOT NULL,
        IMSI_GRUP  SMALLINT 			,
        HLR        VARCHAR(10) NOT NULL,
        CARD_STTS1 VARCHAR(50) NOT NULL,
        CARD_STTS2 VARCHAR(30)			,
        CARD_TYPE  VARCHAR(2)          ,
        CARD_STYL  VARCHAR(2)          ,
        DMMY_FLAG  VARCHAR(1)          ,
        COMP_CODE  VARCHAR(2)          ,
        CARD_AMNT  INTEGER NOT NULL    ,
        CONSTRAINT V_CARD_RESV_SUMM_PK PRIMARY KEY (BLPD_TYPE ,IMSI_GRUP ,HLR ,CARD_STTS1 ,CARD_STTS2 ,CARD_TYPE ,CARD_STYL ,DMMY_FLAG ,COMP_CODE)
);


---   BEGIN TRANSACTION;
-- CREATE LOCAL TEMPORARY TABLE V_CCB_RD_CARD ON COMMIT PRESERVE ROWS AS

DROP TABLE IF EXISTS ${DB_STAGE}.V_CCB_RD_CARD CASCADE;

CREATE TABLE ${DB_STAGE}.V_CCB_RD_CARD AS
	SELECT 	A.CARD_NUMB,
			DTPVTB.SECUREACCESS('AlphaNumeric', A.IMSI_NUMB) IMSI_NUMB,
			A.LIVE_FLAG,
			A.ALLC_TYPE,
			A.CARD_STTS,
			A.DEAL_NUMB,
			A.CARD_TYPE,
			A.CARD_STYL,
			A.DMMY_FLAG
	FROM  ${DB_BASE}.DWR_CCB_RD_CARD A  
	WHERE A.ALLC_TYPE IN ('M', 'N', 'A')
	AND A.LIVE_FLAG = 'N'
	AND A.CARD_STTS = '10';


CREATE LOCAL TEMPORARY TABLE V_CCB_RD_IMSI ON COMMIT PRESERVE ROWS AS
	SELECT
		A.IMSI_PRFX ,
		B.IMSI_GROUP,
		B.HLR
	FROM
		(
			SELECT IMSI_PRFX, IMSI_GRUP, EFFC_DATE, EXPR_DATE, FILE_DATE
			FROM ${DB_ODS}.DIM_CCB_RD_IMSI_PRFX
			WHERE FILE_DATE = '${DATE_DATE}'
			AND EFFC_DATE <= (CAST('${DATE_DATE}' AS DATE))
			AND
				(
					EXPR_DATE IS NULL
					OR EXPR_DATE   >= (CAST('${DATE_DATE}' AS DATE))
				)
		) A
		INNER JOIN
				(
					SELECT IMSI_GROUP, HLR ,FILE_DATE
					FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP
					WHERE FILE_DATE = '${DATE_DATE}'
				) B
		ON A.IMSI_GRUP = B.IMSI_GROUP;

-----------------------------------------------------------
-- 'Not Allocate - Not Live'
-- 'Not - Mapped'
-----------------------------------------------------------

INSERT INTO ${DB_STAGE}.V_CARD_RESV_SUMM
	SELECT
		'Postpaid Normal'          BLPD_TYPE    , 
		HSH_IMSI_HLR.IMSI_GROUP AS IMSI_GRUP    , 
		HSH_IMSI_HLR.HLR                  ,			
		'Not Allocate - Not Live' AS CARD_STTS1 ,
		'Not - Mapped'            AS CARD_STTS2 ,
		RD_CARD.CARD_TYPE                       ,
		RD_CARD.CARD_STYL                       ,
		RD_CARD.DMMY_FLAG                       ,
		CASE SUBSTR(RD_CARD.IMSI_PRFX,4,2)
			WHEN '18' THEN '10'
			WHEN '05' THEN '20'
			ELSE ''
		END  AS COMP_CODE 					,
		COUNT(*) AS CARD_AMNT
	FROM
		V_CCB_RD_IMSI HSH_IMSI_HLR
		INNER JOIN
			(
				SELECT
					SUBSTR(A.IMSI_NUMB,1,8) IMSI_PRFX,
					A.CARD_TYPE	,
					A.CARD_STYL	,
					A.DMMY_FLAG
				FROM
					${DB_STAGE}.V_CCB_RD_CARD A
				WHERE
					A.ALLC_TYPE = 'N'
			)
			RD_CARD
			ON
				RD_CARD.IMSI_PRFX = HSH_IMSI_HLR.IMSI_PRFX
	GROUP BY
		--1,
		2,
		3,
		--4,
		--5,
		6,
		7,
		8,
		9;


-----------------------------------------------------------
-- 'Not Allocate - Not Live'
-- 'Mapped' 1
-----------------------------------------------------------

INSERT INTO ${DB_STAGE}.V_CARD_RESV_SUMM
	SELECT
		CASE
			WHEN INF_CARD_TELP.BLPD_CODE                 = '02'
				AND UPPER(TRIM(INF_CARD_TELP.TELP_TYPE)) = 'TEL'
				AND INF_CARD_TELP.RAPD_FLAG              = 'N'
				THEN 'POSTPAID NORMAL'
			WHEN INF_CARD_TELP.BLPD_CODE                 = '02'
				AND UPPER(TRIM(INF_CARD_TELP.TELP_TYPE)) = 'TEL'
				AND INF_CARD_TELP.RAPD_FLAG              = 'Y'
				THEN 'Postpaid Ready SIM'
			WHEN INF_CARD_TELP.BLPD_CODE                 = '02'
				AND UPPER(TRIM(INF_CARD_TELP.TELP_TYPE)) = 'PRE'
				THEN 'Prepaid Normal'
				ELSE 'IEC'
		END BLPD_TYPE             ,
		HSH_IMSI_HLR.IMSI_GROUP   ,
		HSH_IMSI_HLR.HLR     	  ,
		'Not Allocate - Not Live' ,
		'Mapped'                  ,
		INF_CARD_TELP.CARD_TYPE   ,
		INF_CARD_TELP.CARD_STYL   ,
		INF_CARD_TELP.DMMY_FLAG   ,
		CASE SUBSTR(INF_CARD_TELP.IMSI_NUMB, 4, 2)
			WHEN '18' THEN '10'
			WHEN '05' THEN '20'
			ELSE ''
		END AS COMP_CODE ,
		COUNT(*)
	FROM
		(
			SELECT
				SUBSTR(A.IMSI_NUMB,1,8) AS IMSI_NUMB,
				A.ALLC_TYPE,
				A.LIVE_FLAG,
				A.CARD_STTS,
				B.DEAL_NUMB,
				B.BLPD_CODE,
				B.TELP_TYPE,
				A.CARD_NUMB,
				A.CARD_TYPE,
				A.CARD_STYL,
				A.DMMY_FLAG,
				C.RAPD_FLAG
			FROM
				${DB_STAGE}.V_CCB_RD_CARD A
				INNER JOIN
					${DB_BASE}.DWR_CCB_RD_TELP B
					ON
						A.CARD_NUMB = B.CARD_NUMB
				INNER JOIN
					${DB_OPR}.MAST_SPCL_TYPE C
					ON
						B.SPCL_TYPE = C.SPCL_TYPE
			WHERE
				A.ALLC_TYPE           = 'M'
				AND B.DEAL_NUMB IS NULL
				AND
				(
					B.BLPD_CODE    = '02'
					OR B.BLPD_CODE = '04'
				)
				AND
				(
					B.TELP_TYPE    = 'TEL'
					OR B.TELP_TYPE = 'PRE'
				)
		)
		AS INF_CARD_TELP
		LEFT JOIN
			V_CCB_RD_IMSI HSH_IMSI_HLR
			ON
				INF_CARD_TELP.IMSI_NUMB = HSH_IMSI_HLR.IMSI_PRFX
	GROUP BY
		1,
		2,
		3,
		--4,
		--5,
		6,
		7,
		8,
		9;


-----------------------------------------------------------
-- 'Allocate - Not Live - Mapped'
-- 'Mapped'  2
-----------------------------------------------------------

INSERT INTO ${DB_STAGE}.V_CARD_RESV_SUMM
	SELECT
		CASE
			WHEN B.BLPD_CODE 	= '02'
				AND B.TELP_TYPE = 'TEL'
				AND E.RAPD_FLAG = 'N'
				THEN 'POSTPAID NORMAL'
			WHEN B.BLPD_CODE 	= '02'
				AND B.TELP_TYPE = 'TEL'
				AND E.RAPD_FLAG = 'Y'
				THEN 'POSTPAID READY SIM'
			WHEN B.BLPD_CODE    = '02'
				AND B.TELP_TYPE = 'PRE'
				THEN 'Prepaid Normal'
			WHEN B.BLPD_CODE = '04'
				THEN 'IEC'
		END AS PROD                                 ,
		C.IMSI_GRUP                                 ,
		D.HLR	                                    ,
		'Allocate - Not Live - Mapped' AS allc_desc ,
		B.AREA_CODE                                 ,
		A.CARD_TYPE                                 ,
		A.CARD_STYL                                 ,
		A.DMMY_FLAG                                 ,
		IFNULL(A.COMP_CODE, '')    AS COMP_CODE   ,
		COUNT(*) AS NCARD
	FROM
		(
			SELECT
				CARD_NUMB                         ,
				IMSI_NUMB                         ,
				SUBSTR(IMSI_NUMB,1,8) AS IMSI_PRFX,
				CARD_TYPE                         ,
				CARD_STYL                         ,
				DMMY_FLAG                         ,
				CASE SUBSTR(IMSI_NUMB,4,2)
     				WHEN '18' THEN '10'
     				WHEN '05' THEN '20'
        			ELSE ''
    			END AS COMP_CODE
			FROM
				${DB_STAGE}.V_CCB_RD_CARD
			WHERE
				ALLC_TYPE = 'M'
		) A
		JOIN
		(
			SELECT CARD_NUMB, DEAL_NUMB, BLPD_CODE, TELP_TYPE, AREA_CODE, SPCL_TYPE, ALLC_TYPE
			FROM ${DB_BASE}.DWR_CCB_RD_TELP
			WHERE ALLC_TYPE = 'A'
				AND BLPD_CODE IN ('02'  , '04')
				AND TELP_TYPE IN ('TEL' , 'PRE')
				AND DEAL_NUMB IS NOT NULL
		)B
		ON A.CARD_NUMB     = B.CARD_NUMB
		JOIN
		(
			SELECT IMSI_PRFX, IMSI_GRUP, EFFC_DATE, EXPR_DATE, FILE_DATE
			FROM ${DB_ODS}.DIM_CCB_RD_IMSI_PRFX
			WHERE FILE_DATE = '${DATE_DATE}'
				AND EFFC_DATE <= (CAST('${DATE_DATE}' AS DATE))
				AND
				(
					EXPR_DATE IS NULL
					OR EXPR_DATE   >= (CAST('${DATE_DATE}' AS DATE))
				)
		)  C
		ON A.IMSI_PRFX = C.IMSI_PRFX

		JOIN
		(
			SELECT HLR, IMSI_GROUP
			FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP
			WHERE FILE_DATE = '${DATE_DATE}'
		) D
		ON C.IMSI_GRUP  = D.IMSI_GROUP

		JOIN ${DB_OPR}.MAST_SPCL_TYPE  E
		ON   B.SPCL_TYPE = E.SPCL_TYPE
		
	GROUP BY
		1,
		2,
		3,
		--4,
		5,
		6,
		7,
		8,
		9;

-----------------------------------------------------------
-- Allocate - Not Live - Not Reseverd 3
-----------------------------------------------------------

INSERT INTO ${DB_STAGE}.V_CARD_RESV_SUMM
	SELECT
		CASE SUBSTR(RD_CARD.DEAL_NUMB, 7, 2)
			WHEN '02' Then 'Postpaid Normal'
			Else 'IEC'
		END BLPD_TYPE                        ,
		HSH_IMSI_HLR.IMSI_GROUP              ,
		HSH_IMSI_HLR.HLR               ,
		'Allocate - Not Live - Not Reseverd' ,
		HSH_AREA_DEAL.AREA_CODE              ,
		RD_CARD.CARD_TYPE                    ,
		RD_CARD.CARD_STYL                    ,
		RD_CARD.DMMY_FLAG                    ,
		CASE SUBSTR(RD_CARD.XIMSI_NUMB, 4, 2)
			WHEN '18' THEN '10'
			WHEN '05' THEN '20'
			ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				CARD_NUMB                           ,
				IMSI_NUMB                           ,
				SUBSTR(IMSI_NUMB,1,8) AS XIMSI_NUMB ,
				LIVE_FLAG                           ,
				ALLC_TYPE                           ,
				DEAL_NUMB                           ,
				SUBSTR(DEAL_NUMB,1,5) XDEAL_NUMB    ,
				CARD_STTS                           ,
				CARD_TYPE                           ,
				CARD_STYL                           ,
				DMMY_FLAG
			FROM
				${DB_STAGE}.V_CCB_RD_CARD
			WHERE
				ALLC_TYPE = 'A'
		)
		RD_CARD
		LEFT JOIN
			(
				SELECT
					CARD_NUMB
				FROM
					${DB_ODS}.DIM_CCB_RD_DLRV_PCN
					WHERE RESV_STTS         = 'R'
					AND UN_RESV_DATE >= CAST('${DATE_DATE}' AS DATE)
					AND FILE_DATE = '${DATE_DATE}'
					AND CARD_NUMB IS NULL
				GROUP BY
					1
			)
			HASH_RD_DLRV
			ON
				RD_CARD.CARD_NUMB = HASH_RD_DLRV.CARD_NUMB
		LEFT JOIN
			(
				SELECT
					A.DEAL_MAST,
					C.AREA_CODE
				FROM
					(	SELECT
							DEAL_MAST	,
							CNTY_CODE	,
							POST_CODE	,
							PSCD_SEQN_NUMB
						FROM
							${DB_ODS}.DIM_CCB_RD_DEAL
						WHERE
							FILE_DATE = '${DATE_DATE}'
					) AS A
					INNER JOIN
						(	SELECT
								CNTY_CODE	,
								POST_CODE	,
								PSCD_SEQN_NUMB	,
								PVNC_CODE
							FROM
								${DB_ODS}.DIM_CCB_CS_PSCD
							WHERE
								FILE_DATE = '${DATE_DATE}'
						) AS B
						ON
							A.CNTY_CODE          = B.CNTY_CODE
							AND A.POST_CODE      = B.POST_CODE
							AND A.PSCD_SEQN_NUMB = B.PSCD_SEQN_NUMB
					INNER JOIN
						${DB_BASE}.DEF_PVNC_AREA AS C
						ON
							B.PVNC_CODE = C.PVNC_CODE
				GROUP BY
					1,
					2
			)
			HSH_AREA_DEAL
			ON
				RD_CARD.XDEAL_NUMB = HSH_AREA_DEAL.DEAL_MAST
		LEFT JOIN
			V_CCB_RD_IMSI HSH_IMSI_HLR
			ON
				RD_CARD.XIMSI_NUMB = HSH_IMSI_HLR.IMSI_PRFX
	GROUP BY
		1,
		2,
		3,
		--4,
		5,
		6,
		7,
		8,
		9;


-------------------------------------------------------------------
-- Pooling
-- Not Allocate - Not Live
-- Not - Mapped 4
-------------------------------------------------------------------

INSERT INTO ${DB_STAGE}.V_CARD_RESV_SUMM
	SELECT
		'Pooling' BLPD_TYPE       ,
		HSH_IMSI_HLR.IMSI_GROUP   ,
		HSH_IMSI_HLR.HLR     ,
		'Not Allocate - Not Live' ,
		'Not - Mapped'            ,
		INF_RD_CARD.CARD_TYPE     ,
		INF_RD_CARD.CARD_STYL     ,
		INF_RD_CARD.DMMY_FLAG     ,
		CASE SUBSTR(INF_RD_CARD.IMSI_NUMB,4,2)
			WHEN '18' THEN '10'
			WHEN '05' THEN '20'
			ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				A.CARD_NUMB                          ,
				A.IMSI_NUMB                          ,
				SUBSTR(A.IMSI_NUMB,1,8) AS XIMSI_NUMB,
				A.LIVE_FLAG                          ,
				A.ALLC_TYPE                          ,
				A.DEAL_NUMB                          ,
				A.CARD_TYPE                          ,
				A.CARD_STYL                          ,
				A.DMMY_FLAG
			FROM
				${DB_STAGE}.V_CCB_RD_CARD A
				INNER JOIN
					${DB_BASE}.DWR_CCB_RD_TELP_DMMY B
					ON
						A.CARD_NUMB=B.CARD_NUMB
			WHERE
				A.ALLC_TYPE = 'N'
		) INF_RD_CARD
		INNER JOIN
			V_CCB_RD_IMSI HSH_IMSI_HLR
			ON
				INF_RD_CARD.XIMSI_NUMB = HSH_IMSI_HLR.IMSI_PRFX
	GROUP BY
		--1,
		2,
		3,
		--4,
		--5,
		6,
		7,
		8,
		9;

-------------------------------------------------------------------
-- 'Pooling'
-- 'Not Allocate - Not Live'
-- 'Mapped'
-------------------------------------------------------------------

INSERT INTO ${DB_STAGE}.V_CARD_RESV_SUMM
	SELECT
		'Pooling' BLPD_TYPE       ,
		HSH_IMSI_HLR.IMSI_GROUP   ,
		HSH_IMSI_HLR.HLR    ,
		'Not Allocate - Not Live' ,
		'Mapped'                  ,
		INF_CARD_TELP.CARD_TYPE   ,
		INF_CARD_TELP.CARD_STYL   ,
		INF_CARD_TELP.DMMY_FLAG   ,
		CASE SUBSTR(INF_CARD_TELP.IMSI_NUMB,4,2)
			WHEN '18' THEN '10'
			WHEN '05'THEN '20'
			ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				A.IMSI_NUMB                       	,
				SUBSTR(A.IMSI_NUMB,1,8) AS XIMSI_NUMB,
				A.ALLC_TYPE                       	,
				A.LIVE_FLAG                       	,
				A.CARD_STTS                       	,
				A.CARD_NUMB                       	,
				A.CARD_TYPE                       	,
				A.CARD_STYL                       	,
				A.DMMY_FLAG
			FROM
				${DB_STAGE}.V_CCB_RD_CARD A
				INNER JOIN
					${DB_BASE}.DWR_CCB_RD_TELP_DMMY B
					ON
						A.CARD_NUMB=B.CARD_NUMB
			WHERE
				A.ALLC_TYPE           = 'M'
				AND A.DEAL_NUMB IS NULL
		)
		INF_CARD_TELP
		INNER JOIN
			V_CCB_RD_IMSI HSH_IMSI_HLR
			ON
				INF_CARD_TELP.XIMSI_NUMB = HSH_IMSI_HLR.IMSI_PRFX
	GROUP BY
		--1,
		2,
		3,
		--4,
		--5,
		6,
		7,
		8,
		9;

-----------------------------------------------------------------------------

INSERT INTO ${DB_STAGE}.V_CARD_RESV_SUMM
	SELECT
		'Pooling' BLPD_TYPE            ,
		B.IMSI_GRUP                    ,
		C.HLR                          ,
		'Allocate - Not Live - Mapped' ,
		B.AREA_CODE                    ,
		INF_CARD_TELP.CARD_TYPE        ,
		INF_CARD_TELP.CARD_STYL        ,
		INF_CARD_TELP.DMMY_FLAG        ,
		CASE SUBSTR(INF_CARD_TELP.IMSI_NUMB,4,2)
			WHEN '18' THEN '10'
			WHEN '05' THEN '20'
			ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				A.IMSI_NUMB,
				A.ALLC_TYPE,
				A.LIVE_FLAG,
				A.CARD_STTS,
				A.CARD_NUMB,
				A.CARD_TYPE,
				A.CARD_STYL,
				A.DMMY_FLAG
			FROM
				${DB_STAGE}.V_CCB_RD_CARD A
			WHERE
				A.ALLC_TYPE = 'A'
		)
		INF_CARD_TELP
		INNER JOIN
			${DB_BASE}.DWR_CCB_RD_TELP_DMMY B
			ON
				INF_CARD_TELP.CARD_NUMB=B.CARD_NUMB
		INNER JOIN
			(	SELECT
					HLR			,
					IMSI_GROUP
				FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP
				WHERE FILE_DATE = '${DATE_DATE}'
			)C
			ON
				C.IMSI_GROUP=B.IMSI_GRUP
	GROUP BY
		--1,
		2,
		3,
		--4,
		5,
		6,
		7,
		8,
		9;

--------------------------------------------------------------------------------------

-- DELETE FROM ${TGTVWDB}.CARD_RESV_SUMM ;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( BLPD_TYPE      ,
        IMSI_GRUP    ,
        HLR          ,
        CARD_STTS1   ,
        CARD_STTS2   ,
        CARD_TYPE    ,
        CARD_STYL    ,
        DMMY_FLAG    ,
        COMP_CODE    ,
        CARD_AMNT    ,
        REC_START_DT ,
        REC_END_DT   ,
        BUSINESS_DATE
    )
SELECT
    BLPD_TYPE                                     ,
    IMSI_GRUP                                     ,
    HLR                                           ,
    CARD_STTS1                                    ,
    CARD_STTS2                                    ,
    CARD_TYPE                                     ,
    CARD_STYL                                     ,
    DMMY_FLAG                                     ,
    COMP_CODE                                     ,
    CARD_AMNT                                     ,
    '${DATE_DATE} 00:00:00' AS REC_START_DT ,
    '9999-12-31 23:59:59'         AS REC_END_DT   ,
    '${DATE_DATE}'                AS BUSINESS_DATE
FROM
    ${DB_STAGE}.V_CARD_RESV_SUMM;


