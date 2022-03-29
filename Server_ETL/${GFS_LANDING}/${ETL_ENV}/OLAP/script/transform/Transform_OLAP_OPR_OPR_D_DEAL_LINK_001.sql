/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_OPR_DEAL_LINK_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table DEAL_LINK
#
#  VARIABLE     : ${DATE_DATE} Date Of Source Data
#  --------------------------------------------------------------------
#  SOURCE TABLE : DTPVTA_OPR.DEAL_DETL
#  --------------------------------------------------------------------
#  TARGET TABLE : DTPVTA_OPR.DEAL_LINK
#  --------------------------------------------------------------------
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE} =  DTPVTT     ** TO READ FROM T2 TABLE              **
#      ${DB_ODS}   =  DTPVTO     ** FROM ODS WORK DB                   **
#      ${DB_TMP}   =  DTPVTT     ** TO CREATE TEMP TABLE               **
#      ${DB_OPR}   =  DTPVTA_OPR ** TO INSERT LOG TABLE                **
#      ${DB_OPR}   =  DTPVTC     ** In Development Phase               **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Suebsakul A.          17-09-2020      Initial Version
#  1.1       Suebsakul A.          25-09-2020      Add Business Date
#
########################################################################
***********************************************************************/

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMPORARY TABLE
---------------------------------------------------------------------------------------------------------
 CREATE LOCAL TEMPORARY TABLE VOL_DEAL_LINK ON COMMIT PRESERVE ROWS AS
 SELECT
     DEAL_NUMB PRET_DEAL_NUMB,
     DEAL_NUMB               ,
     0 LEVL_NUMB
 FROM
     ${DB_OPR}.DEAL_DETL;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 INSERT INTO VOL_DEAL_LINK
 SELECT
     pret_deal_numb,
     deal_numb     ,
     1 levl_numb
 FROM
     ${DB_OPR}.DEAL_DETL
 WHERE
     pret_deal_numb IS NOT NULL;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 INSERT INTO VOL_DEAL_LINK
 SELECT
     b.pret_deal_numb,
     a.deal_numb     ,
     2 levl_numb
 FROM
     VOL_DEAL_LINK a,
     VOL_DEAL_LINK b
 WHERE
     a.pret_deal_numb = b.deal_numb
     AND b.levl_numb = 1
     AND a.levl_numb = 1;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
-- Found error duplicate by G-Able
--  INSERT INTO VOL_DEAL_LINK
--  SELECT
--      b.pret_deal_numb,
--      a.deal_numb     ,
--      2+0 levl_numb
--  FROM
--      VOL_DEAL_LINK a,
--      VOL_DEAL_LINK b
--  WHERE
--      a.pret_deal_numb = b.deal_numb
--      AND b.levl_numb = 1
--      AND a.levl_numb = 1+0;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 INSERT INTO VOL_DEAL_LINK
 SELECT
     b.pret_deal_numb,
     a.deal_numb     ,
     2+1 levl_numb
 FROM
     VOL_DEAL_LINK a,
     VOL_DEAL_LINK b
 WHERE
     a.pret_deal_numb = b.deal_numb
     AND b.levl_numb  = 1
     AND a.levl_numb  = 1+1;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 INSERT INTO VOL_DEAL_LINK
 SELECT
     b.pret_deal_numb,
     a.deal_numb     ,
     2+2 levl_numb
 FROM
     VOL_DEAL_LINK a,
     VOL_DEAL_LINK b
 WHERE
     a.pret_deal_numb = b.deal_numb
     AND b.levl_numb  = 1
     AND a.levl_numb  = 1+2;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 INSERT INTO VOL_DEAL_LINK
 SELECT
     b.pret_deal_numb,
     a.deal_numb     ,
     2+3 levl_numb
 FROM
     VOL_DEAL_LINK a,
     VOL_DEAL_LINK b
 WHERE
     a.pret_deal_numb = b.deal_numb
     AND b.levl_numb  = 1
     AND a.levl_numb  = 1+3;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 INSERT INTO VOL_DEAL_LINK
 SELECT
     b.pret_deal_numb,
     a.deal_numb     ,
     2+4 levl_numb
 FROM
     VOL_DEAL_LINK a,
     VOL_DEAL_LINK b
 WHERE
     a.pret_deal_numb = b.deal_numb
     AND b.levl_numb  = 1
     AND a.levl_numb  = 1+4;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 INSERT INTO VOL_DEAL_LINK
 SELECT
     b.pret_deal_numb,
     a.deal_numb     ,
     2+5 levl_numb
 FROM
     VOL_DEAL_LINK a,
     VOL_DEAL_LINK b
 WHERE
     a.pret_deal_numb = b.deal_numb
     AND b.levl_numb  = 1
     AND a.levl_numb  = 1+5;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
 -- Because Manage by metho of Framework 3.0
 -- DELETE FROM ${DB_OPR}.DEAL_LINK;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL
-- Insert data to Ready to Target

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
    ( PRET_DEAL_NUMB    ,
        DEAL_NUMB       ,
        LEVL_NUMB       ,
        REC_START_DT    ,
        REC_END_DT      ,
        REC_DELETED_FLAG,
        BUSINESS_DATE
    )
SELECT
    PRET_DEAL_NUMB                             ,
    DEAL_NUMB                                  ,
    LEVL_NUMB                                  ,
    '${DATE_DATE} 00:00:00' AS REC_START_DT    ,
    '9999-12-31 23:59:59'   AS REC_END_DT      ,
    '0'                     AS REC_DELETED_FLAG,
    '${DATE_DATE}'          AS BUSINESS_DATE
FROM
    VOL_DEAL_LINK
;
 
 -- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

