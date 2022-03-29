/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_OPR_Load_CARD_RESV_SUMM_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CARD_RESV_SUMM
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DWO_CCB_RD_CARD          19,559,920  |  DWR_CCB_RD_CARD     351,602,930	       
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_GRUP	  9,130			    
#  SOURCE TABLE : DTPVTO.DWO_CCB_RD_TELP    	  40,256,618  | DWR_CCB_RD_TELP       777,152
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL          619,231     
#  SOURCE TABLE : DTPVTO.DIM_CCB_CS_PSCD          5,669,666
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_TELP_DMMY     508,640,000 | DWR_CCB_RD_TELP_DMMY  0
#  SOURCE TABLE : DTPVTB.DEF_PVNC_AREA   	      77
#  SOURCE TABLE : DTPVTA_OPR.CARD_RESV_SUMM       933
#  SOURCE TABLE : DTPVTB.DWB_IMSI_PRFX            865
#  SOURCE TABLE : DTPVTA_OPR.MAST_SPCL_TYPE       835
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DLRV_PCN      2,353,763
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.CARD_RESV_SUMM
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_OPR}   =  DTPVTC    	** TO DEV T3                     **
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
---- TEMP TARGET TABLE
-----------------------------------------
CREATE LOCAL TEMPORARY TABLE V_CARD_RESV_SUMM
(
        BLPD_TYPE  VARCHAR(20) NOT NULL,
        IMSI_GRUP  SMALLINT NOT NULL   ,
        HLR        VARCHAR(10) NOT NULL,
        CARD_STTS1 VARCHAR(50) NOT NULL,
        CARD_STTS2 VARCHAR(30) NOT NULL,
        CARD_TYPE  VARCHAR(2)          ,
        CARD_STYL  VARCHAR(2)          ,
        DMMY_FLAG  VARCHAR(1)          ,
        COMP_CODE  VARCHAR(2)          ,
        CARD_AMNT  INTEGER NOT NULL    ,
        CONSTRAINT V_CARD_RESV_SUMM_PK PRIMARY KEY (BLPD_TYPE ,IMSI_GRUP ,HLR ,CARD_STTS1 ,CARD_STTS2 ,CARD_TYPE ,CARD_STYL ,DMMY_FLAG ,COMP_CODE)
)ON COMMIT PRESERVE ROWS;

-- UNIQUE PRIMARY INDEX ( BLPD_TYPE ,IMSI_GRUP ,HLR ,CARD_STTS1 ,CARD_STTS2 ,CARD_TYPE ,CARD_STYL ,DMMY_FLAG ,COMP_CODE )

----  .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

---   END TRANSACTION;


---   BEGIN TRANSACTION;
-- CREATE LOCAL TEMPORARY TABLE V_CCB_RD_CARD ON COMMIT PRESERVE ROWS AS

DROP TABLE IF EXISTS ${DB_STAGE}.V_CCB_RD_CARD CASCADE;
CREATE TABLE ${DB_STAGE}.V_CCB_RD_CARD AS
	SELECT 	A.CARD_NUMB,
			A.IMSI_NUMB,
			A.LIVE_FLAG,
			A.ALLC_TYPE,
			A.CARD_STTS,
			A.DEAL_NUMB,
			A.CARD_TYPE,
			A.CARD_STYL,
			A.DMMY_FLAG
	FROM  ${DB_BASE}.DWR_CCB_RD_CARD A  ---  ${IMGVRDB}.IM_CCB_RD_CARD
	WHERE A.ALLC_TYPE IN ('M', 'N', 'A')
	AND A.LIVE_FLAG = 'N'
	AND A.CARD_STTS = '10';

---   .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
---  END TRANSACTION;


---  BEGIN TRANSACTION;

CREATE LOCAL TEMPORARY TABLE V_CCB_RD_IMSI ON COMMIT PRESERVE ROWS AS
	SELECT
		A.IMSI_PRFX ,
		B.IMSI_GROUP,
		B.HLR_CODE
	FROM
		${DB_BASE}.DWB_IMSI_PRFX A
		INNER JOIN
			${DB_OPR}.RD_IMSI_GRUP B
			on
				A.IMSI_GRP = B.IMSI_GROUP
	WHERE
		A.EFFCTV_DT <= (CAST('${DATE_DATE}' AS DATE) - 1)
		AND
		(
			A.EXPR_DT IS NULL
			OR A.EXPR_DT   >= (CAST('${DATE_DATE}' AS DATE) - 1)
		);

--  .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

--  END TRANSACTION;


--  BEGIN TRANSACTION;


-----------------------------------------------------------
-- 'Not Allocate - Not Live'
-- 'Not - Mapped'
-----------------------------------------------------------
INSERT INTO V_CARD_RESV_SUMM
	SELECT
		'Postpaid Normal'          BLPD_TYPE    ,
		HSH_IMSI_HLR.IMSI_GROUP AS IMSI_GRUP    ,
		HSH_IMSI_HLR.HLR_CODE                   ,
		'Not Allocate - Not Live' AS CARD_STTS1 ,
		'Not - Mapped'            AS CARD_STTS2 ,
		RD_CARD.CARD_TYPE                       ,
		RD_CARD.CARD_STYL                       ,
		RD_CARD.DMMY_FLAG                       ,
		CASE
			WHEN SUBSTR(RD_CARD.IMSI_PRFX,4,2) = '18'
				THEN '10'
			WHEN SUBSTR(RD_CARD.IMSI_PRFX,4,2) = '05'
				THEN '20'
				ELSE ''
		END      AS COMP_CODE ,
		COUNT(*) AS CARD_AMNT
	FROM
		V_CCB_RD_IMSI HSH_IMSI_HLR
		INNER JOIN
			(
				SELECT
					SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', A.IMSI_NUMB),1,8) IMSI_PRFX,
					A.*
				FROM
					${DB_STAGE}.V_CCB_RD_CARD A
				WHERE
					A.ALLC_TYPE = 'N'
			)
			RD_CARD
			ON
				RD_CARD.IMSI_PRFX = HSH_IMSI_HLR.IMSI_PRFX
	GROUP BY
		1,
		2,
		3,
		4,
		5,
		6,
		7,
		8,
		9;

---  .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

---  END TRANSACTION;


---  BEGIN TRANSACTION;

-----------------------------------------------------------
-- 'Not Allocate - Not Live'
-- 'Mapped'
-----------------------------------------------------------
INSERT INTO V_CARD_RESV_SUMM
	SELECT
		CASE
			WHEN INF_CARD_TELP.BLPD_CODE                 = '02'
				AND UPPER(TRIM(INF_CARD_TELP.TELP_TYPE)) = 'TEL'
				AND INF_CARD_TELP.RAPD_FLAG              = 'N'
				THEN 'Postpaid Normal'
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
		HSH_IMSI_HLR.HLR_CODE     ,
		'Not Allocate - Not Live' ,
		'Mapped'                  ,
		INF_CARD_TELP.CARD_TYPE   ,
		INF_CARD_TELP.CARD_STYL   ,
		INF_CARD_TELP.DMMY_FLAG   ,
		CASE
			WHEN SUBSTR(INF_CARD_TELP.IMSI_NUMB, 4, 2) = '18'
				THEN '10'
			WHEN SUBSTR(INF_CARD_TELP.IMSI_NUMB, 4, 2) = '05'
				THEN '20'
				ELSE ''
		END AS COMP_CODE ,
		COUNT(*)
	from
		(
			SELECT
				SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', A.IMSI_NUMB),1,8) AS IMSI_NUMB,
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
		4,
		5,
		6,
		7,
		8,
		9;

---  .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

---END TRANSACTION;



---  BEGIN TRANSACTION;
-----------------------------------------------------------
-- 'Allocate - Not Live - Mapped'
-- 'Mapped'
-----------------------------------------------------------
INSERT INTO V_CARD_RESV_SUMM
	SELECT
		CASE
			WHEN B.BLPD_CODE    = '02'
				AND B.TELP_TYPE = 'TEL'
				AND E.RAPD_FLAG = 'N'
				THEN 'Postpaid Normal'
			WHEN B.BLPD_CODE    = '02'
				AND B.TELP_TYPE = 'TEL'
				AND E.RAPD_FLAG = 'Y'
				THEN 'Postpaid Ready SIM'
			WHEN B.BLPD_CODE    = '02'
				AND B.TELP_TYPE = 'PRE'
				THEN 'Prepaid Normal'
			WHEN B.BLPD_CODE = '04'
				THEN 'IEC'
		END AS PROD                                 ,
		C.IMSI_GRP                                  ,
		D.HLR_CODE                                  ,
		'Allocate - Not Live - Mapped' AS allc_desc ,
		B.AREA_CODE                                 ,
		A.CARD_TYPE                                 ,
		A.CARD_STYL                                 ,
		A.DMMY_FLAG                                 ,
		A.COMP_CODE                                 ,
		COUNT(*) AS NCARD
	FROM
		(
			SELECT
				CARD_NUMB                         ,
				IMSI_NUMB                         ,
				SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', IMSI_NUMB),1,8) AS IMSI_PRFX,
				CARD_TYPE                         ,
				CARD_STYL                         ,
				DMMY_FLAG                         ,
				CASE
					WHEN SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', IMSI_NUMB),4,2) = '18'
						THEN '10'
					WHEN SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', IMSI_NUMB),4,2) = '05'
						THEN '20'
						ELSE
							''						
				END AS COMP_CODE
			FROM
				${DB_STAGE}.V_CCB_RD_CARD
			WHERE
				ALLC_TYPE = 'M'
		)
								A,
		${DB_BASE}.DWR_CCB_RD_TELP B, 
		${DB_BASE}.DWB_IMSI_PRFX   C, 
		${DB_OPR}.RD_IMSI_GRUP     D, 
		${DB_OPR}.MAST_SPCL_TYPE   E  
	WHERE
		A.CARD_NUMB     = B.CARD_NUMB
		AND A.IMSI_PRFX = C.IMSI_PRFX
		AND C.IMSI_GRP  = D.IMSI_GROUP
		AND B.SPCL_TYPE = E.SPCL_TYPE
		AND B.ALLC_TYPE = 'A'
		AND B.BLPD_CODE IN ('02'  , '04')
		AND B.TELP_TYPE IN ('TEL' , 'PRE')
		AND C.EFFCTV_DT <= (CAST('${DATE_DATE}' AS DATE) - 1)
		AND
		(
			C.EXPR_DT IS NULL
			OR C.EXPR_DT   >= (CAST('${DATE_DATE}' AS DATE) - 1)
		)
		AND B.DEAL_NUMB IS NOT NULL
	GROUP BY
		1,
		2,
		3,
		4,
		5,
		6,
		7,
		8,
		9;

---  .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

--- END TRANSACTION;



---  BEGIN TRANSACTION;
-----------------------------------------------------------
-- Allocate - Not Live - Not Reseverd
-----------------------------------------------------------
INSERT INTO V_CARD_RESV_SUMM
	SELECT
		CASE
			WHEN SUBSTR(rd_card.deal_numb, 7, 2) = '02'
				Then 'Postpaid Normal'
				Else 'IEC'
		END BLPD_TYPE                        ,
		HSH_IMSI_HLR.IMSI_GROUP              ,
		HSH_IMSI_HLR.HLR_CODE                ,
		'Allocate - Not Live - Not Reseverd' ,
		HSH_AREA_DEAL.AREA_CODE              ,
		RD_CARD.CARD_TYPE                    ,
		RD_CARD.CARD_STYL                    ,
		RD_CARD.DMMY_FLAG                    ,
		CASE
			WHEN SUBSTR(RD_CARD.XIMSI_NUMB, 4, 2) = '18'
				THEN '10'
			WHEN SUBSTR(RD_CARD.XIMSI_NUMB, 4, 2) = '05'
				THEN '20'
				ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				CARD_NUMB                           ,
				IMSI_NUMB                           ,
				SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', IMSI_NUMB),1,8) AS XIMSI_NUMB,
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
				WHERE
					RESV_STTS         = 'R'
					AND UN_RESV_DATE >= CAST('${DATE_DATE}' AS DATE)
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
					${DB_ODS}.DIM_CCB_RD_DEAL AS A
					INNER JOIN
						${DB_ODS}.DIM_CCB_CS_PSCD AS B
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
	WHERE
		HASH_RD_DLRV.CARD_NUMB IS NULL
	GROUP BY
		1,
		2,
		3,
		4,
		5,
		6,
		7,
		8,
		9;

--- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

--- END TRANSACTION;


--- BEGIN TRANSACTION;

-------------------------------------------------------------------
-- Pooling
-- Not Allocate - Not Live
-- Not - Mapped
-------------------------------------------------------------------
INSERT INTO V_CARD_RESV_SUMM
	SELECT
		'Pooling' BLPD_TYPE       ,
		HSH_IMSI_HLR.IMSI_GROUP   ,
		HSH_IMSI_HLR.HLR_CODE     ,
		'Not Allocate - Not Live' ,
		'Not - Mapped'            ,
		INF_RD_CARD.CARD_TYPE     ,
		INF_RD_CARD.CARD_STYL     ,
		INF_RD_CARD.DMMY_FLAG     ,
		CASE
			WHEN SUBSTR(INF_RD_CARD.XIMSI_NUMB,4,2) = '18'
				THEN '10'
			WHEN SUBSTR(INF_RD_CARD.XIMSI_NUMB,4,2) = '05'
				THEN '20'
				ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				A.CARD_NUMB                         ,
				A.IMSI_NUMB                         ,
				SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', A.IMSI_NUMB),1,8) AS XIMSI_NUMB,
				A.LIVE_FLAG                         ,
				A.ALLC_TYPE                         ,
				A.DEAL_NUMB                         ,
				A.CARD_TYPE                         ,
				A.CARD_STYL                         ,
				A.DMMY_FLAG
			FROM
				${DB_STAGE}.V_CCB_RD_CARD A
				INNER JOIN
					${DB_BASE}.DWR_CCB_RD_TELP_DMMY B
					ON
						A.CARD_NUMB=B.CARD_NUMB
			WHERE
				A.ALLC_TYPE = 'N'
		)
		INF_RD_CARD
		INNER JOIN
			V_CCB_RD_IMSI HSH_IMSI_HLR
			ON
				INF_RD_CARD.XIMSI_NUMB = HSH_IMSI_HLR.IMSI_PRFX
	GROUP BY
		1,
		2,
		3,
		4,
		5,
		6,
		7,
		8,
		9;

---.IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

---END TRANSACTION;



---BEGIN TRANSACTION;
-------------------------------------------------------------------
-- 'Pooling'
-- 'Not Allocate - Not Live'
-- 'Mapped'
-------------------------------------------------------------------
INSERT INTO V_CARD_RESV_SUMM
	SELECT
		'Pooling' BLPD_TYPE       ,
		HSH_IMSI_HLR.IMSI_GROUP   ,
		HSH_IMSI_HLR.HLR_CODE     ,
		'Not Allocate - Not Live' ,
		'Mapped'                  ,
		INF_CARD_TELP.CARD_TYPE   ,
		INF_CARD_TELP.CARD_STYL   ,
		INF_CARD_TELP.DMMY_FLAG   ,
		CASE
			WHEN SUBSTR(INF_CARD_TELP.XIMSI_NUMB,4,2) = '18'
				THEN '10'
			WHEN SUBSTR(INF_CARD_TELP.XIMSI_NUMB,4,2) = '05'
				THEN '20'
				ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				A.IMSI_NUMB                       ,
				SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', A.IMSI_NUMB),1,8) AS XIMSI_NUMB,
				A.ALLC_TYPE                       ,
				A.LIVE_FLAG                       ,
				A.CARD_STTS                       ,
				A.CARD_NUMB                       ,
				A.CARD_TYPE                       ,
				A.CARD_STYL                       ,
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
		1,
		2,
		3,
		4,
		5,
		6,
		7,
		8,
		9;

---.IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

---END TRANSACTION;


---BEGIN TRANSACTION;
-------------------------------------------------------------------
INSERT INTO V_CARD_RESV_SUMM
	SELECT
		'Pooling' BLPD_TYPE            ,
		B.IMSI_GRUP                    ,
		C.HLR_CODE                     ,
		'Allocate - Not Live - Mapped' ,
		B.AREA_CODE                    ,
		INF_CARD_TELP.CARD_TYPE        ,
		INF_CARD_TELP.CARD_STYL        ,
		INF_CARD_TELP.DMMY_FLAG        ,
		CASE
			WHEN SUBSTR(INF_CARD_TELP.XIMSI_NUMB,4,2) = '18'
				THEN '10'
			WHEN SUBSTR(INF_CARD_TELP.XIMSI_NUMB,4,2) = '05'
				THEN '20'
				ELSE ''
		END ,
		COUNT(*)
	FROM
		(
			SELECT
				A.IMSI_NUMB,
				SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', A.IMSI_NUMB),1,8) AS XIMSI_NUMB,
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
			${DB_OPR}.RD_IMSI_GRUP C
			ON
				C.IMSI_GROUP=B.IMSI_GRUP
	GROUP BY
		1,
		2,
		3,
		4,
		5,
		6,
		7,
		8,
		9;

-- And a.live_flag='N'  And a.card_stts='10'
-- ;

---.IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

---END TRANSACTION;

---BEGIN TRANSACTION;

---DELETE FROM ${TGTVWDB}.CARD_RESV_SUMM ;
/*WHERE (BLPD_TYPE
    ,IMSI_GRUP
    ,HLR
    ,CARD_STTS1
    ,CARD_STTS2
    ,CARD_TYPE
    ,CARD_STYL
    ,DMMY_FLAG
    ,COMP_CODE)
IN (SELECT BLPD_TYPE
    ,IMSI_GRUP
    ,HLR
    ,CARD_STTS1
    ,CARD_STTS2
    ,CARD_TYPE
    ,CARD_STYL
    ,DMMY_FLAG
    ,COMP_CODE
   FrOM V_CARD_RESV_SUMM)
;*/

---.IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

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
    V_CARD_RESV_SUMM;

---END TRANSACTION;

