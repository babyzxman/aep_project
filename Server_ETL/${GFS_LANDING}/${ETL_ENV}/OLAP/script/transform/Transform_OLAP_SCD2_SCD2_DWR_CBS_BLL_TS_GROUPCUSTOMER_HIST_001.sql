/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_DWR_CBS_BLL_TS_GROUPCUSTOMER_HIST_001.sql 
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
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
#  1.0       Sasipin S.          02-11-2020	   Initial Version
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(      GROUPCUSTOMERKEY
      ,APPLYTIME
      ,EXPIRETIME
      ,GROUPCUSTOMERCODE
      ,GROUPNO
      ,GROUPSUBSCRIBERKEY
      ,TOPGROUPNO
      ,TOPCUSTOMERKEY
      ,UPPERCUSTOMERKEY
      ,CREDATE
      ,LASTUPDATE
      ,WHTSERVICEFLAG
      ,COMP_CD
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
)
SELECT GROUPCUSTOMERKEY
      ,APPLYTIME
      ,EXPIRETIME
      ,GROUPCUSTOMERCODE
      ,GROUPNO
      ,GROUPSUBSCRIBERKEY
      ,TOPGROUPNO
      ,TOPCUSTOMERKEY
      ,UPPERCUSTOMERKEY
      ,CREDATE
      ,LASTUPDATE
      ,WHTSERVICEFLAG
      ,COMP_CD
      ,FILE_NAME
      ,FILE_DATE
      ,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_CBS_BLL_TS_GROUPCUSTOMER
WHERE FILE_DATE = DATE'${NEXT_DATE_DATE}' ;
