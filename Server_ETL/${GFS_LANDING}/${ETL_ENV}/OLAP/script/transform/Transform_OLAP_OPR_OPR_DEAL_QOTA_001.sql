/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_DEAL_QOTA
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table DEAL_QOTA
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_AREA
#  SOURCE TABLE : DTPVTB.DWR_CCB_RD_DEAL_QOTA   
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_DETL   1419374
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL        590752
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_DEAL_TYPE   850
#  SOURCE TABLE : DTPVTO.DIM_CCB_RD_GOLD_QOTA
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.DEAL_QOTA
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
#  1.0       Ploykwan.N          26-03-2021      Initial Version
#
########################################################################
***********************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
DEAL_NUMB, 
AREA_CODE, 
DEAL_MAST, 
DEAL_NAME, 
DEAL_TYPE,
DEAL_TYPE_DESC,
AREA_DESC, 
QOTA, 
CRTD_BY,  
GOLD_TYPE_GRUP,
BUSINESS_DATE
)
SELECT ALL_QOTA.DEAL_NUMB,
        ALL_QOTA.AREA_CODE,
        ALL_QOTA.DEAL_MAST,
        ALL_QOTA.DEAL_NAME,
        ALL_QOTA.DEAL_TYPE,
        ALL_QOTA.DEAL_TYPE_DESC,
        ALL_QOTA.AREA_DESC,
        ALL_QOTA.QOTA,
        ALL_QOTA.CRTD_BY,
        ALL_QOTA.GOLD_TYPE_GRUP,
        '${DATE_DATE}'        AS BUSINESS_DATE
FROM ( SELECT DEAL_QOTA.DEAL_NUMB,
        DEAL_QOTA.AREA_CODE,
        DEAL_DETL.DEAL_MAST,
        RD_DEAL.DEAL_NAME,
        DEAL_TYPE.DEAL_TYPE,
        DEAL_TYPE.LONG_DESC AS DEAL_TYPE_DESC,
        AREA.AREA_DESC,
        DEAL_QOTA.QOTA,
        DEAL_QOTA.CRTD_BY,
        'N'::varchar(1) AS GOLD_TYPE_GRUP
       FROM ((((DTPVTB.DWR_CCB_RD_DEAL_QOTA DEAL_QOTA JOIN ( SELECT ROW_NUM.DEAL_NUMB,
        ROW_NUM.DEAL_MAST,
        ROW_NUM.DEAL_TYPE,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_deal_detl.deal_numb AS DEAL_NUMB,
        dim_ccb_rd_deal_detl.deal_mast AS DEAL_MAST,
        dim_ccb_rd_deal_detl.deal_type AS DEAL_TYPE,
        dim_ccb_rd_deal_detl.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_deal_detl.deal_numb ORDER BY dim_ccb_rd_deal_detl.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_deal_detl
 WHERE dim_ccb_rd_deal_detl.FILE_DATE = '${DATE_DATE}'
       ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) DEAL_DETL ON ((DEAL_QOTA.DEAL_NUMB = DEAL_DETL.DEAL_NUMB))) JOIN ( SELECT ROW_NUM.DEAL_MAST,
        ROW_NUM.DEAL_NAME,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_deal.deal_mast AS DEAL_MAST,
        dim_ccb_rd_deal.deal_name AS DEAL_NAME,
        dim_ccb_rd_deal.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_deal.deal_mast ORDER BY dim_ccb_rd_deal.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_deal
 WHERE dim_ccb_rd_deal.FILE_DATE = '${DATE_DATE}'
 ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) RD_DEAL ON ((DEAL_DETL.DEAL_MAST = RD_DEAL.DEAL_MAST))) JOIN ( SELECT ROW_NUM.DEAL_TYPE,
        ROW_NUM.LONG_DESC,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_deal_type.deal_type AS DEAL_TYPE,
        dim_ccb_rd_deal_type.long_desc AS LONG_DESC,
        dim_ccb_rd_deal_type.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_deal_type.deal_type ORDER BY dim_ccb_rd_deal_type.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_deal_type
 WHERE dim_ccb_rd_deal_type.FILE_DATE = '${DATE_DATE}'
 ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) DEAL_TYPE ON ((DEAL_DETL.DEAL_TYPE = DEAL_TYPE.DEAL_TYPE))) JOIN ( SELECT ROW_NUM.AREA_CODE,
        ROW_NUM.AREA_DESC,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_area.area_code AS AREA_CODE,
        dim_ccb_rd_area.area_desc AS AREA_DESC,
        dim_ccb_rd_area.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_area.area_code ORDER BY dim_ccb_rd_area.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_area
 WHERE dim_ccb_rd_area.FILE_DATE = '${DATE_DATE}'
 ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) AREA ON ((DEAL_QOTA.AREA_CODE = AREA.AREA_CODE))) UNION ALL  SELECT GOLD_QOTA.deal_numb AS DEAL_NUMB,
        GOLD_QOTA.area_code AS AREA_CODE,
        DEAL_DETL.DEAL_MAST,
        RD_DEAL.DEAL_NAME,
        DEAL_TYPE.DEAL_TYPE,
        DEAL_TYPE.LONG_DESC AS DEAL_TYPE_DESC,
        AREA.AREA_DESC,
        GOLD_QOTA.qota AS QOTA,
        GOLD_QOTA.crtd_by AS CRTD_BY,
        GOLD_QOTA.gold_type_grup AS GOLD_TYPE_GRUP
 FROM (((((( SELECT dim_ccb_rd_gold_qota.file_id,
        dim_ccb_rd_gold_qota.file_name,
        dim_ccb_rd_gold_qota.deal_numb,
        dim_ccb_rd_gold_qota.area_code,
        dim_ccb_rd_gold_qota.gold_type_grup,
        dim_ccb_rd_gold_qota.fromdate,
        dim_ccb_rd_gold_qota.todate,
        dim_ccb_rd_gold_qota.last_telp_sold,
        dim_ccb_rd_gold_qota.qota,
        dim_ccb_rd_gold_qota.qota_used,
        dim_ccb_rd_gold_qota.sold_crfw,
        dim_ccb_rd_gold_qota.crtd_dttm,
        dim_ccb_rd_gold_qota.crtd_by,
        dim_ccb_rd_gold_qota.last_chng_dttm,
        dim_ccb_rd_gold_qota.last_chng_by,
        dim_ccb_rd_gold_qota.file_date,
        dim_ccb_rd_gold_qota.execution_id,
        dim_ccb_rd_gold_qota.load_date,
        dim_ccb_rd_gold_qota.load_user,
        dim_ccb_rd_gold_qota.process_name
 FROM dtpvto.dim_ccb_rd_gold_qota
 WHERE (dim_ccb_rd_gold_qota.file_date = ( SELECT max(dim_ccb_rd_gold_qota.file_date) AS MAX
 FROM dtpvto.dim_ccb_rd_gold_qota))) GOLD_QOTA JOIN ( SELECT ROW_NUM.DEAL_NUMB,
        ROW_NUM.DEAL_MAST,
        ROW_NUM.DEAL_TYPE,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_deal_detl.deal_numb AS DEAL_NUMB,
        dim_ccb_rd_deal_detl.deal_mast AS DEAL_MAST,
        dim_ccb_rd_deal_detl.deal_type AS DEAL_TYPE,
        dim_ccb_rd_deal_detl.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_deal_detl.deal_numb ORDER BY dim_ccb_rd_deal_detl.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_deal_detl
 WHERE dim_ccb_rd_deal_detl.FILE_DATE = '${DATE_DATE}'
 ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) DEAL_DETL ON ((GOLD_QOTA.deal_numb = DEAL_DETL.DEAL_NUMB))) JOIN ( SELECT ROW_NUM.DEAL_MAST,
        ROW_NUM.DEAL_NAME,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_deal.deal_mast AS DEAL_MAST,
        dim_ccb_rd_deal.deal_name AS DEAL_NAME,
        dim_ccb_rd_deal.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_deal.deal_mast ORDER BY dim_ccb_rd_deal.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_deal
 WHERE dim_ccb_rd_deal.FILE_DATE = '${DATE_DATE}'
 ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) RD_DEAL ON ((DEAL_DETL.DEAL_MAST = RD_DEAL.DEAL_MAST))) JOIN ( SELECT ROW_NUM.DEAL_TYPE,
        ROW_NUM.LONG_DESC,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_deal_type.deal_type AS DEAL_TYPE,
        dim_ccb_rd_deal_type.long_desc AS LONG_DESC,
        dim_ccb_rd_deal_type.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_deal_type.deal_type ORDER BY dim_ccb_rd_deal_type.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_deal_type
 WHERE dim_ccb_rd_deal_type.FILE_DATE = '${DATE_DATE}'
 ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) DEAL_TYPE ON ((DEAL_DETL.DEAL_TYPE = DEAL_TYPE.DEAL_TYPE))) JOIN ( SELECT ROW_NUM.AREA_CODE,
        ROW_NUM.AREA_DESC,
        ROW_NUM.FILE_DATE,
        ROW_NUM.XROW
 FROM ( SELECT dim_ccb_rd_area.area_code AS AREA_CODE,
        dim_ccb_rd_area.area_desc AS AREA_DESC,
        dim_ccb_rd_area.file_date AS FILE_DATE,
        row_number() OVER (PARTITION BY dim_ccb_rd_area.area_code ORDER BY dim_ccb_rd_area.file_date DESC) AS XROW
 FROM dtpvto.dim_ccb_rd_area
 WHERE dim_ccb_rd_area.FILE_DATE = '${DATE_DATE}'
 ) ROW_NUM
 WHERE (ROW_NUM.XROW = 1)) AREA ON ((GOLD_QOTA.area_code = AREA.AREA_CODE))) CROSS  JOIN ( SELECT max(dim_ccb_rd_gold_qota.file_date) AS BUSINESS_DATE
 FROM dtpvto.dim_ccb_rd_gold_qota) PROCESS_ID)
 WHERE ((GOLD_QOTA.fromdate <= PROCESS_ID.BUSINESS_DATE) AND ((GOLD_QOTA.todate > PROCESS_ID.BUSINESS_DATE) OR (GOLD_QOTA.todate IS NULL)))) ALL_QOTA
 ;
