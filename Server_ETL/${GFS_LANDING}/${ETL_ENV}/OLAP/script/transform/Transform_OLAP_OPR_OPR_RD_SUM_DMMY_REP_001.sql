/***************************************************************************************
########################################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_RD_SUM_DMMY_REP
#  Team            :  BI
#  -------------------------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table RD_SUM_DMMY_REP
#  -------------------------------------------------------------------------------------
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP_DMMY   0
#		    : DTPVTB.DWR_CCB_RD_SIMD_VALD   0
#		    : DTPVTO.DIM_CCB_RD_IMSI_GRUP   8632
#		    : DTPVTB.DEF_MAST_DATE          13149
#  -------------------------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.RD_SUM_DMMY_REP
#  -------------------------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE         **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB              **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE          **
#      ${DB_BASE}  =  DTPVTB        ** BAST TABLE                    **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3        **
#      ${DB_TRG}   =  DTPVTC    	** TO DEV T3                     **
#      ${DB_AGG}   =  DTPVTA
#  -------------------------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  -------------------------------------------------------------------------------------
#  1.0       Suebsakul A.         17-09-2020       Initial Version
#  1.1       Ploykwan N.          30-09-2020       Initial Version
# 
########################################################################################
****************************************************************************************/

/**********************************
 CREATE TEMP TABLE VOL_RD_SUM_DMMY
 **********************************/
CREATE LOCAL TEMPORARY TABLE VOL_RD_SUM_DMMY ON COMMIT PRESERVE ROWS AS 
(
   SELECT           
      E.KEY_DATE AS ACCUM_DATE,
      A.AREA_CODE,
      SUBSTR(C.HLR,1,5) AS HLR,
      CASE WHEN SUBSTR(C.HLR,1,5)  ='DUMMY'  THEN C.HLR
            WHEN C.HLR             ='All'    THEN C.HLR
            ELSE SUBSTR(C.HLR,7,10) 
      END AS IMSI,
      A.IMSI_GRUP,
      SUM(CASE WHEN A.TELP_TYPE='PPP' THEN 1 ELSE 0 END) AS PPP,
      SUM(CASE WHEN A.TRNS_STTS='N'   THEN 1 ELSE 0 END) AS DMMY_NULL,
      SUM(CASE WHEN A.TELP_TYPE='RFP' THEN 1 ELSE 0 END) AS DMMY_RFP,
      0 AS PRE_NMAP,
      SUM(CASE WHEN A.TRNS_STTS='M' THEN 1 ELSE 0 END) AS PRE_MAP,
      SUM(CASE WHEN A.TRNS_STTS='M' AND A.DEAL_NUMB IS NULL THEN 1 ELSE 0 END) AS PRCT_NALLOCT,
      SUM(CASE WHEN A.TRNS_STTS='M' AND A.DEAL_NUMB IS NOT   NULL THEN 1 ELSE 0 END) AS PRCT_ALLOCT,
      0 AS ACCUM_ACTVA_MNTH
   FROM ${DB_BASE}.DWR_CCB_RD_TELP_DMMY A   
      INNER JOIN ${DB_BASE}.DWR_CCB_RD_SIMD_VALD D  
            ON A.DMMY_NUMB = D.DMMY_NUMB
      INNER JOIN (
                  SELECT HLR, IMSI_GROUP
                  FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP 
                  WHERE FILE_DATE = '${DATE_DATE}'
                 ) C  
            ON A.IMSI_GRUP = C.IMSI_GROUP
      INNER JOIN ${DB_BASE}.DEF_MAST_DATE E        
            ON CAST(A.LAST_CHNG_DTTM AS DATE) = E.CAL_DATE
   WHERE  CAST(A.LAST_CHNG_DTTM AS DATE) = DATE '${DATE_DATE}'
   GROUP BY 1,2,3,4,5
);

/***************************************
 CREATE TEMP TABLE VOL_RD_SUM_DMMY_L30D
 **************************************/
CREATE LOCAL TEMPORARY TABLE VOL_RD_SUM_DMMY_L30D ON COMMIT PRESERVE ROWS
AS
(
    SELECT 
      E.KEY_DATE AS ACCUM_DATE,
      A.AREA_CODE,
      SUBSTR(C.HLR,1,5) AS HLR,
      CASE WHEN SUBSTR(C.HLR,1,5)  ='DUMMY'  THEN C.HLR
           WHEN C.HLR              ='All'    THEN C.HLR
      ELSE SUBSTR(C.HLR,7,10) END AS IMSI,
      A.IMSI_GRUP,
      SUM(CASE WHEN CAST(A.LAST_CHNG_DTTM AS DATE) <= D.EXPR_DATE THEN 1 ELSE 0 END) AS ACCUM_ACTVA_MNTH
    FROM ${DB_BASE}.DWR_CCB_RD_TELP_DMMY A   
        INNER JOIN ${DB_BASE}.DWR_CCB_RD_SIMD_VALD D  
        ON A.DMMY_NUMB = D.DMMY_NUMB
        INNER JOIN (
                  SELECT HLR, IMSI_GROUP 
                  FROM ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP 
                  WHERE FILE_DATE = '${DATE_DATE}'
                   ) C 
        ON A.IMSI_GRUP = C.IMSI_GROUP
        INNER JOIN ${DB_BASE}.DEF_MAST_DATE E      
        ON E.CAL_DATE = DATE '${DATE_DATE}'
    WHERE CAST(A.LAST_CHNG_DTTM AS DATE) >= DATE '${DATE_DATE}' - 30 
        AND   CAST(A.LAST_CHNG_DTTM AS DATE) <= DATE '${DATE_DATE}'
    GROUP BY 1,2,3,4,5
);


/**********************************
      INSERT TO TARGET TABLE
 **********************************/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      ACCUM_DATE 
      ,AREA_CODE 
      ,HLR 
      ,IMSI 
      ,IMSI_GRUP
      ,PPP 
      ,DMMY_NULL 
      ,DMMY_RFP 
      ,PRE_NMAP
      ,PRE_MAP
      ,PRCT_NALLOCT 
      ,PRCT_ALLOCT
      ,ACCUM_ACTVA_MNTH
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,BUSINESS_DATE
)
SELECT A.ACCUM_DATE
      ,A.AREA_CODE
      ,A.HLR
      ,A.IMSI
      ,A.IMSI_GRUP
      ,A.PPP
      ,A.DMMY_NULL
      ,A.DMMY_RFP
      ,A.PRE_NMAP
      ,A.PRE_MAP
      ,A.PRCT_NALLOCT
      ,A.PRCT_ALLOCT
      ,B.ACCUM_ACTVA_MNTH
      ,'${DATE_DATE} 00:00:00' AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'${DATE_DATE}' BUSINESS_DATE
FROM VOL_RD_SUM_DMMY A
LEFT JOIN VOL_RD_SUM_DMMY_L30D B
ON  A.ACCUM_DATE = B.ACCUM_DATE
AND A.AREA_CODE = B.AREA_CODE
AND A.HLR = B.HLR
AND A.IMSI = B.IMSI
AND A.IMSI_GRUP = B.IMSI_GRUP
;
