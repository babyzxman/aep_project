/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  OPR_USER_GRUP
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table USER_GRUP
#  --------------------------------------------------------------------
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  SOURCE TABLE : DTPVTO.DIM_CCB_SC_GRUP
#  SOURCE TABLE : DTPVTB.DWR_CCB_SC_USER
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.USER_GRUP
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
USER_CODE , 
USER_NAME ,
GRUP_TYPE ,
BUSINESS_DATE
)
SELECT DISTINCT
  trim(A.USER_CODE) AS USER_CODE,
        trim(A.USER_NAME) AS USER_NAME,
        trim(split_part(B.grup_name, '-'::varchar(1), 1)) AS GRUP_TYPE,
        CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE
FROM (DTPVTB.DWR_CCB_SC_USER A JOIN dtpvto.dim_ccb_sc_grup B ON ((A.GRUP_CODE = B.grup_code)))
WHERE (B.file_date = ( SELECT max(dim_ccb_sc_grup.file_date) AS MAX FROM dtpvto.dim_ccb_sc_grup));

