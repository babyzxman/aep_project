/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_CARD_REMN_DEAL
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table CARD_REMN_DEAL
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_CARD
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_PRFX
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_IMSI_GRUP
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_QOTA
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DLRV_PCN
#  SOURCE TABLE : DTPVTA_OPR.CARD
#  SOURCE TABLE : DTPVTA_OPR.DEAL_DETL
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.CARD_REMN_DEAL
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB            ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR        ** TO INSERT LOG TABLE T3        **
#      ${DB_OPR}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Ploykwan N.          03-03-2021      Initial Version
########################################################################
***********************************************************************/



/*----------- VOL_CARD_MAP -----------*/
CREATE LOCAL TEMPORARY TABLE VOL_CARD_MAP ON COMMIT PRESERVE ROWS AS
(
	SELECT  
	RT.CARD_NUMB, 
	RT.DEAL_NUMB, 
	RDQ.QOTA
    FROM ${DB_BASE}.DWR_CCB_RD_TELP AS RT
    INNER JOIN
    (   SELECT DEAL_NUMB, SUM(QOTA) AS QOTA
        FROM ${DB_ODS}.DIM_CCB_RD_DEAL_QOTA
		WHERE FILE_DATE = '${DATE_DATE}'
        GROUP BY DEAL_NUMB
    ) AS RDQ
    ON RT.DEAL_NUMB  = RDQ.DEAL_NUMB
    WHERE RT.LIVE_FLAG = 'N'
);



/*----------- VOL_CARD_RESV_STTS -----------*/
CREATE LOCAL TEMPORARY TABLE VOL_CARD_RESV_STTS ON COMMIT PRESERVE ROWS AS
(   SELECT    A.CARD_NUMB
			, A.DEAL_NUMB
			, A.RESV_STTS
	FROM
		(	SELECT *
			FROM ${DB_ODS}.DIM_CCB_RD_DLRV_PCN
			WHERE FILE_DATE = '${DATE_DATE}'
		)  A
		INNER JOIN
		(   SELECT CARD_NUMB, DEAL_NUMB , MAX(Cast(RESV_DATE AS DATE) )  RESV_DATE
			FROM ${DB_ODS}.DIM_CCB_RD_DLRV_PCN
			WHERE FILE_DATE = '${DATE_DATE}'
			GROUP BY CARD_NUMB, DEAL_NUMB 
		) B
		ON A.CARD_NUMB = B.CARD_NUMB
		AND A.DEAL_NUMB = B.DEAL_NUMB
		AND Cast(A.RESV_DATE AS DATE) = B.RESV_DATE
);



/*----------- VOL_RD_CARD -----------*/ --23min
CREATE LOCAL TEMPORARY TABLE VOL_RD_CARD ON COMMIT PRESERVE ROWS AS
(
	SELECT RD_CARD.CARD_NUMB
           ,  RD_CARD.DEAL_NUMB
           ,  RD_CARD.ALLC_TYPE
           ,  RD_CARD.LIVE_FLAG
		   , DTPVTB.SECUREACCESS('AlphaNumeric', RD_CARD.IMSI_NUMB) IMSI_NUMB 
    FROM ${DB_BASE}.DWR_CCB_RD_CARD RD_CARD
);


/*----------- RD_IMSI_PRFX -----------*/
CREATE LOCAL TEMPORARY TABLE RD_IMSI_PRFX ON COMMIT PRESERVE ROWS AS
(
SELECT IMSI_PRFX,IMSI_GRUP
FROM ${DB_ODS}.DIM_CCB_RD_IMSI_PRFX
WHERE FILE_DATE = '${DATE_DATE}'
);


/*----------- VOL_DEAL_QOTA -----------*/
CREATE LOCAL TEMPORARY TABLE VOL_DEAL_QOTA ON COMMIT PRESERVE ROWS AS
(
SELECT DEAL_NUMB, SUM(QOTA) AS QOTA
FROM ${DB_ODS}.DIM_CCB_RD_DEAL_QOTA
WHERE FILE_DATE = '${DATE_DATE}'
GROUP BY DEAL_NUMB

);


/*----------- VOL_RD_IMSI_GRUP -----------*/
CREATE LOCAL TEMPORARY TABLE VOL_RD_IMSI_GRUP ON COMMIT PRESERVE ROWS AS
(	SELECT HLR,IMSI_GROUP
	FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP
	WHERE FILE_DATE = '${DATE_DATE}'
);



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}  -- DTPVTC.CARD_REMN_DEAL
(
		CARD_NUMB 
        ,DEAL_NUMB
        ,DEAL_MAST 
        ,DEAL_NAME 
        ,DEAL_TYPE 
        ,DEAL_TYPE_DESC 
        ,BRNC_CODE 
        ,BRNC_DESC 
        ,MAP_QNTY 
        ,RESV_QNTY 
        ,NON_RESV_QNTY 
        ,QOTA 
        ,SECR_DEAL_NUMB 
        ,SECR_BRNC_CODE 
        ,CARD_TYPE 
        ,CARD_STYL 
        ,IMSI_PRFX 
        ,DMMY_FLAG 
        ,BUSINESS_DATE         
        ,EXECUTION_ID        
        ,PROCESS_NAME 
        ,DW_LAST_UPDATE_TIME

)
SELECT
         CARD.CARD_NUMB
        ,CARD.DEAL_NUMB
        ,DEAL.DEAL_MAST
        ,DEAL.DEAL_NAME
        ,DEAL.DEAL_TYPE
        ,DEAL.DEAL_TYPE_DESC
        ,DEAL.BRNC_CODE
        ,DEAL.BRNC_DESC
        ,CARD.MAP_QNTY
        ,CARD.RESV_QNTY
        ,CARD.NON_RESV_QNTY
        ,VOL_DEAL_QOTA.QOTA QOTA
        ,CARD.DEAL_NUMB   AS SECR_DEAL_NUMB
        ,DEAL.BRNC_CODE   AS SECR_BRNC_CODE
        ,CARD_A.CARD_TYPE
        ,CARD_A.CARD_STYL
        ,CARD_A.IMSI_PRFX
        ,CARD_A.DMMY_FLAG
        ,'${DATE_DATE}' BUSINESS_DATE         
        ,NULL EXECUTION_ID      
        ,NULL PROCESS_NAME        
        ,NULL DW_LAST_UPDATE_TIME 
FROM
(
        SELECT
                 CARD_REMN.CARD_NUMB
                ,CARD_REMN.DEAL_NUMB
                ,SUM(CARD_REMN.MAP_FLAG)     MAP_QNTY
                ,SUM(CARD_REMN.RESV_FLAG)        RESV_QNTY
                ,MAX(CARD_REMN.NON_RESV_FLAG)   AS NON_RESV_QNTY
        FROM(
                SELECT
                        RD_CARD.CARD_NUMB
                        ,  RD_CARD.DEAL_NUMB
                        ,  RD_CARD.ALLC_TYPE
                        ,  RD_CARD.LIVE_FLAG
                        ,  RD_IMSI_GRUP.HLR
                        ,  CASE WHEN RD_CARD.ALLC_TYPE = 'M' AND  VOL_CARD_MAP.CARD_NUMB  IS NOT NULL THEN 1 ELSE 0 END AS MAP_FLAG
                        ,  CASE WHEN RD_CARD.ALLC_TYPE = 'A' AND  VOL_CARD_RESV_STTS.RESV_STTS = 'R'  THEN 1 ELSE 0 END AS RESV_FLAG
                        ,  CASE WHEN (RD_CARD.ALLC_TYPE = 'A' AND  VOL_CARD_RESV_STTS.RESV_STTS = 'U' )
                                OR (RD_CARD.ALLC_TYPE = 'A' AND  VOL_CARD_RESV_STTS.CARD_NUMB IS NULL ) THEN 1 ELSE 0 END AS NON_RESV_FLAG
						, SUBSTR(RD_CARD.IMSI_NUMB,1,8) IMSI_NUMB 
                FROM VOL_RD_CARD RD_CARD 
                
				LEFT OUTER JOIN RD_IMSI_PRFX
                ON RD_CARD.IMSI_NUMB = RD_IMSI_PRFX.IMSI_PRFX
				
                LEFT OUTER JOIN VOL_RD_IMSI_GRUP RD_IMSI_GRUP
                ON RD_IMSI_PRFX.IMSI_GRUP = RD_IMSI_GRUP.IMSI_GROUP --- RD_IMSI_GRUP.IMSI_GRUP
				
                LEFT OUTER JOIN VOL_CARD_MAP
                ON RD_CARD.CARD_NUMB = VOL_CARD_MAP.CARD_NUMB
                AND RD_CARD.DEAL_NUMB = VOL_CARD_MAP.DEAL_NUMB

				LEFT OUTER JOIN VOL_CARD_RESV_STTS
				ON RD_CARD.CARD_NUMB = VOL_CARD_RESV_STTS.CARD_NUMB
				AND RD_CARD.DEAL_NUMB = VOL_CARD_RESV_STTS.DEAL_NUMB 
			) AS CARD_REMN
        GROUP BY CARD_NUMB, DEAL_NUMB
) CARD

LEFT OUTER JOIN VOL_DEAL_QOTA
ON CARD.DEAL_NUMB = VOL_DEAL_QOTA.DEAL_NUMB

LEFT OUTER JOIN ${DB_OPR}.DEAL_DETL  AS DEAL
ON CARD.DEAL_NUMB =  DEAL.DEAL_NUMB

LEFT JOIN
(       SELECT card_numb,deal_numb,card_type,card_styl,dmmy_flag,imsi_prfx
        FROM ${DB_OPR}.CARD
) CARD_A
ON CARD.CARD_NUMB = CARD_A.CARD_NUMB
AND CARD.DEAL_NUMB = CARD_A.DEAL_NUMB
;
