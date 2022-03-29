/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_DIM_SPCL_SEG_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTC.DIM_SPCL_SEG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanokwan R.	           11-12-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.DIM_SPCL_SEG
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT MAST.CLUB_CODE AS SPCL_SEG_ID
       ,MAST.CLUB_CODE AS SPCL_SEG_CD
       ,CASE WHEN Upper(MAST.CLUB_NAME) = 'HAPPY MYANMAR CLUB' THEN 'Myanmar' 
             ELSE MAST.CLUB_NAME 
	    END AS SPCL_SEG_NM
       ,CASE WHEN Upper(MAST.CLUB_NAME) = 'HAPPY MYANMAR CLUB' THEN 'Myanmar' 
             ELSE MAST.CLUB_NAME 
		END AS SPCL_SEG_DESC
		
FROM ${DB_ODS}.DIM_CCB_CS_CLUB_MAST MAST

INNER JOIN ${DB_ODS}.DIM_CCB_CS_CLUB_TYPE T
ON MAST.CLUB_TYPE = T.CLUB_TYPE
AND T.CLUB_TYPE = 'NTN'
AND T.FILE_DATE = '${DATE_DATE}'::DATE

WHERE MAST.FILE_DATE = '${DATE_DATE}'::DATE
 );