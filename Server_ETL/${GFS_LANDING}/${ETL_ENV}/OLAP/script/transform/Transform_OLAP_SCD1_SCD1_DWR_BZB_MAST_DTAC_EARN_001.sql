/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_BZB_MAST_DTAC_EARN_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To Master of Campaign earn coin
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
 --TRUNCATE => DTDVTB.DWR_BZB_MAST_DTAC_EARN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTDVTB.DWR_BZB_MAST_DTAC_EARN
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
        TYPE
        ,PRODUCTID   
        ,CAMPAIGNNAME
        ,STARTDATE   
        ,ENDDATE     
        ,SUBTYPE     
        ,OWNERTYPE   
        ,FILE_NAME
        ,FILE_DATE
        --,BUSINESS_DATE
)
SELECT   EARN.TYPE            AS TYPE
        ,EARN.PRODUCTID       AS PRODUCTID   
        ,EARN.CAMPAIGNNAME    AS CAMPAIGNNAME
        ,EARN.STARTDATE       AS STARTDATE   
        ,EARN.ENDDATE         AS ENDDATE     
        ,EARN.SUBTYPE         AS SUBTYPE     
        ,EARN.OWNERTYPE       AS OWNERTYPE   
        ,EARN.FILE_NAME       AS FILE_NAME 
        ,EARN.FILE_DATE       AS FILE_DATE
        --,'${DATE_DATE}'::DATE AS BUSINESS_DATE
		
FROM   ${DB_ODS}.DIM_BZB_MAST_DTAC_EARN EARN
WHERE  FILE_DATE = '${DATE_DATE}'::DATE;
