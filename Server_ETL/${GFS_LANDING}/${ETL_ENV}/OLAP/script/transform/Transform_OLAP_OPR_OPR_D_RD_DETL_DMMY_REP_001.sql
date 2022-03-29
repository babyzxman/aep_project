/***************************************************************************************
########################################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_Load_RD_DETL_DMMY_REP_001.sql
#  Team            :  BI
#  -------------------------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table RD_DETL_DMMY_REP
#  -------------------------------------------------------------------------------------
#  VARIABLE     : ${BUSINESSDATE} Date Of Source Data
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_TELP_DMMY   0
#               : DTPVTB.DWR_CCB_RD_TELP        777152
#               : DTPVTA.MAST_SPCL_TYPE         1
#               : DTPVTO.DIM_CCB_RD_IMSI_GRUP   8,798
#               : DTPVTO.DIM_CCB_RD_AREA        891
#               : DTPVTB.DWR_CCB_RD_SIMD_VALD   0
#               : DTPVTA_OPR.RD_DETL_DMMY_REP   17,201,825
#  -------------------------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.RD_DETL_DMMY_REP
#  -------------------------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT    	** TO READ FROM T2 TABLE           **
#      ${DB_BASE}  =  DTPVTB        ** TO READ FROM T2 TABLE           **
#      ${DB_ODS}   =  DTPVTO    	** FROM ODS WORK DB                **
#      ${DB_TMP}   =  DTPVTT    	** TO CREATE TEMP TABLE            **
#      ${DB_OPR}   =  DTPVTA_OPR    ** TO INSERT LOG TABLE T3          **
#      ${DB_OPR}   =  DTPVTA    	** TO DELETE/INSERT/UPDATE T3      **
#  -------------------------------------------------------------------------------------
#      VARIABLE       ${BUSINESSDATE} Date Of Source Data
#      ${TGTVWDB}   :  PDUVMOPS
#      ${TGTVDB}	  :  PDUVROPS
#      ${IMGVRDB}   :  PDIVREDW
#      ${ODSVRDB}   :  PDOVREDW
-----------------------------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  -------------------------------------------------------------------------------------
#  1.0       Ploykwan N.          28-09-2020       Initial Version
#  1.1       Chusakulchat R.      29-09-2020       Initial Version
########################################################################################
****************************************************************************************/

CREATE LOCAL TEMPORARY TABLE VOL_RD_DETL_DMMY ON COMMIT PRESERVE ROWS AS 
SELECT * FROM (SELECT DISTINCT 
  RD_TELP_DMMY.TELP_TYPE,
  RD_TELP_DMMY.SPCL_TYPE,
  MAST_SPCL_TYPE.SPCL_DESC AS SPCL_TYPE_DESC,
  RD_TELP_DMMY.AREA_CODE,
  RD_AREA.AREA_DESC,
  RD_TELP_DMMY.DMMY_NUMB,
  ROW_NUMBER () OVER (PARTITION BY RD_TELP_DMMY.AREA_CODE , RD_TELP_DMMY.DMMY_NUMB , RD_TELP_DMMY.IMSI_GRUP , RD_IMSI_GRUP.HLR   
                             ORDER BY RD_SIMD_VALD.EXPR_DATE DESC) AS ROW_NUMB ,
  CASE WHEN RD_TELP_DMMY.TRNS_STTS = 'N' THEN 'Normal' 
       WHEN RD_TELP_DMMY.TRNS_STTS = 'M' THEN 'Mapped' 
       WHEN RD_TELP_DMMY.TRNS_STTS = 'P' THEN 'Preactivated' 
       ELSE RD_TELP_DMMY.TRNS_STTS 
  END DMMY_STTS,
  RD_TELP_DMMY.CARD_NUMB,
  RD_TELP_DMMY.IMSI_GRUP,
  RD_IMSI_GRUP.HLR,
  RD_SIMD_VALD.EXPR_DATE,
  RD_TELP.ALLC_TYPE,
  RD_TELP.RESV_FLAG
FROM ${DB_BASE}.DWR_CCB_RD_TELP_DMMY  RD_TELP_DMMY
LEFT OUTER JOIN ${DB_OPR}.MAST_SPCL_TYPE  MAST_SPCL_TYPE
ON MAST_SPCL_TYPE.SPCL_TYPE = RD_TELP_DMMY.SPCL_TYPE
LEFT OUTER JOIN ${DB_ODS}.DIM_CCB_RD_IMSI_GRUP  RD_IMSI_GRUP
ON RD_IMSI_GRUP.IMSI_GROUP = RD_TELP_DMMY.IMSI_GRUP
LEFT OUTER JOIN ${DB_ODS}.DIM_CCB_RD_AREA  RD_AREA
ON RD_AREA.AREA_CODE = RD_TELP_DMMY.AREA_CODE
LEFT OUTER JOIN ${DB_BASE}.DWR_CCB_RD_SIMD_VALD  RD_SIMD_VALD
ON RD_SIMD_VALD.CARD_NUMB = RD_TELP_DMMY.CARD_NUMB
LEFT OUTER JOIN ${DB_BASE}.DWR_CCB_RD_TELP  RD_TELP
ON RD_TELP.CARD_NUMB = RD_TELP_DMMY.CARD_NUMB
WHERE TO_DATE(RD_TELP_DMMY.LAST_CHNG_DTTM::VARCHAR(30),'YYYY-MM-DD') = DATE '${DATE_DATE}') T
WHERE T.ROW_NUMB=1;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(           
       TELP_TYPE
      ,SPCL_TYPE
      ,SPCL_TYPE_DESC
      ,AREA_CODE
      ,AREA_DESC
      ,DMMY_NUMB
      ,DMMY_STTS
      ,CARD_NUMB
      ,IMSI_GRUP
      ,HLR
      ,EXPR_DATE
      ,ALLC_TYPE
      ,RESV_FLAG
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,BUSINESS_DATE
) 
SELECT 
      TELP_TYPE
      ,SPCL_TYPE
      ,SPCL_TYPE_DESC
      ,AREA_CODE
      ,AREA_DESC
      ,DMMY_NUMB
      ,DMMY_STTS
      ,CARD_NUMB
      ,IMSI_GRUP
      ,HLR
      ,EXPR_DATE
      ,ALLC_TYPE
      ,RESV_FLAG
      ,'${DATE_DATE} 00:00:00' AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'${DATE_DATE}' BUSINESS_DATE
FROM VOL_RD_DETL_DMMY SRC
WHERE NOT EXISTS ( SELECT AREA_CODE ,DMMY_NUMB ,IMSI_GRUP ,HLR
                   FROM ${DB_OPR}.RD_DETL_DMMY_REP TGT
                   WHERE TGT.AREA_CODE=SRC.AREA_CODE
                   AND   TGT.DMMY_NUMB=SRC.DMMY_NUMB
                   AND   TGT.IMSI_GRUP=SRC.IMSI_GRUP
                   AND   TGT.HLR=SRC.HLR) ;
