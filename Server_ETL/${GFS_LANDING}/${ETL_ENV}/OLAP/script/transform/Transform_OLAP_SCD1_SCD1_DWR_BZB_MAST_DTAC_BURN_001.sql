/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_BZB_MAST_DTAC_BURN_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To Master of Campaign burn coin
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kanokwan R.         23-07-2021      Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DTDVTB.DWR_BZB_MAST_DTAC_BURN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTDVTB.DWR_BZB_MAST_DTAC_BURN
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
        TYPE
        ,CAMPAIGNID
        ,CAMPAIGNNAMEEN
        ,STARTDATE
        ,EXPIREDATE
        ,SUBCATEGORYNAME
        ,PARTNERNAME
	,COINS
	,SUBTYPE				
        ,FILE_NAME
        ,FILE_DATE
        --,BUSINESS_DATE
)
SELECT   BURN.TYPE             AS TYPE
        ,BURN.CAMPAIGNID       AS CAMPAIGNID
        ,BURN.CAMPAIGNNAMEEN   AS CAMPAIGNNAMEEN
        ,BURN.STARTDATE        AS STARTDATE
        ,BURN.EXPIREDATE       AS EXPIREDATE
        ,BURN.SUBCATEGORYNAME  AS SUBCATEGORYNAME
        ,BURN.PARTNERNAME      AS PARTNERNAME
        ,BURN.COINS            AS COINS
        ,BURN.SUBTYPE          AS SUBTYPE		
        ,BURN.FILE_NAME        AS FILE_NAME 
        ,BURN.FILE_DATE        AS FILE_DATE
        --,'${DATE_DATE}'::DATE  AS BUSINESS_DATE
		
FROM   ${DB_ODS}.DIM_BZB_MAST_DTAC_BURN BURN
WHERE  FILE_DATE = '${DATE_DATE}'::DATE;


