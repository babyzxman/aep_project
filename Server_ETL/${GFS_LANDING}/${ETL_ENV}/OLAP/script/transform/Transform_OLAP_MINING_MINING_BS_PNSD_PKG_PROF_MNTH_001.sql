/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_PNSD_PKG_PROF_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_PNSD_PKG_PROF_MNTH
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_MN.BS_PNSD_PKG_PROF_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0	     Sasipin S.	           2021-01-21      Initial Version
#  2.0       Sunisa N.             2021-05-21      Flexy Project : Modify condition for support DIY package
#  ---------------------------------------------------------------------
########################################################################*/
	
/************************    NORMAL PROCESS   ************************/

/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_CNF_PROCESS_BS_MNTH-----------------------------------
*-----------------------------------------------------------------------------------------*/
--DROP TABLE IF EXISTS TEMP_CNF_PROCESS_BS_MNTH;
--CREATE LOCAL TEMPORARY TABLE TEMP_CNF_PROCESS_BS_MNTH ON COMMIT PRESERVE ROWS AS
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1;
CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1 AS
SELECT
     TABLE_NAME ,PROCESS_NAME
    ,MAX(KEY_MNTH)                              AS KEY_MNTH
    ,MAX(NO_OF_DAYS)            AS NO_OF_DAYS
        ,MIN(PERIOD_START_DATE)         AS PERIOD_START_DATE
        ,MAX(PERIOD_END_DATE)           AS PERIOD_END_DATE
        ,MIN(PERIOD_START_DTTM)         AS PERIOD_START_DTTM
        ,MAX(PERIOD_END_DTTM)       AS PERIOD_END_DTTM
        ,MIN(CAR_START_DATE)        AS CAR_START_DATE
        ,MAX(CAR_END_DATE)          AS CAR_END_DATE
        ,MAX(CAR_PREPARE_DATE)      AS CAR_PREPARE_DATE
FROM (
SELECT  PCS.TABLE_NAME,
        PCS.PROCESS_NAME,
        (((date_part('year'::varchar(4), (PCS.PROCESS_END_DATE)::timestamp))::int * 100) + (date_part('month'::varchar(5), (PCS.PROCESS_END_DATE)::timestamp))::int) AS KEY_MNTH,
        (PCS.PROCESS_END_DATE - last_day(add_months(PCS.PROCESS_END_DATE, (-1)))) AS NO_OF_DAYS,
        PCS.PROCESS_START_DATE                                  AS PERIOD_START_DATE,
        PCS.PROCESS_END_DATE                                    AS PERIOD_END_DATE,
        (PCS.PROCESS_START_DATE)::timestamp(6)  AS PERIOD_START_DTTM,
        (((PCS.PROCESS_END_DATE)::timestamp(6) + '1'::interval day) + '-0.000001'::interval second) AS PERIOD_END_DTTM,
        PCS.PROCESS_START_DATE AS CAR_START_DATE,
        PCS.PROCESS_END_DATE AS CAR_END_DATE,
        (PCS.PROCESS_END_DATE + 1) AS CAR_PREPARE_DATE
 FROM ( SELECT  CNF.TABLE_NAME,
                        PID.PROCESS_NAME,
                        CASE WHEN (CNF.NUM_MNTH_PREPARE = 99) THEN '1900-01-01'::date
                                     ELSE (last_day(add_months(PID.BUSINESS_DATE, ((-1) * CNF.NUM_MNTH_PREPARE))) + 1) END AS PROCESS_START_DATE,
                        PID.BUSINESS_DATE AS PROCESS_END_DATE
                FROM  ${DB_AGG_MN}.CNF_TABLE_PROCESS_MNTH CNF

                JOIN (  SELECT 'BS_PNSD_PKG_PROF_MNTH'::varchar(30)                              AS TABLE_NAME,
                                case when '${DATE_DATE}'::DATE < last_day(max(BSTM.START_DATE)+ interval '1 day') then '${DATE_DATE}'::DATE
                                else last_day(max(BSTM.START_DATE)+ interval '1 day') END       AS BUSINESS_DATE,
                                        --max(BS_PNSD_PKG_PROF_MNTH.START_DATE)                          AS BUSINESS_DATE,
                                        BSTM.PROCESS_NAME
                                FROM   ${DB_AGG_MN}.BS_PNSD_PKG_PROF_MNTH BSTM
                                GROUP BY 1,BSTM.PROCESS_NAME
                                )PID
                ON    CNF.TABLE_NAME = PID.TABLE_NAME
        WHERE CNF.TABLE_TYPE = 'BS'
       )PCS
 )TMP_CNF
 GROUP BY 1,2;

/*--------------------------------------------------------------------------*/
/*------------------------${DB_STAGE}.TEMP_BS_PNSD_PKG_1-------------------------*/
/*--------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_PNSD_PKG_1;
CREATE TABLE ${DB_STAGE}.TEMP_BS_PNSD_PKG_1 AS
SELECT 
	 BCM.ROOT_SBSCRPN_ID 			AS ROOT_SBSCRPN_ID
	,BCM.CURR_SBSCRPN_ID 			AS CURR_SBSCRPN_ID
	,CNF.PERIOD_END_DATE 			AS PERIOD_END_DATE
	,CNF.PERIOD_START_DATE 			AS PERIOD_START_DATE
	,BCM.KEY_MNTH 					AS KEY_MNTH
	,BCM.FULL_MNTH_FLG 				AS FULL_MNTH_FLG
	,BCM.CURR_OFFER_ID 				AS CURR_OFFER_ID
	,BCM.CURR_OFFER_START_DT 		AS CURR_PACK_START_DT
	,BCM.CURR_OFFER_END_DT 			AS CURR_PACK_END_DT
	,OCUR.PKG_GRP 					AS CURR_PACK_GRP
	,OCUR.PKG_CD 					AS CURR_PACK_CD
	,OCUR.PKG_NM 					AS CURR_PACK_NM
	,OPRV.PKG_CD 					AS PREV_PACK_CD
	,OPRV.PKG_NM 					AS PREV_PACK_NM
	,OCUR.PKG_SEG 					AS PKG_SEG
	,COUNT(OMH.SUBR_ID) 		    AS CHG_MAIN_PKG_CNT
FROM ${DB_AGG_MN}.BS_CUST_MNTH AS BCM
INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1 AS  CNF
ON   BCM.KEY_MNTH  = CNF.KEY_MNTH

LEFT OUTER JOIN ${DB_AGG}.DIM_OFFER  AS OCUR
ON BCM.CURR_OFFER_ID = OCUR.OFFER_ID
		
LEFT OUTER JOIN ${DB_AGG}.DIM_OFFER  AS OPRV
ON BCM.PREV_OFFER_ID = OPRV.OFFER_ID
	
	
LEFT OUTER JOIN ${DB_AGG}.OFFER_MGRT_HIST AS OMH
ON  BCM.ROOT_SBSCRPN_ID = OMH.SUBR_ID
AND OMH.CURR_START_DT BETWEEN  PERIOD_START_DTTM AND PERIOD_END_DTTM
AND OMH.REG_TYPE_CD = '1'

WHERE BCM.KEY_MNTH = CNF.KEY_MNTH
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15;

/*--------------------------------------------------------------------------*/
/*------------------------${DB_STAGE}.TEMP_BS_PNSD_PKG_2-------------------------*/
/*--------------------------------------------------------------------------*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DIM_PKG_SPLMNTRY;
CREATE TABLE ${DB_STAGE}.TEMP_DIM_PKG_SPLMNTRY AS 
SELECT SPRF.CURR_SBSCRPN_ID AS SBSCRPN_ID
    ,DIM.PKG_START_DT
    ,DIM.PKG_CD
    ,DIM.PKG_SNRO_ID
FROM (SELECT DISTINCT CURR_SBSCRPN_ID 
	FROM ${DB_STAGE}.TEMP_BS_PNSD_PKG_1) AS SPRF
JOIN (
select SBSCRPN_ID, PKG_CD, PKG_START_DT, PKG_SNRO_ID
FROM ${DB_AGG}.DIM_PKG_SPLMNTRY
union
select SBSCRPN_ID, PKG_CD, PKG_START_DT, PKG_SNRO_ID
FROM ${DB_AGG}.DIM_PKG_SPLMNTRY_ARCHIVE 
) AS DIM
ON DIM.SBSCRPN_ID = SPRF.CURR_SBSCRPN_ID
;

----------------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_PNSD_PKG_2;
CREATE TABLE ${DB_STAGE}.TEMP_BS_PNSD_PKG_2 AS
SELECT 
			SLG.SUBR_ID AS ROOT_SBSCRPN_ID
			,BCM.KEY_MNTH AS KEY_MNTH
			,CAST(MAX(CASE WHEN DIMP.PROD_CAT = 'VOICE' THEN DPS.PKG_START_DT ELSE NULL END) AS DATE) AS ONTOP_VC_ADDL_PKG_LST_DT
			,CAST(MAX(CASE WHEN DIMP.PROD_CAT = 'DATA'  THEN DPS.PKG_START_DT ELSE NULL END) AS DATE) AS ONTOP_DATA_ADDL_PKG_LST_DT
			,CAST(MAX(CASE WHEN DIMP.PROD_CAT = 'COMBO' THEN DPS.PKG_START_DT ELSE NULL END) AS DATE) AS ONTOP_COMBO_ADDL_PKG_LST_DT
	FROM ${DB_AGG_MN}.BS_CUST_MNTH AS BCM
	INNER JOIN ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1 AS  CNF
    ON   BCM.KEY_MNTH  = CNF.KEY_MNTH
	
	INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SLG
	ON  BCM.ROOT_SBSCRPN_ID = SLG.SUBR_ID
	AND CNF.PERIOD_START_DTTM <= SLG.SBSCRPN_END_DT
	AND CNF.PERIOD_END_DTTM   >= SLG.SBSCRPN_START_DT

	INNER JOIN ${DB_STAGE}.TEMP_DIM_PKG_SPLMNTRY AS DPS
	ON SLG.CURR_SBSCRPN_ID = DPS.SBSCRPN_ID
	
	INNER JOIN 
		( SELECT *
		  FROM (SELECT PKG_CD       AS PKG_CD
                              ,PKG_SNRO_ID  
			      ,PROD_CAT     AS PROD_CAT  
	                  ,ROW_NUMBER() OVER (PARTITION BY PKG_CD,PKG_SNRO_ID ORDER BY PROD_ID DESC ) as RNUM
	          --FROM  ${DB_AGG}.DIM_PROD
                  FROM ${DB_AGG}.DIM_PROD_DIY
                  WHERE PROD_CAT IN ('VOICE', 'DATA', 'COMBO')  
                )TMP
		   WHERE TMP.RNUM = 1
        ) AS DIMP

ON    DPS.PKG_CD       = DIMP.PKG_CD
AND   DPS.PKG_SNRO_ID  = DIMP.PKG_SNRO_ID

WHERE BCM.KEY_MNTH     = CNF.KEY_MNTH
AND   DPS.PKG_START_DT  <= CNF.PERIOD_END_DTTM

GROUP BY 1,2;


/*------------------------------------------------------------------------------------------
*---------------------------------INSERT INTO STAGING TABLE---------------------------------
*-----------------------------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	ROOT_SBSCRPN_ID,
	CURR_SBSCRPN_ID,
	KEY_MNTH,
	FULL_MNTH_FLG,
	CURR_MAIN_PKG_CD,
	CURR_MAIN_PKG_NM,
	CURR_MAIN_PKG_GRP,
	CURR_MAIN_SEG,
	CURR_MAIN_START_DT,
	CURR_MAIN_END_DT,
	CURR_MAIN_END_3MNTH_FLG,
	PREV_MAIN_PKG_NM,
	ONTOP_VC_ADDL_PKG_LST_DT,
	ONTOP_DATA_ADDL_PKG_LST_DT,
	ONTOP_COMBO_ADDL_PKG_LST_DT,
	CHG_MAIN_PKG_CNT
	,START_DATE
	,END_DATE
	,RECORD_DELETED_FLAG
	,CTL_ID
	,PROCESS_ID
	,UPDATE_PROCESS_NAME
	,UPDATE_PROCESS_ID
	,START_TS
	,END_TS
	,BUSINESS_DATE
)
SELECT 
	 TEMP_1.ROOT_SBSCRPN_ID                      AS ROOT_SBSCRPN_ID
	,TEMP_1.CURR_SBSCRPN_ID                      AS CURR_SBSCRPN_ID
	,TEMP_1.KEY_MNTH                             AS KEY_MNTH
	,TEMP_1.FULL_MNTH_FLG                        AS FULL_MNTH_FLG
	,CAST((TEMP_1.CURR_PACK_CD) AS VARCHAR(10))  AS CURR_MAIN_PKG_CD
	,CAST((TEMP_1.CURR_PACK_NM) AS VARCHAR(50))  AS CURR_MAIN_PKG_NM
	,CAST((TEMP_1.CURR_PACK_GRP) AS VARCHAR(50)) AS CURR_MAIN_PKG_GRP
	,CAST((TEMP_1.PKG_SEG) AS VARCHAR(50))       AS CURR_MAIN_SEG
	,TEMP_1.CURR_PACK_START_DT                   AS CURR_MAIN_START_DT
	,TEMP_1.CURR_PACK_END_DT                     AS CURR_MAIN_END_DT
	,CAST((CASE WHEN (LAST_DAY(TEMP_1.CURR_PACK_END_DT)) IS NOT NULL THEN 
	               (CASE WHEN (LAST_DAY(TEMP_1.CURR_PACK_END_DT)) = (LAST_DAY(ADD_MONTHS(TEMP_1.PERIOD_END_DATE, 1))) THEN 1 
						 ELSE (CASE WHEN (LAST_DAY(TEMP_1.CURR_PACK_END_DT)) = (LAST_DAY(ADD_MONTHS(TEMP_1.PERIOD_END_DATE, 2)))THEN 2
						 ELSE (CASE WHEN (LAST_DAY(TEMP_1.CURR_PACK_END_DT)) = (LAST_DAY(ADD_MONTHS(TEMP_1.PERIOD_END_DATE, 3)))THEN 3 
						 ELSE (CASE WHEN (LAST_DAY(TEMP_1.CURR_PACK_END_DT)) >= (LAST_DAY(ADD_MONTHS(TEMP_1.PERIOD_END_DATE, 4)))THEN 4 
						            ELSE 0 
									END) 
							        END) 
							        END) 
						 END) ELSE -1 
		        END) AS INT ) 						    AS CURR_MAIN_END_3MNTH_FLG
	,CAST((TEMP_1.PREV_PACK_NM) AS VARCHAR(50)) 		AS PREV_MAIN_PKG_NM
	,CAST((TEMP_2.ONTOP_VC_ADDL_PKG_LST_DT) AS DATE) 	AS ONTOP_VC_ADDL_PKG_LST_DT
	,CAST((TEMP_2.ONTOP_DATA_ADDL_PKG_LST_DT) AS DATE) 	AS ONTOP_DATA_ADDL_PKG_LST_DT
	,CAST((TEMP_2.ONTOP_COMBO_ADDL_PKG_LST_DT) AS DATE) 	AS ONTOP_COMBO_ADDL_PKG_LST_DT
	,CAST((TEMP_1.CHG_MAIN_PKG_CNT) AS INTEGER) 		AS CHG_MAIN_PKG_CNT
	,'${DATE_DATE}'::DATE AS START_DATE
	,'9999-12-31'::DATE AS END_DATE
	,'0' AS RECORD_DELETED_FLAG
	,'0' AS CTL_ID
	,NULL PROCESS_ID
	,NULL UPDATE_PROCESS_NAME
	,NULL UPDATE_PROCESS_ID
	,'${DATE_DATE} 00:00:00'::TIMESTAMP AS START_TS
	,'9999-12-31 23:59:59'::TIMESTAMP AS END_TS
	,'${DATE_DATE}'::DATE BUSINESS_DATE
FROM ${DB_STAGE}.TEMP_BS_PNSD_PKG_1 AS TEMP_1

LEFT OUTER JOIN ${DB_STAGE}.TEMP_BS_PNSD_PKG_2 AS TEMP_2
ON TEMP_1.ROOT_SBSCRPN_ID = TEMP_2.ROOT_SBSCRPN_ID;

/*---------------------------------------------------------------------------------------------------------
-------------------------------------- drop partition, temp table  ----------------------------------------
---------------------------------------------------------------------------------------------------------*/
--DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_PNSD_PKG_1;
--DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_PNSD_PKG_2;
--DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DIM_PKG_SPLMNTRY;
--DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1;
SELECT DROP_PARTITIONS('${DB_AGG_MN}.BS_PNSD_PKG_PROF_MNTH', left(cast(replace('${DATE_DATE}','-','') as char(8)), 6), left(cast(replace('${DATE_DATE}','-','') as char(8)), 6) ,'true');


