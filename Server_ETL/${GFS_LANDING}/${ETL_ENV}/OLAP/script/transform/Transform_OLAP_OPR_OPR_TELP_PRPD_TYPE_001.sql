/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_D_TELP_PRPD_TYPE
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table TELP_PRPD_TYPE
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_SIMD_VALD      
#  SOURCE TABLE : DTPVTB.DWR_CCB_CS_SUBR_PCN	        
#  SOURCE TABLE : DTPVTA_OPR.TELP_INFO          
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.TELP_PRPD_TYPE
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_AGG}   =  DTPVTA
#      ${DB_TRG}   =  DTPVTA_OPR    ** TO DEV T3                 **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Manthana T.           09-03-2021      Initail Script *Change from View to table*
########################################################################
***********************************************************************/


CREATE LOCAL TEMPORARY TABLE VOL_RD_SIMD_VALD ON COMMIT PRESERVE ROWS AS ( 
SELECT
		TELP_NUMB
		,CARD_NUMB
FROM  ${DB_BASE}.DWR_CCB_RD_SIMD_VALD   
WHERE TELP_NUMB IS NOT NULL AND CARD_NUMB IS NOT NULL
GROUP BY TELP_NUMB,CARD_NUMB
);

CREATE LOCAL TEMPORARY TABLE VOL_CS_SUBR_PCN ON COMMIT PRESERVE ROWS AS ( 
SELECT
		SUBR_NUMB
		,CAST(SWON_DTTM AS DATE) AS SWON_DATE
FROM ${DB_BASE}.DWR_CCB_CS_SUBR_PCN 
WHERE SUBR_STTS IN ('A' , 'S')
);

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( 
		TELP_NUMB
		,BLPD_CODE
		,PRPD_TYPE
		,PRPD_DESC
		,PRPD_FLAG
		,SWON_DATE
		,BUSINESS_DATE 
)
SELECT
		A.TELP_NUMB
		,A.BLPD_CODE
		,CASE WHEN B.TELP_NUMB IS NOT NULL AND B.CARD_NUMB IS NOT NULL  THEN 'P'
			WHEN B.TELP_NUMB IS NULL AND B.CARD_NUMB IS NULL   THEN  'N'
		END  AS PRPD_TYPE
		,CASE WHEN B.TELP_NUMB IS NOT NULL AND B.CARD_NUMB IS NOT NULL  THEN  'Prepaid Pooling'
			WHEN B.TELP_NUMB IS NULL AND B.CARD_NUMB IS NULL   THEN  'Non-Prepaid Pooling'
		END AS  PRPD_DESC
		,CASE WHEN A.TELP_TYPE ='PRE'  THEN 'Y' WHEN A.TELP_TYPE <> 'PRE'   THEN 'N'  END  AS PRPD_FLAG
		,C.SWON_DATE
		,DATE '${DATE_DATE}'        AS BUSINESS_DATE
FROM  ${DB_OPR}.TELP_INFO AS A
LEFT JOIN VOL_RD_SIMD_VALD AS B
ON A.TELP_NUMB_ENCRYPT  = B.TELP_NUMB 
AND A.CARD_NUMB = B.CARD_NUMB
LEFT JOIN VOL_CS_SUBR_PCN AS C
ON A.TELP_NUMB_ENCRYPT = C.SUBR_NUMB
AND A.LIVE_FLAG = 'Y'
AND A.BLPD_CODE = '02' 
GROUP BY 1,2,3,4,5,6
;


