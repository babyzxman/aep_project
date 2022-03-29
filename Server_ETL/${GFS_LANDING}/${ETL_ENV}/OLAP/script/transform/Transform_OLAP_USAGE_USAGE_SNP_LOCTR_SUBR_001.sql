/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_SNP_LOCTR_SUBR_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_SNP_LOCTR_SUBR
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_SNP_LOCTR_SUBR
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.SNP_LOCTR_SUBR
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Chutima K.            2021-02-25         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

----------------------------------------------------------------------------------------------------
-- MASTER OF CELL SITE NOT INCLUDE SERVICE LOCETOR = 'UNDEFINED' .
----------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_MOST_CELL;
CREATE TABLE ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_MOST_CELL AS
SELECT
         CELL_ID
        ,SITE_ID
        ,TUMBON_CD
        ,AMPHUR_CD
        ,PROVINCE_CD
        ,SERVICE_LOC
        ,UPPER(TRIM(COALESCE(SERVICE_LOC,'')))  AS xSERVICE_LOC
		,COALESCE(TRIM(TUMBON_CD),'XX')|| '|'|| COALESCE(TRIM(AMPHUR_CD),'XX')|| '|'|| COALESCE(TRIM(PROVINCE_CD),'XX') AS LnW_LOCATION
    FROM ${DB_AGG}.MAST_CELL_SITE
    WHERE UPPER(TRIM(COALESCE(SERVICE_LOC,''))) != 'UNDEFINED'
     AND CELL_ID IS NOT NULL
SEGMENTED BY HASH(CELL_ID) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SITE;
CREATE TABLE ${DB_STAGE}.USAGE_SITE AS
SELECT *
FROM (
SELECT CELL_ID
       , SITE_ID
       ,ROW_NUMBER() OVER (PARTITION BY SITE_ID ORDER BY CELL_ID DESC) as ranking
FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_MOST_CELL
) SITE
WHERE site.ranking = 1;

----------------------------------------------------------------------------------------------------
-- PREPARE GET & SET DATA OF MOST CELL SITE 4 WEEK LATEST.
----------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW;
CREATE TABLE ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW AS
SELECT
     BUCW.WEEK_DT
    ,BUCW.ROOT_SBSCRPN_ID AS SUBR_ID
    ,CELLSITE.CELL_ID
    ,CELLSITE.SITE_ID
    ,COALESCE(CELLSITE.LnW_LOCATION,'XX|XX|XX')  AS LnW_LOCATION
    ,SUM(CASE WHEN BUCW.CALL_TYPE_GRP = 'Voice' AND CELLSITE.CELL_ID IS NOT NULL THEN BUCW.SUM_DURN ELSE 0 END) AS LnW_VC_DURN
    ,SUM(CASE WHEN BUCW.CALL_TYPE_GRP = 'Voice' AND CELLSITE.CELL_ID IS NOT NULL THEN BUCW.SUM_USG  ELSE 0 END) AS LnW_VC_CALL
    ,SUM(CASE WHEN BUCW.CALL_TYPE_GRP = 'DATA'  AND CELLSITE.CELL_ID IS NOT NULL THEN BUCW.SUM_VOL  ELSE 0 END) AS LnW_DATA_VOL
    ,SUM(CASE WHEN BUCW.CALL_TYPE_GRP = 'DATA'  AND CELLSITE.CELL_ID IS NOT NULL THEN BUCW.SUM_DURN ELSE 0 END) AS LnW_DATA_DURN
    ,SUM(CASE WHEN BUCW.CALL_TYPE_GRP = 'DATA'  AND CELLSITE.CELL_ID IS NOT NULL THEN BUCW.SUM_USG  ELSE 0 END) AS LnW_DATA_CALL
    FROM ${DB_AGG}_MN.BS_USG_CSITE_WEEK BUCW
    LEFT JOIN ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_MOST_CELL AS CELLSITE
      ON BUCW.CELL_SITE_ID = CELLSITE.CELL_ID
    WHERE BUCW.WEEK_DT IN ('${DATE_DATE}', '${PREV_DATE_DATE[7]}', '${PREV_DATE_DATE[14]}', '${PREV_DATE_DATE[21]}' )
/*    WHERE WEEK_DT IN((SELECT DATE '${DATE_DATE}' - INTERVAL '1' DAY)
                     , (SELECT DATE '${DATE_DATE}' - INTERVAL '8' DAY)
                     , (SELECT DATE '${DATE_DATE}' - INTERVAL '15' DAY)
                     , (SELECT DATE '${DATE_DATE}' - INTERVAL '22' DAY))
*/
    GROUP BY 1,2,3,4,5
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

----------------------------------------------------------------------------------------------------
-- AGGREGATE DATA OF MOST CELL SITE 1&4 WEEK LATEST BY SUBR_ID,TUMBON_CD,AMPHUR_CD,PROVINCE_CD.
----------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_LOC;
CREATE TABLE ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_LOC AS
SELECT
         SUBR_ID
        ,LnW_LOCATION
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_VC_DURN   ELSE 0 END) AS L1W_VC_DURN
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_VC_CALL   ELSE 0 END) AS L1W_VC_CALL
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_DATA_VOL  ELSE 0 END) AS L1W_DATA_VOL
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_DATA_DURN ELSE 0 END) AS L1W_DATA_DURN
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_DATA_CALL ELSE 0 END) AS L1W_DATA_CALL
        ,SUM(LnW_VC_DURN)   AS L4W_VC_DURN
        ,SUM(LnW_VC_CALL)   AS L4W_VC_CALL
        ,SUM(LnW_DATA_VOL)  AS L4W_DATA_VOL
        ,SUM(LnW_DATA_DURN) AS L4W_DATA_DURN
        ,SUM(LnW_DATA_CALL) AS L4W_DATA_CALL
    FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW /* VOL_PRE_BUCW */
    GROUP BY 1,2
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_CELL;
CREATE TABLE ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_CELL AS
SELECT
         SUBR_ID
        ,CELL_ID
        ,SITE_ID
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_VC_DURN   ELSE 0 END) AS L1W_VC_DURN
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_VC_CALL   ELSE 0 END) AS L1W_VC_CALL
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_DATA_VOL  ELSE 0 END) AS L1W_DATA_VOL
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_DATA_DURN ELSE 0 END) AS L1W_DATA_DURN
        ,SUM(CASE WHEN WEEK_DT = '${DATE_DATE}' THEN LnW_DATA_CALL ELSE 0 END) AS L1W_DATA_CALL
        ,SUM(LnW_VC_DURN)   AS L4W_VC_DURN
        ,SUM(LnW_VC_CALL)   AS L4W_VC_CALL
        ,SUM(LnW_DATA_VOL)  AS L4W_DATA_VOL
        ,SUM(LnW_DATA_DURN) AS L4W_DATA_DURN
        ,SUM(LnW_DATA_CALL) AS L4W_DATA_CALL
    FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW /* VOL_PRE_BUCW */
    GROUP BY 1,2,3
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

----------------------------------------------------------------------------------------------------
-- FIND TOP MOST LOCATION TUMBON_CD,AMPHUR_CD,PROVINCE_CD OF 1&4 WEEK LATEST BY SUBR_ID.
----------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_SUBR_LOCATION;
CREATE TABLE ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_SUBR_LOCATION AS
SELECT
         L4W.SUBR_ID
        ,CAST(NULLIF(split_part(L1W.LnW_LOCATION,'|',1),'XX') AS VARCHAR(10)) AS L1W_TMBN_CD
        ,CAST(NULLIF(split_part(L1W.LnW_LOCATION,'|',2),'XX') AS VARCHAR(10)) AS L1W_AMPHUR_CD
        ,CAST(NULLIF(split_part(L1W.LnW_LOCATION,'|',3),'XX') AS VARCHAR(10)) AS L1W_PROVNC_CD
        ,CAST(NULLIF(split_part(L4W.LnW_LOCATION,'|',1),'XX') AS VARCHAR(10)) AS L4W_TMBN_CD
        ,CAST(NULLIF(split_part(L4W.LnW_LOCATION,'|',2),'XX') AS VARCHAR(10)) AS L4W_AMPHUR_CD
        ,CAST(NULLIF(split_part(L4W.LnW_LOCATION,'|',3),'XX') AS VARCHAR(10)) AS L4W_PROVNC_CD
        --,split_part(L1W.LnW_LOCATION,'|',1) AS L1W_TMBN_CD
        --,split_part(L1W.LnW_LOCATION,'|',2) AS L1W_AMPHUR_CD
        --,split_part(L1W.LnW_LOCATION,'|',3) AS L1W_PROVNC_CD
        --,split_part(L4W.LnW_LOCATION,'|',1) AS L4W_TMBN_CD
        --,split_part(L4W.LnW_LOCATION,'|',2) AS L4W_AMPHUR_CD
        --,split_part(L4W.LnW_LOCATION,'|',3) AS L4W_PROVNC_CD
    FROM (
     SELECT L1Wx.SUBR_ID, L1Wx.LnW_LOCATION
     FROM (
           SELECT SUBR_ID, LnW_LOCATION
            ,ROW_NUMBER() OVER (PARTITION BY SUBR_ID ORDER BY L1W_VC_DURN + L1W_DATA_DURN DESC, L1W_DATA_VOL DESC , LnW_LOCATION ) as ranking
           FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_LOC -- VOL_PRE_BUCW_SUMM_LOCATION
           WHERE L1W_VC_DURN + L1W_DATA_VOL + L1W_DATA_DURN > 0
          ) L1Wx
          WHERE L1Wx.ranking = 1
        ) AS L1W
    RIGHT JOIN
       (
        SELECT L4Wx.SUBR_ID, L4Wx.LnW_LOCATION
        FROM (
             SELECT SUBR_ID, LnW_LOCATION
                ,ROW_NUMBER() OVER (PARTITION BY SUBR_ID ORDER BY L4W_VC_DURN +L4W_DATA_DURN DESC,L4W_DATA_VOL DESC, LnW_LOCATION) as ranking
             FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_LOC -- VOL_PRE_BUCW_SUMM_LOCATION
             WHERE L4W_VC_DURN + L4W_DATA_VOL + L4W_DATA_DURN > 0
             ) L4Wx
         WHERE L4Wx.ranking = 1
        ) AS L4W
     ON L1W.SUBR_ID = L4W.SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_SUBR_CELL;
CREATE TABLE ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_SUBR_CELL AS
SELECT SUBR_CELL.SUBR_ID
		,L1W_SITE.CELL_ID AS L1W_CELL_SITE_ID
		,L4W_SITE.CELL_ID AS L4W_CELL_SITE_ID
FROM (
	SELECT
         L4W.SUBR_ID
        ,L1W.CELL_ID AS L1W_CELL_SITE_ID
        ,L4W.CELL_ID AS L4W_CELL_SITE_ID
        ,L1W.CELL_ID AS L1W_SITE_ID
        ,L4W.CELL_ID AS L4W_SITE_ID
        ,L1W.SITE_ID

    FROM (
         SELECT L1Wx.SUBR_ID, L1Wx.CELL_ID,L1Wx.SITE_ID
         FROM (
             SELECT SUBR_ID, CELL_ID, SITE_ID
              ,ROW_NUMBER() OVER (PARTITION BY SUBR_ID ORDER BY L1W_VC_DURN + L1W_DATA_DURN DESC, L1W_DATA_VOL DESC, CELL_ID ) as ranking
             FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_CELL
             WHERE    L1W_VC_DURN + L1W_DATA_VOL + L1W_DATA_DURN > 0
             ) L1Wx
         WHERE L1Wx.ranking = 1
         ) AS L1W
    RIGHT JOIN
       (
        SELECT L4Wx.SUBR_ID, L4Wx.CELL_ID, L4Wx.SITE_ID
        FROM (
              SELECT SUBR_ID, CELL_ID, SITE_ID
              ,ROW_NUMBER() OVER (PARTITION BY SUBR_ID ORDER BY L4W_VC_DURN +L4W_DATA_DURN DESC,L4W_DATA_VOL DESC, CELL_ID ) as ranking
              FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_CELL
              WHERE L4W_VC_DURN + L4W_DATA_VOL + L4W_DATA_DURN > 0
            ) L4Wx
            WHERE L4Wx.ranking = 1
        ) AS L4W
    ON L1W.SUBR_ID = L4W.SUBR_ID
    ) SUBR_CELL
    
LEFT OUTER JOIN ${DB_STAGE}.USAGE_SITE   AS L1W_SITE
		ON  SUBR_CELL.SITE_ID = L1W_SITE.SITE_ID
LEFT OUTER JOIN ${DB_STAGE}.USAGE_SITE   AS L4W_SITE
		ON  SUBR_CELL.SITE_ID = L4W_SITE.SITE_ID
            
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_FINAL;
CREATE TABLE ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_FINAL AS
SELECT L.SUBR_ID
        ,L.L1W_TMBN_CD
        ,L.L1W_AMPHUR_CD
        ,L.L1W_PROVNC_CD
        ,C.L1W_CELL_SITE_ID
        ,L.L4W_TMBN_CD
        ,L.L4W_AMPHUR_CD
        ,L.L4W_PROVNC_CD
        ,C.L4W_CELL_SITE_ID
  FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_SUBR_LOCATION   AS L
  INNER JOIN ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_SUBR_CELL AS C
    ON L.SUBR_ID = C.SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

----------------------------------------------------------------------------------------------------
-- CLEAR DATA ON SNP_LOCTR_SUBR TABLE IN WEEK_DT = DATE '${DATE_DATE}'.
----------------------------------------------------------------------------------------------------
--DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_LOCTR_SUBR_MOST_CELL;
--DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_LOCTR_SUBR_PRE_BUCW;
--DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_LOC;
--DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_LOCTR_SUBR_PRE_BUCW_SUM_CELL;
--DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_LOCTR_SUBR_SUBR_LOCATION;
--DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_SNP_LOCTR_SUBR_SUBR_CELL;
-- DROP TABLE IF EXISTS DTPHTT.IUSAGE_SNP_LOCTR_SUBR_FINAL;

----------------------------------------------------------------------------------------------------
-- CLEAR DATA ON SNP_LOCTR_SUBR TABLE IN WEEK_DT = DATE '${DATE_DATE}' - 1
----------------------------------------------------------------------------------------------------

--SELECT DROP_PARTITIONS ('${DB_TRG}.SNP_LOCTR_SUBR', '${PREV_DATE_DATE}', '${PREV_DATE_DATE}', 'true');

----------------------------------------------------------------------------------------------------
-- RTG_TABLE_NAME : ${DB_STAGE}.SNP_LOCTR_SUBR_IUSAGE
----------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
--INSERT INTO ${DB_TRG}.SNP_LOCTR_SUBR
 (
   WEEK_DT
  ,SUBR_ID
  ,L1W_TMBN_CD
  ,L1W_AMPHUR_CD
  ,L1W_PROVNC_CD
  ,L4W_TMBN_CD
  ,L4W_AMPHUR_CD
  ,L4W_PROVNC_CD
  ,L1W_CELL_SITE_ID
  ,L4W_CELL_SITE_ID
  ,EDW_L1W_CELL_SITE_ID
  ,EDW_L4W_CELL_SITE_ID
  ,REC_START_DT
  ,REC_END_DT
  ,REC_DELETED_FLAG
  ,CTL_ID
  ,INS_PROC_NAME
  ,INS_TXF_BATCHID
  ,UPD_PROC_NAME
  ,UPD_TXF_BATCHID
  ,PROCESS_NAME
  ,EXECUTION_ID
 )
SELECT
	'${DATE_DATE}'::DATE                      as week_dt
    ,cast(subr_id              as bigint)                           as subr_id
    ,cast(l1w_tmbn_cd          as varchar(10))                      as l1w_tmbn_cd
    ,cast(l1w_amphur_cd        as varchar(10))                      as l1w_amphur_cd
    ,cast(l1w_provnc_cd        as varchar(10))                      as l1w_provnc_cd
    ,cast(l4w_tmbn_cd          as varchar(10))                      as l4w_tmbn_cd
    ,cast(l4w_amphur_cd        as varchar(10))                      as l4w_amphur_cd
    ,cast(l4w_provnc_cd        as varchar(10))                      as l4w_provnc_cd
    ,cast(l1w_cell_site_id     as varchar(20))                      as l1w_cell_site_id
    ,cast(l4w_cell_site_id     as varchar(20))                      as l4w_cell_site_id
    ,null                        as edw_l1w_cell_site_id
    ,null                        as edw_l4w_cell_site_id
    ,to_timestamp('${DATE_DATE} 00:00:00','yyyy-MM-dd HH:mi:ss')    AS REC_START_DT
    ,to_timestamp('9999-12-31 23:59:59','yyyy-MM-dd HH:mi:ss')      AS REC_END_DT
    ,cast('0'                  as bigint     )                      as rec_deleted_flag
    ,cast(''                   as varchar(10))                      as ctl_id
    ,cast('${PROCESS_NAME}'    as varchar(30))                      as ins_proc_name
    ,cast('${EXECUTION_ID}'    as bigint)                           as ins_txf_batchid
    ,null                      as upd_proc_name
    ,null                      as upd_txf_batchid
    ,cast('${PROCESS_NAME}'    as VARCHAR(600))                     as process_name
    ,cast('${EXECUTION_ID}'    as bigint)                           as execution_id
    
FROM ${DB_STAGE}.USAGE_SNP_LOCTR_SUBR_FINAL
;
