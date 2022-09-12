/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DASH_DASH_TOPPING_001.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :
#  Target Table    :  DTPVTA_DASH.DSB_TOPPING_REVN
                      DTPVTA_DASH.DSB_TOPPING_USER
					  DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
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
#  1.0       Wasin P.         11-11-2021         Initial Version
#  2.0       Naruebej H.      21-06-2022         Add USSD212 for sub Chanel
#  3.0		 Nattawut K.	  19-07-2022		 Add new column APP_ID,APP_NAME Table DTPVTA_DASH.DSB_TOPPING_REVN
########################################################################*/



DELETE FROM DTPVTA_DASH.DSB_TOPPING_REVN WHERE DT = '${DATE_DATE}'::DATE ;
DELETE FROM DTPVTA_DASH.DSB_TOPPING_USER WHERE DT = '${DATE_DATE}'::DATE ;
DELETE FROM DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M WHERE RUN_DATE = '${DATE_DATE}'::DATE ;

---------------------------------------------------------------------------------------------------------------------------------------
--[Step1]  parameter date for fixed 
---------------------------------------------------------------------------------------------------------------------------------------
/*
CREATE LOCAL TEMP TABLE P_DATE  ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
   	MAX(DT)+1 AS START_DT
	,'${DATE_DATE}'::DATE AS END_DT 
	,(('${DATE_DATE}'::DATE) - (MAX(DT)+1)) + 1 AS NO_DAY
	,ADD_MONTHS(('${DATE_DATE}'::DATE) - EXTRACT(DAY FROM ('${DATE_DATE}'::DATE)) + 1, 0) AS START_DT_END_MNTH_ID
	,TO_CHAR(CURRENT_TIMESTAMP(0),'YYYYMMDD_') AS PROC_DT
    	,MAX(DT) AS MAX_DT
	FROM DTPVTA_DASH.DSB_TOPPING_REVN)
;*/
--- Previous P_DATE not support re-run
CREATE LOCAL TEMP TABLE P_DATE  ON COMMIT PRESERVE ROWS AS
(
SELECT 
     '${DATE_DATE}'::DATE AS START_DT
    ,'${DATE_DATE}'::DATE AS END_DT
    ,'${DATE_DATE}'::DATE -1 AS MAX_DT
    ,1 AS NO_DAY
    ,TO_CHAR(CURRENT_TIMESTAMP(0),'YYYYMMDD_') AS PROC_DT
    ,ADD_MONTHS(('${DATE_DATE}'::DATE) - EXTRACT(DAY FROM ('${DATE_DATE}'::DATE)) + 1, 0) AS START_DT_END_MNTH_ID
);

--[Step1.2]  Source : Check data date
SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: Data date of fact daily topping not ready.') END AS VALIDATE_RESULT
	FROM ( 
	       SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           FROM (
                SELECT A.DT
                ,MAX(B.NO_DAY) AS NDAY
                FROM DTPVTA.FCT_DAIL_TOPPING AS A
                INNER JOIN P_DATE AS B
                ON A.DT BETWEEN B.START_DT AND B.END_DT
                GROUP BY 1
                )AS X
          HAVING COUNT(DT) = MAX(NDAY) 
    ) AS TMP;


--[Step 2]  Source : Check data trend
SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: Unusual threshold of postpaid topping.') END AS VALIDATE_RESULT
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           FROM (
           
                SELECT A.DT
                ,MAX(B.NO_DAY) AS NDAY
           	    ,SUM(A.REVN_AMT) AS REVN_AMNT
                FROM DTPVTA.FCT_DAIL_TOPPING AS A
                INNER JOIN P_DATE AS B
                ON A.DT BETWEEN B.START_DT AND B.END_DT
           	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
           	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
           	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                AND A.ACCT_TYPE = 'Postpaid' 
                GROUP BY 1
                
                )AS X
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
           ON X.REVN_AMNT BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'PRE_TOPP_PO_TOTAL'
           HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;
	
SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: Unusual threshold of postpaid indy digital topping.') END AS VALIDATE_RESULT
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           FROM (
                SELECT A.DT
                ,MAX(B.NO_DAY) AS NDAY
           	    ,SUM(A.REVN_AMT) AS REVN_AMNT
                FROM DTPVTA.FCT_DAIL_TOPPING AS A
                INNER JOIN P_DATE AS B
                ON A.DT BETWEEN B.START_DT AND B.END_DT
           	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
           	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
           	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                AND A.ACCT_CLASS_CD = 'I' 
                AND A.ACCT_TYPE = 'Postpaid' 
                AND A.CHNL_GRP = 'Self Service'
                AND A.CHNL_CAT = 'Digital'
                AND A.CHNL_SYSTEM =  'Static'  
                GROUP BY 1
                )AS X
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
           ON X.REVN_AMNT < Y.VAL_MAX
           AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'PRE_TOPP_PO_DIGI_STATICS'
           HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;
	
SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: Unusual threshold of postpaid recurring topping.') END AS VALIDATE_RESULT
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           FROM (
                SELECT A.DT
                ,MAX(B.NO_DAY) AS NDAY
           	 ,SUM(A.REVN_AMT) AS REVN_AMNT
                           FROM DTPVTA.FCT_DAIL_TOPPING AS A
                           INNER JOIN P_DATE AS B
                           ON A.DT BETWEEN B.START_DT AND B.END_DT
                      	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
                      	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
                      	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                AND A.ACCT_CLASS_CD = 'I' 
                AND A.ACCT_TYPE = 'Postpaid' 
                AND A.CHNL_GRP = 'Recurring'   
                GROUP BY 1
                )AS X
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
           ON X.REVN_AMNT < Y.VAL_MAX
           AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'PRE_TOPP_PO_RECURRING'
           HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;

SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: Unusual threshold of prepaid topping.') END AS VALIDATE_RESULT
	FROM ( 
            SELECT COUNT(DT) AS NDT
            ,MAX(NDAY) AS MAX_NDAY
            FROM (
                 SELECT A.DT
                 ,MAX(B.NO_DAY) AS NDAY
            	 ,SUM(A.REVN_AMT) AS REVN_AMNT
                            FROM DTPVTA.FCT_DAIL_TOPPING AS A
                            INNER JOIN P_DATE AS B
                            ON A.DT BETWEEN B.START_DT AND B.END_DT
                       	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
                       	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
                       	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                 AND A.ACCT_TYPE = 'Prepaid' 
                 GROUP BY 1
                 )AS X
            LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
            ON X.REVN_AMNT BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'PRE_TOPP_PP_TOTAL'
            HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;

SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: Unusual threshold of prepaid digital topping.') END AS VALIDATE_RESULT
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           FROM (
                SELECT A.DT
                ,MAX(B.NO_DAY) AS NDAY
           	 ,SUM(A.REVN_AMT) AS REVN_AMNT
                           FROM DTPVTA.FCT_DAIL_TOPPING AS A
                           INNER JOIN P_DATE AS B
                           ON A.DT BETWEEN B.START_DT AND B.END_DT
                      	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
                      	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
                      	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                AND A.ACCT_CLASS_CD = 'I' 
                AND A.ACCT_TYPE = 'Prepaid' 
                AND A.CHNL_GRP = 'Self Service'
                AND A.CHNL_CAT = 'Digital'
                AND A.CHNL_SYSTEM =  'Static'  
                GROUP BY 1
                )AS X
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
           ON X.REVN_AMNT < Y.VAL_MAX
           AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'PRE_TOPP_PP_DIGI_STATICS'
           HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;

SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: Unusual threshold of prepaid recurring topping.') END AS VALIDATE_RESULT
	FROM ( 
            SELECT COUNT(DT) AS NDT
            ,MAX(NDAY) AS MAX_NDAY
            FROM (
                 SELECT A.DT
                 ,MAX(B.NO_DAY) AS NDAY
            	 ,SUM(A.REVN_AMT) AS REVN_AMNT
                            FROM DTPVTA.FCT_DAIL_TOPPING AS A
                            INNER JOIN P_DATE AS B
                            ON A.DT BETWEEN B.START_DT AND B.END_DT
                       	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
                       	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
                       	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                 AND A.ACCT_CLASS_CD = 'I' 
                 AND A.ACCT_TYPE = 'Prepaid' 
                 AND (CASE 
                       WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
                       ELSE CHNL_GRP 
                      END) = 'Recurring'     
                 GROUP BY 1
                 )AS X
            LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
            ON X.REVN_AMNT < Y.VAL_MAX
            AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'PRE_TOPP_PP_RECURRING'
            HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;

SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2302: Unusual threshold of prepaid retail sales') END AS VALIDATE_RESULT
	FROM ( 
            SELECT COUNT(DT) AS NDT
            ,MAX(NDAY) AS MAX_NDAY
            FROM (
                 SELECT A.DT
                 ,MAX(B.NO_DAY) AS NDAY
            	 ,SUM(A.REVN_AMT) AS REVN_AMNT
                            FROM DTPVTA.FCT_DAIL_TOPPING AS A
                            INNER JOIN P_DATE AS B
                            ON A.DT BETWEEN B.START_DT AND B.END_DT
                       	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
                       	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
                       	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                            AND A.ACCT_CLASS_CD = 'I' 
                            AND A.ACCT_TYPE = 'Prepaid' 
                            AND A.CHNL_GRP = 'Sale'
                            AND A.CHNL_CAT = 'Retail Sales'  
                 GROUP BY 1
                 )AS X
            LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
            ON X.REVN_AMNT BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'PRE_TOPP_PP_RETAIL_SALES'
            HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;

SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2303: Unusual threshold of prepaid whole sales') END AS VALIDATE_RESULT
	FROM ( 
            SELECT COUNT(DT) AS NDT
            ,MAX(NDAY) AS MAX_NDAY
            FROM (
                 SELECT A.DT
                 ,MAX(B.NO_DAY) AS NDAY
            	 ,SUM(A.REVN_AMT) AS REVN_AMNT
                            FROM DTPVTA.FCT_DAIL_TOPPING AS A
                            INNER JOIN P_DATE AS B
                            ON A.DT BETWEEN B.START_DT AND B.END_DT
                       	    WHERE --UPPER(A.PKG_NM) NOT LIKE ALL ('%INSTALLMENT%','%DV_FINANCING%')
                       	    (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') 
                       	    AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
                            AND A.ACCT_CLASS_CD = 'I' 
                            AND A.ACCT_TYPE = 'Prepaid' 
                            AND A.CHNL_GRP = 'Sale'
                            AND A.CHNL_CAT = 'Whole Sales'  
                 GROUP BY 1
                 )AS X
            LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
            ON X.REVN_AMNT BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'DAIL_TOPPPING_FEE_BY_CHANNEL'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'PRE_TOPP_PP_WHOLE_SALES'
            HAVING COUNT(DT) = MAX(NDAY)

    ) AS TMP;











-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---- [Step18] UPDATE DASHBAORD TABLE  : Update table topping revenue table for dashboard
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/*delete from DTPVTA_ADHOC.CVM_DSB_TOPPING_REVN where dt in (select distinct dt as del_dt from vol_topping_subr_merge);*/
-- DELETE FROM DTPVTA_DASH.DSB_TOPPING_REVN WHERE DT BETWEEN (SELECT MIN(start_dt) FROM p_date) AND  (SELECT MAX(end_dt) FROM p_date);


insert into DTPVTA_DASH.DSB_TOPPING_REVN
(SUBR_TYPE
,mnth_id
,day_id
,dt
,PKG_CD
,pkg_nm
,pkg_grup
,validity
,pkg_fee
,chnl_type
,user_chnl
,user_code
,zone_shelf
,PARTNER_NAME
,aou_grup
,sim_spcl_type
,ACCT_CLASS_CD
,CHNL_LV1
,CHNL_LV2
,CHNL_LV3
,CHNL_LV4
,CHNL_LV5
,measure_flg
,cnt
,revn_amnt
,PROC_DT
,MDD_APP_ID
,APP_NAME
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
select Z.ACCT_TYPE AS SUBR_TYPE
, CAST(TO_CHAR(Z.DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
, CAST(TO_CHAR(Z.DT,'DD') AS NUMERIC) AS DAY_ID

--##
, Z.DT
, Z.PKG_CD
, Z.PKG_NM
, Z.PKG_GRP AS PKG_GRUP
, Z.VALIDITY
, Z.FEE_RATE  AS PKG_FEE
, Z.USER_CHNL_TYPE AS CHNL_TYPE
, case when Z.USER_CHNL = 'dtac Shop' then 'dtac Center' else Z.USER_CHNL end as user_chnl
, case when Z.USER_CHNL in ('Call Center', 'dtac Shop', 'Service Hall','dtac Center','Key Account') then '-' else trim(z.TOPPING_BY) end as user_code
, CASE WHEN Z.CHNL_CAT = 'Digital' THEN Z.CHNL_SYSTEM END AS ZONE_SHELF
, CASE WHEN Z.CHNL_CAT = 'Digital' THEN Z.CHNL_TYPE END AS PARTNER_NAME 
,Z.AOU_GRP AS AOU_GRUP
,Z.SIM_TYPE AS SIM_SPCL_TYPE
,Z.ACCT_CLASS_CD
,CASE WHEN Z.ACCT_CLASS_CD = 'I' THEN 'Indy'
      WHEN Z.ACCT_CLASS_CD = 'S' THEN 'SME'
      WHEN Z.ACCT_CLASS_CD = 'C' THEN 'Corporate'
 ELSE 'N/A' END AS CHNL_LV1
 
--##20210825 
--,Z.CHNL_GRP AS CHNL_LV2
, CASE 
     WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
     WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
     ELSE CHNL_GRP 
   END AS CHNL_LV2

--,Z.CHNL_CAT AS CHNL_LV3
, CASE 
    WHEN ACCT_TYPE = 'Postpaid' AND CHNL_CAT IN ('Key Account', 'Machine', 'Retail Sales') THEN 'Others' 
    WHEN ACCT_TYPE = 'Prepaid'  AND CHNL_CAT IN ('Machine') THEN 'Branded' 
    ELSE CHNL_CAT 
  END AS CHNL_LV3  
   

,Z.CHNL_TYPE AS CHNL_LV4
,Z.CHNL_SYSTEM AS CHNL_LV5
, CASE 
        WHEN UPPER(Z.ACCT_TYPE) = 'PREPAID' 
            AND Z.ACCT_CLASS_CD IN ('I')
            AND Z.PKG_GRP IN ('VOICE', 'DATA', 'COMBO')	
            AND Z.PKG_CD LIKE '2%'	
            AND Z.PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308') /* 2G -- > 3G */
            THEN 'Y'
        WHEN UPPER(Z.ACCT_TYPE) = 'POSTPAID' 
            AND Z.ACCT_CLASS_CD IN ('I')
            AND Z.PKG_GRP IN ('VOICE', 'DATA', 'COMBO', 'SMS', 'MMS')
            AND Z.PKG_CD LIKE '2%'
            AND Z.PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308') /* 2G -- > 3G */
            THEN 'Y'
        ELSE 'N' END measure_flg
--##
, SUM(Z.NO_TXN) AS CNT
, SUM(Z.REVN_AMT) AS REVN_AMNT
, 'XXXX_XXXX' as PROC_DT 
--## add MDD_APP_ID,APP_NAME Ref: SR86565
, z.MDD_APP_ID
, im.APP_NAME
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID}::INT AS EXECUTION_ID   
,'DASH_TOPPING'    AS PROCESS_NAME   
,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
FROM DTPVTA.FCT_DAIL_TOPPING AS z 
left join DTPVTA.IM_DGT_MDD_APP_MASTER im
on z.MDD_APP_ID = im.APP_ID
WHERE 1= 1
AND z.dt BETWEEN (SELECT MIN(start_dt) FROM p_date) AND  (SELECT MAX(end_dt) FROM p_date)
AND (UPPER(Z.PKG_NM) NOT LIKE ('%INSTALLMENT%') AND UPPER(Z.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
				
AND Z.REVN_AMT <> 0
GROUP BY 1,2, 3, 4, 5, 6, 7, 8 ,9 ,10, 11, 12, 13, 14, 15, 16, 17, 18,19,20,21,22,23,26,27,28,29,30,31,32
;

------------------------------------------------------
--.IF ERRORCODE <> 0 THEN .QUIT 9004
------------------------------------------------------

UPDATE DTPVTA_DASH.DSB_TOPPING_REVN
SET PROC_DT = B.PROC_DT
FROM P_DATE B 
WHERE  DTPVTA_DASH.DSB_TOPPING_REVN.DT BETWEEN B.START_DT AND B.END_DT
AND DTPVTA_DASH.DSB_TOPPING_REVN.PROC_DT = 'XXXX_XXXX'
;


/* ------------------------------------------ */
/* ***** 1_topping_users_v1.0.sql **** */
/* ------------------------------------------ */
-- DELETE FROM DTPVTA_DASH.DSB_TOPPING_USER WHERE DT BETWEEN (SELECT MIN(start_dt) FROM p_date) AND  (SELECT MAX(end_dt) FROM p_date);
/*
delete from DTPVTA_DASH.DSB_TOPPING_USER where dt between  '2018-02-01' and '2018-02-18' ;-- and '2017-11-30'; ----> please change start date befor run
*/
insert into DTPVTA_DASH.DSB_TOPPING_USER
(mnth_id
,day_id
,dt
,SUBR_TYPE
,aou_grup
,sim_type
,ACCT_CLASS_CD
,topping_revn0_all
,topping_revn1_sale
,topping_revn1_self
,topping_revn2_digital
,topping_revn2_ussd
,topping_revn2_cmtcmp
,topping_cnt0_all
,topping_cnt1_sale
,topping_cnt1_self
,topping_cnt2_digital
,topping_cnt2_ussd
,topping_cnt2_cmtcmp
,topping_usub0_alll
,topping_usub1_sale
,topping_usub1_self
,topping_usub2_digital
,topping_usub2_ussd
,topping_usub2_cmtcmp
,topping_usubMTD0_all
,topping_usubMTD1_sale
,topping_usubMTD1_self
,topping_usubMTD2_digital
,topping_usubMTD2_ussd
,topping_usubMTD2_cmtcmp
,PROC_DT
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
select 
 CAST(TO_CHAR(Z.DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
, CAST(TO_CHAR(Z.DT,'DD') AS NUMERIC) AS DAY_ID

, DT
, ACCT_TYPE AS SUBR_TYPE
, AOU_GRP AS AOU_GRUP
, SIM_TYPE
, ACCT_CLASS_CD

, sum(REVN_AMT) topping_revn0_all


--##20210825
--, sum(case when CHNL_GRP = 'Sale' then REVN_AMT else 0 end) topping_revn1_sale
--, sum(case when CHNL_GRP = 'Self Service' then REVN_AMT else 0 end) topping_revn1_self
, sum(case when (CASE 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
                    ELSE CHNL_GRP 
               END) = 'Sale' then REVN_AMT else 0 end) topping_revn1_sale

, sum(case when (CASE 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
                    ELSE CHNL_GRP 
               END)  = 'Self Service' then REVN_AMT else 0 end) topping_revn1_self
			   
			   
, sum(case when CHNL_CAT = 'Digital' then REVN_AMT else 0 end) topping_revn2_digital
, sum(case when CHNL_CAT = 'USSD' then REVN_AMT else 0 end) topping_revn2_ussd
, sum(case when CHNL_CAT = 'CMT+CMP' then REVN_AMT else 0 end) topping_revn2_cmtcmp

, sum(NO_TXN) topping_cnt0_all

--##20210825
--, sum(case when CHNL_GRP = 'Sale' then NO_TXN else 0 end) topping_cnt1_sale
--, sum(case when CHNL_GRP = 'Self Service' then NO_TXN else 0 end) topping_cnt1_self
, sum(case when  (CASE 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
                    ELSE CHNL_GRP 
               END) = 'Sale' then NO_TXN else 0 end) topping_cnt1_sale
, sum(case when  (CASE 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
                    ELSE CHNL_GRP 
               END) = 'Self Service' then NO_TXN else 0 end) topping_cnt1_self

, sum(case when CHNL_CAT = 'Digital' then NO_TXN else 0 end) topping_cnt2_digital
, sum(case when CHNL_CAT = 'USSD' then NO_TXN else 0 end) topping_cnt2_ussd
, sum(case when CHNL_CAT = 'CMT+CMP' then NO_TXN else 0 end) topping_cnt2_cmtcmp

, count(distinct subr_id) topping_usub0_alll

--##20210825
--, count(distinct case when CHNL_GRP = 'Sale' then subr_id else null end) topping_usub1_sale
--, count(distinct case when CHNL_GRP = 'Self Service' then subr_id else null end) topping_usub1_self
, count(distinct case when (CASE 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
                    ELSE CHNL_GRP 
               END) = 'Sale' then subr_id else null end) topping_usub1_sale
, count(distinct case when (CASE 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
                    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
                    ELSE CHNL_GRP 
               END) = 'Self Service' then subr_id else null end) topping_usub1_self


, count(distinct case when CHNL_CAT = 'Digital' then subr_id else null end) topping_usub2_digital
, count(distinct case when CHNL_CAT = 'USSD' then subr_id else null end) topping_usub2_ussd
, count(distinct case when CHNL_CAT = 'CMT+CMP' then subr_id else null end) topping_usub2_cmtcmp

, cast(0 as integer) as   topping_usubMTD0_all
, cast(0 as integer) as   topping_usubMTD1_sale
, cast(0 as integer) as   topping_usubMTD1_self
, cast(0 as integer) as   topping_usubMTD2_digital
, cast(0 as integer) as   topping_usubMTD2_ussd
, cast(0 as integer) as   topping_usubMTD2_cmtcmp
, 'XXXX_XXXX' as PROC_DT /* d.PROC_DT */
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,${EXECUTION_ID}::INT AS EXECUTION_ID   
,'DASH_TOPPING'    AS PROCESS_NAME   
,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
FROM DTPVTA.FCT_DAIL_TOPPING AS z 
WHERE 1= 1
AND z.dt BETWEEN (SELECT MIN(start_dt) FROM p_date) AND  (SELECT MAX(end_dt) FROM p_date)
AND (UPPER(Z.PKG_NM) NOT LIKE ('%INSTALLMENT%') AND UPPER(Z.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
AND Z.REVN_AMT <> 0
AND ( CASE 
        WHEN UPPER(ACCT_TYPE) = 'PREPAID' 
            AND ACCT_CLASS_CD IN ('I')
            AND PKG_GRP IN ('VOICE', 'DATA', 'COMBO')
            AND PKG_CD LIKE '2%'
            AND PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308')
            THEN 'Y'
        WHEN UPPER(ACCT_TYPE) = 'POSTPAID' 
            AND ACCT_CLASS_CD IN ('I')
            AND PKG_GRP IN ('VOICE', 'DATA', 'COMBO', 'SMS', 'MMS')
            AND PKG_CD LIKE '2%'
            AND PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308')
            THEN 'Y'
        ELSE 'N' END ) = 'Y' 

group by 1,2,3,4,5,6,7,33,34,35,36--,32
;


UPDATE  DTPVTA_DASH.DSB_TOPPING_USER
SET PROC_DT = B.PROC_DT
FROM P_DATE as B 
WHERE  DTPVTA_DASH.DSB_TOPPING_USER.DT BETWEEN B.START_DT AND B.END_DT
AND DTPVTA_DASH.DSB_TOPPING_USER.PROC_DT = 'XXXX_XXXX'
;


 
CREATE LOCAL TEMP TABLE TMP_MTD ON COMMIT PRESERVE ROWS AS 
(
SELECT   CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
, SUBR_ID
, ACCT_TYPE AS SUBR_TYPE
, AOU_GRP AS AOU_GRUP
, SIM_TYPE
, ACCT_CLASS_CD
--, CHNL_GRP AS CHNL_LV2
--, CHNL_CAT AS CHNL_LV3

--##20210825 
--,CHNL_GRP AS CHNL_LV2
--,CHNL_CAT AS CHNL_LV3

, CASE 
     WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
     WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
     ELSE CHNL_GRP 
   END AS CHNL_LV2

, CASE 
    WHEN ACCT_TYPE = 'Postpaid' AND CHNL_CAT IN ('Key Account', 'Machine', 'Retail Sales') THEN 'Others' 
    WHEN ACCT_TYPE = 'Prepaid'  AND CHNL_CAT IN ('Machine') THEN 'Branded' 
    ELSE CHNL_CAT 
  END AS CHNL_LV3 
    
, DT
--, PKG_GRP
--, PKG_CD
FROM DTPVTA.FCT_DAIL_TOPPING 
WHERE 1= 1
AND DT BETWEEN (SELECT MIN(START_DT_END_MNTH_ID) FROM p_date) AND  (SELECT MAX(end_dt) FROM p_date)
AND (UPPER(PKG_NM) NOT LIKE ('%INSTALLMENT%') AND UPPER(PKG_NM) NOT LIKE ('%DV_FINANCING%'))
AND REVN_AMT <> 0
AND (CASE 
        WHEN UPPER(ACCT_TYPE) = 'PREPAID' 
            AND  ACCT_CLASS_CD IN ('I')
            AND  PKG_GRP IN ('VOICE', 'DATA', 'COMBO')
            AND  PKG_CD LIKE '2%'
            AND  PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308') /* 2G -- > 3G */
            THEN 'Y'
        WHEN UPPER(ACCT_TYPE) = 'POSTPAID' 
            AND  ACCT_CLASS_CD IN ('I')
            AND  PKG_GRP IN ('VOICE', 'DATA', 'COMBO', 'SMS', 'MMS')
            AND  PKG_CD LIKE '2%'
            AND  PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308') /* 2G -- > 3G */
            THEN 'Y'
        ELSE 'N' END ) = 'Y'            
)
;

--WAIT
-- update mtd all (level0)
update DTPVTA_DASH.DSB_TOPPING_USER
set topping_usubMTD0_all = z.mtd_sub
from (
		select a.mnth_id,a.subr_type, aou_grup, sim_type, acct_class_cd, a.min_dt, count(distinct a.subr_id) mtd_sub
		from 
			( 
			SELECT MNTH_ID
            , SUBR_ID
			, SUBR_TYPE
			, AOU_GRUP
			, SIM_TYPE
			, ACCT_CLASS_CD
			, MIN(DT) AS MIN_DT
			, COUNT(DISTINCT DT) CNT_DT
			FROM  TMP_MTD
			group by 1,2,3,4,5,6
			) a
		group by 1,2,3,4,5,6
)as  z
where DTPVTA_DASH.DSB_TOPPING_USER.mnth_id = z.mnth_id
and DTPVTA_DASH.DSB_TOPPING_USER.subr_type = z.subr_type
and DTPVTA_DASH.DSB_TOPPING_USER.aou_grup = z.aou_grup
and DTPVTA_DASH.DSB_TOPPING_USER.sim_type = z.sim_type
and DTPVTA_DASH.DSB_TOPPING_USER.acct_class_cd = z.acct_class_cd
and DTPVTA_DASH.DSB_TOPPING_USER.dt = z.min_dt
;


-- update mtd all (level1)
update DTPVTA_DASH.DSB_TOPPING_USER
set topping_usubMTD1_sale = z.mtd_sub_sale
, topping_usubMTD1_self = z.mtd_sub_self
from (select b.mnth_id
            , b.subr_type
			, b.aou_grup
			, b.sim_type
			, b.acct_class_cd
			, b.min_dt
			, sum(b.mtd_sub_sale) mtd_sub_sale
			, sum(b.mtd_sub_self) mtd_sub_self
	 	from (select  a.mnth_id
                    , a.subr_type
					, a.aou_grup
					, a.sim_type
					, a.acct_class_cd
					, a.min_dt
					, count(distinct case when a.CHNL_LV2 = 'Sale' then a.subr_id else null end) mtd_sub_sale
					, count(distinct case when a.CHNL_LV2 = 'Self Service' then a.subr_id else null end) mtd_sub_self
				from ( select mnth_id
                            , subr_id 
							, subr_type
							, aou_grup
							, sim_type
							, acct_class_cd
							, CHNL_LV2
							, min(dt) as min_dt							
							FROM  TMP_MTD
							group by 1,2,3,4,5,6,7
					) a  /* --> temp table in subscriber level */
			 group by 1,2,3,4,5,6
			)  b 
	 group by 1,2,3,4,5,6
	) z

where  DTPVTA_DASH.DSB_TOPPING_USER.mnth_id = z.mnth_id
and DTPVTA_DASH.DSB_TOPPING_USER.subr_type = z.subr_type
and DTPVTA_DASH.DSB_TOPPING_USER.aou_grup = z.aou_grup
and DTPVTA_DASH.DSB_TOPPING_USER.sim_type = z.sim_type
and DTPVTA_DASH.DSB_TOPPING_USER.acct_class_cd = z.acct_class_cd
and DTPVTA_DASH.DSB_TOPPING_USER.dt = z.min_dt
;


-- update mtd all (level2)
update DTPVTA_DASH.DSB_TOPPING_USER
set topping_usubMTD2_digital = z.mtd_sub_digital
, topping_usubMTD2_ussd = z.mtd_sub_ussd
, topping_usubMTD2_cmtcmp = z.mtd_sub_cmtcmp

from (select b.mnth_id,b.subr_type, b.aou_grup, b.sim_type, b.acct_class_cd, b.min_dt, sum(b.mtd_sub_digital) mtd_sub_digital, sum(b.mtd_sub_ussd) mtd_sub_ussd, sum(b.mtd_sub_cmtcmp) mtd_sub_cmtcmp
	 	from (select a.mnth_id
        , a.subr_type
        , a.aou_grup
        , a.sim_type
        , a.acct_class_cd
        , a.min_dt
        , count(distinct case when a.CHNL_LV3 = 'Digital' then a.subr_id else null end) mtd_sub_digital
        , count(distinct case when a.CHNL_LV3 = 'USSD' then a.subr_id else null end) mtd_sub_ussd
        , count(distinct case when a.CHNL_LV3 = 'CMT+CMP' then a.subr_id else null end) mtd_sub_cmtcmp
				from ( select mnth_id
                , subr_id 
				, subr_type
				, aou_grup
				, sim_type
				, acct_class_cd
				, CHNL_LV3
				, min(dt) as min_dt 
				FROM  TMP_MTD   
				group by 1,2,3,4,5,6,7 ) a  /* --> temp table in subscriber level */
		group by 1,2,3,4,5,6 )  b 
group by 1,2,3,4,5,6) z

where DTPVTA_DASH.DSB_TOPPING_USER.mnth_id = z.mnth_id
and DTPVTA_DASH.DSB_TOPPING_USER.subr_type = z.subr_type
and DTPVTA_DASH.DSB_TOPPING_USER.aou_grup = z.aou_grup
and DTPVTA_DASH.DSB_TOPPING_USER.sim_type = z.sim_type
and DTPVTA_DASH.DSB_TOPPING_USER.acct_class_cd = z.acct_class_cd
and DTPVTA_DASH.DSB_TOPPING_USER.dt = z.min_dt
;

----------------------------------------------------
--MASTER DATE FOR REPORT
----------------------------------------------------

CREATE LOCAL TEMP TABLE MAST_DATE_LST6M ON COMMIT PRESERVE ROWS AS 
(

   
   SELECT MAX(END_DT) AS MAX_RUN_DATE
   , CAST(TO_CHAR(MAX(END_DT),'DD')AS NUMERIC) AS MAX_DATE
  -- , CAST(CAST(MAX(END_DT) AS DATE FORMAT 'DD') || '' AS INT) AS MAX_DATE
   , ADD_MONTHS(MAX(END_DT) - EXTRACT(DAY FROM MAX(END_DT)) + 1,  -03) AS LST06MNTH_DATE
   , ADD_MONTHS(MAX(END_DT) - (EXTRACT(DAY FROM MAX(END_DT))) + 1, +1) - 1 AS EOM_MAX_DATE 
   --, CASE WHEN MAX(END_DT) = EOM_MAX_DATE THEN 'Y' ELSE 'N' END AS EOM_FLG
   , CASE WHEN MAX(END_DT) = (ADD_MONTHS(MAX(END_DT) - (EXTRACT(DAY FROM MAX(END_DT))) + 1, +1) - 1) THEN 'Y' ELSE 'N' END AS EOM_FLG
   FROM P_DATE
   
)
;


--DELETE FROM DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M ALL;
 
-- DELETE FROM DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M 
-- WHERE (RUN_DATE < (SELECT LST06MNTH_DATE FROM MAST_DATE_LST6M))
-- OR (RUN_DATE BETWEEN (SELECT MIN(start_dt) FROM p_date) AND (SELECT MAX(end_dt) FROM p_date))
-- ; 



  
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , A.ACCT_TYPE
    , A.PKG_CD  
    , A.PKG_NM  
    , CASE 
            WHEN UPPER(ACCT_TYPE) = 'PREPAID' 
                AND A.ACCT_CLASS_CD IN ('I')
                AND A.PKG_GRP IN ('VOICE', 'DATA', 'COMBO')
                AND A.PKG_CD LIKE '2%'
                AND A.PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308') /* 2G -- > 3G */
                THEN 'Y'
            WHEN UPPER(ACCT_TYPE) = 'POSTPAID' 
                AND A.ACCT_CLASS_CD IN ('I')
                AND A.PKG_GRP IN ('VOICE', 'DATA', 'COMBO', 'SMS', 'MMS')
                AND A.PKG_CD LIKE '2%'
                AND A.PKG_CD NOT IN ('21250305', '21250295' , '21250296', '21250308') /* 2G -- > 3G */
                THEN 'Y'
           ELSE 'N' END MEASURE_FLG         
--    , CASE WHEN ACCT_CLASS_CD = 'I' THEN 'Indy'
--               WHEN ACCT_CLASS_CD = 'S' THEN 'SME'
--               WHEN ACCT_CLASS_CD = 'C' THEN 'Corporate'
--          ELSE '-' END   AS ACCT_CLASS_CHNL		 

      --##PUM FIX ACCT_CLASS_CD
    , CASE    WHEN ACCT_CLASS_CD = 'S' THEN 'SME'
               WHEN ACCT_CLASS_CD = 'C' THEN 'Corporate'
       ELSE 'Indy' END   AS ACCT_CLASS_CHNL	

    --##20210916
    --, A.CHNL_GRP AS GROUP_CHNL
	, CASE 
        WHEN ACCT_TYPE = 'Prepaid'  AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
        WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Sale' 
        ELSE CHNL_GRP 
      END AS GROUP_CHNL
  
  	--##20210916
    --, A.CHNL_CAT AS MAIN_CHNL
	, CASE 
       WHEN ACCT_TYPE = 'Postpaid' AND CHNL_CAT IN ('Key Account', 'Machine', 'Retail Sales') THEN 'Others' 
       WHEN ACCT_TYPE = 'Prepaid' AND CHNL_CAT IN ('Machine') THEN 'Branded' 
       ELSE CHNL_CAT 
     END AS MAIN_CHNL
  
  
    --##20210916
    --, A.CHNL_TYPE AS SUB_CHNL
   	,CASE 
       WHEN CHNL_CAT = 'Digital' AND CHNL_TYPE = 'dtac app' THEN 'DTAC APP' 
       WHEN CHNL_CAT = 'Digital' AND CHNL_SYSTEM = 'Static' THEN 'DTAC APP' 
       WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SMS%' THEN 'SMS URL' 
       WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%PROMO-END%' THEN 'SMS URL' 
       WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SEM%' THEN 'SEM' 
       WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'PDCMPMKT' THEN '*500' 
       WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USD103MM' THEN 'UMB' 
       WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USSD212'  THEN '*212'
       WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USSD222'  THEN '*222' 
       ELSE 'Other' 
     END AS SUB_CHNL
  
    , A.CHNL_SYSTEM AS SYSTEM_CHNL     
    , A.PKG_GRP AS PK_GROUP
    , A.VALIDITY    
    , SUM(A.NO_TXN) AS TXN_CNT
    , SUM(A.REVN_AMT) AS REVN_AMNT
    , COUNT(DISTINCT CASE WHEN A.REVN_AMT > 0 THEN A.SUBR_ID END) AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  DTPVTA.FCT_DAIL_TOPPING AS A
    WHERE (UPPER(A.PKG_NM) NOT LIKE ('%INSTALLMENT%') AND UPPER(A.PKG_NM) NOT LIKE ('%DV_FINANCING%'))
      AND A.REVN_AMT <> 0
	  AND A.DT BETWEEN (SELECT MIN(start_dt) FROM p_date) AND  (SELECT MAX(end_dt) FROM p_date)
    GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 20, 21, 22, 23
;


--===============================================================
--INSERT DUMMY CHANNEL FOR REPORT LAYOUT
--PP
--===============================================================

--===============================================================
--## SALE ##
--===============================================================
--## Retail Sales
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Retail Sales' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;


--## Branded
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Branded' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;


--## Call Center
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Call Center' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;

--## Direct Sales
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Direct Sales' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;


--## Whole Sales
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Whole Sales' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;


--## Key Account
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Key Account' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;


--## Modern Trade
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Modern Trade' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;

--## Financial Service
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Sale' AS GROUP_CHNL
    , 'Financial Service' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;



--===============================================================
--## Self Service
--===============================================================
--## USSD *103 *104
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Self Service' AS GROUP_CHNL
    , 'USSD' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;

--## USSD *222 *500
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Self Service' AS GROUP_CHNL
    , 'CMT+CMP' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;


--##Digital/DTAC APP 
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Self Service' AS GROUP_CHNL
    , 'Digital' AS MAIN_CHNL
	--##20210916
	--, 'dtac app' AS SUB_CHNL
    , 'DTAC APP' AS SUB_CHNL 
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;
--##Digital/SMS URL 
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Self Service' AS GROUP_CHNL
    , 'Digital' AS MAIN_CHNL
	--##20210916
    --, 'SMS' AS SUB_CHNL	
    , 'SMS URL' AS SUB_CHNL 
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;
--##Digital/SEM 
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Self Service' AS GROUP_CHNL
    , 'Digital' AS MAIN_CHNL
    , 'SEM' AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;
--##Digital/Other 
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Self Service' AS GROUP_CHNL
    , 'Digital' AS MAIN_CHNL
    , 'Other' AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;

--## IVR
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Indy' AS ACCT_CLASS_CHNL		  
    , 'Self Service' AS GROUP_CHNL
    , 'IVR' AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;

--===============================================================
--## Recurring
--===============================================================


INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    , 'Indy' AS ACCT_CLASS_CHNL		  
    , 'Recurring' AS GROUP_CHNL
    , NULL AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;

--===============================================================
--## Corporate
--===============================================================
INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'Corporate' AS ACCT_CLASS_CHNL		  
    , NULL AS GROUP_CHNL
    , NULL AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;

--===============================================================
--## SME
--===============================================================

INSERT INTO DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
(MNTH_TXT
,DAY_TXT
,MTD_FLG
,MNTH_ID
,RUN_DATE
,ACCT_TYPE
,PKG_CD
,PKG_NM
,MEASURE_FLG
,ACCT_CLASS_CHNL
,GROUP_CHNL
,MAIN_CHNL
,SUB_CHNL
,SYSTEM_CHNL
,PK_GROUP
,VALIDITY
,TXN_CNT
,REVN_AMNT
,NSUB
,BUSINESS_DATE
,EXECUTION_ID   
,PROCESS_NAME   
,DW_LAST_UPDATE_TIME)
    SELECT
      A.DT - (EXTRACT(DAY FROM A.DT)) + 1 AS MNTH_TXT
	, TO_CHAR(DT,'DD') AS DAY_TXT
    , 'Y' AS MTD_FLG
	, CAST(TO_CHAR(DT,'YYYYMM')AS NUMERIC)  AS MNTH_ID
    , A.DT AS RUN_DATE
    , 'Prepaid'  AS ACCT_TYPE
    , NULL AS PKG_CD  
    , NULL AS PKG_NM  
    , 'N' AS MEASURE_FLG         
    ,'SME' AS ACCT_CLASS_CHNL		  
    , NULL AS GROUP_CHNL
    , NULL AS MAIN_CHNL
    , NULL AS SUB_CHNL
    , NULL AS SYSTEM_CHNL     
    , NULL AS PK_GROUP
    , NULL AS VALIDITY    
    , 0 AS TXN_CNT
    , 0 AS REVN_AMNT
    , 0 AS NSUB
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,${EXECUTION_ID}::INT AS EXECUTION_ID   
	,'DASH_TOPPING'    AS PROCESS_NAME   
	,CURRENT_TIMESTAMP    AS DW_LAST_UPDATE_TIME
    FROM  (SELECT MAX(end_dt) AS DT FROM p_date) AS A
;


UPDATE DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M
SET MTD_FLG = CASE WHEN A.EOM_FLG = 'Y' OR CAST(DAY_TXT AS INT) <= A.MAX_DATE THEN 'Y' ELSE 'N' END 
FROM MAST_DATE_LST6M AS A
;



-- POST VALIDATE

/* Check postpaid revenue  */
SELECT CASE WHEN ZEROIFNULL(SUM(1)) = 0 THEN THROW_ERROR('4101: Postpaid revenue in DSB_TOPPING_USER out of trend..') END AS VALIDATE_RESULT
	FROM ( 
            SELECT COUNT(DT) AS NDT
            ,MAX(NDAY) AS MAX_NDAY
            FROM ( 
            	   SELECT  A.DT
                   ,MAX(A.NDAY) AS NDAY
            	   ,SUM(A.REVN_AMNT) AS SUM_REVN_AMNT_A
            	   ,SUM(B.REVN_AMNT) AS SUM_REVN_AMNT_B
            	    FROM  (SELECT RUN_DATE AS DT,MAX(B.NO_DAY) AS NDAY,SUM(REVN_AMNT) AS REVN_AMNT
            	             FROM DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M AS A
            				 INNER JOIN P_DATE AS B
                             ON A.RUN_DATE BETWEEN B.START_DT AND B.END_DT 
            				 WHERE A.ACCT_TYPE = 'Postpaid' 
            				 GROUP BY 1
            				 )AS A
            	    LEFT JOIN (SELECT DT,SUM(REVN_AMNT) AS REVN_AMNT
            	             FROM DTPVTA_DASH.DSB_TOPPING_REVN AS A
            				 INNER JOIN P_DATE AS B
                             ON A.DT BETWEEN B.START_DT AND B.END_DT 
            				 WHERE A.SUBR_TYPE = 'Postpaid' 
            				 GROUP BY 1
            				 )AS B
            	    ON A.DT = B.DT
            		GROUP BY 1
                 )AS X
            WHERE SUM_REVN_AMNT_A = SUM_REVN_AMNT_B
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP;
	
	
	
/* Check Prepaid revenue  */
SELECT CASE WHEN ZEROIFNULL(SUM(1)) = 0 THEN THROW_ERROR('4101: Prepaid revenue in DSB_TOPPING_USER out of trend..') END AS VALIDATE_RESULT
	FROM ( 
            SELECT COUNT(DT) AS NDT
            ,MAX(NDAY) AS MAX_NDAY
            FROM ( 
            	   SELECT  A.DT
                   ,MAX(A.NDAY) AS NDAY
            	   ,SUM(A.REVN_AMNT) AS SUM_REVN_AMNT_A
            	   ,SUM(B.REVN_AMNT) AS SUM_REVN_AMNT_B
            	    FROM  (SELECT RUN_DATE AS DT,MAX(B.NO_DAY) AS NDAY,SUM(REVN_AMNT) AS REVN_AMNT
            	             FROM DTPVTA_DASH.DSB_PP_SUBR_TOPPING_LST6M AS A
            				 INNER JOIN P_DATE AS B
                             ON A.RUN_DATE BETWEEN B.START_DT AND B.END_DT 
            				 WHERE A.ACCT_TYPE = 'Prepaid' 
            				 GROUP BY 1
            				 )AS A
            	    LEFT JOIN (SELECT DT,SUM(REVN_AMNT) AS REVN_AMNT
            	             FROM DTPVTA_DASH.DSB_TOPPING_REVN AS A
            				 INNER JOIN P_DATE AS B
                             ON A.DT BETWEEN B.START_DT AND B.END_DT 
            				 WHERE A.SUBR_TYPE = 'Prepaid' 
            				 GROUP BY 1
            				 )AS B
            	    ON A.DT = B.DT
            		GROUP BY 1
                 )AS X
            WHERE SUM_REVN_AMNT_A = SUM_REVN_AMNT_B
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP;
