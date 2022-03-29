-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CM_CONTACT_RULE_WEEK_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : 
-- Target table   : DTPVTA.CM_CONTACT_RULE_WEEK
--  DATABASE VARIABLES AND SUBSTITUTE VALUES
--      ${DB_RUNNING}  =  VERTICA
--      ${DB_STAGE}    =  DTPVTT
--      ${DB_ODS}      =  DTPVTO
--      ${DB_AGG}      =  DTPVTA
--      ${DB_TRG}      =  DTPVTC
--      ${DB_COMMON}   =  DTPVTC
--      ${DB_BASE}     =  DTPVTB
--
-- Author         :
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 10-12-2020   Maytavee J.            Create Version 1.0
--======================================================================================================================


CREATE LOCAL TEMPORARY TABLE IF NOT EXISTS VOL_CMPGN_CONTACT_WK
ON COMMIT PRESERVE ROWS
AS
SELECT A.SBSCRPN_ID,C.CMPGN_OFFER_CHNL,D.STRING_VAL
FROM   ${DB_AGG}.CMPGN_CONTACT A
JOIN ${DB_AGG}.CMPGN_CONTACT_OFFER_REL B
   ON  A.CMPGN_CONTACT_ID = B.CMPGN_CONTACT_ID
JOIN ${DB_AGG}.CMPGN_OFFER C
   ON B.CMPGN_OFFER_ID = C.CMPGN_OFFER_ID
JOIN ${DB_AGG}.CMPGN_OFFER_ATTRIB D
   ON  C.CMPGN_OFFER_ID = D.CMPGN_OFFER_ID
JOIN ${DB_AGG}.ATTRIB_DEF E
   ON D.ATTRIB_ID = E.ATTRIB_ID
WHERE  A.CMPGN_CONTACT_STAT IN ('Prepare to send','Sent','Reach')
AND    A.CMPGN_CONTACT_DT_PPI >= CURRENT_DATE - 6 -- EDW Enhancement Project 2012-09-21
AND    A.CMPGN_CONTACT_DT_PPI <= CURRENT_DATE  -- EDW Enhancement Project 2012-09-21
AND    E.ATTRIB_NM = 'ContentCategory'
AND    D.STRING_VAL <> 'Special' ;



CREATE LOCAL TEMPORARY TABLE IF NOT EXISTS VOL_CONTACT_RULE
ON COMMIT PRESERVE ROWS
AS
SELECT A.SBSCRPN_ID,A.CMPGN_OFFER_CHNL,
CAST(Null AS VARCHAR(50)) AS CM_CONTENT_CAT,
COUNT(*) AS CONTACT_CNT,
MAX(B.PER_WEEK) AS CONTACT_LIMIT
FROM  VOL_CMPGN_CONTACT_WK  A
JOIN  ${DB_AGG}.CM_MAST_OFFER_CHNL  B
ON  A.CMPGN_OFFER_CHNL = B.CHNL_NAME
WHERE B.ACTV_FLAG = 1  
GROUP BY 1,2 ; 


INSERT INTO VOL_CONTACT_RULE
SELECT A.SBSCRPN_ID , CAST(Null AS VARCHAR(64)), A.STRING_VAL, COUNT(*),MAX(B.PER_WEEK)
FROM VOL_CMPGN_CONTACT_WK  A
JOIN ${DB_AGG}.CM_MAST_OFFER_TYPE  B
ON  A.STRING_VAL = B.OFFER_TYPE     
WHERE  B.ACTV_FLAG = 1  
GROUP BY 1,3;

TRUNCATE TABLE ${DB_AGG}.CM_CONTACT_RULE_WEEK ;

INSERT INTO ${DB_AGG}.CM_CONTACT_RULE_WEEK (
       CONTACT_DT
      ,SBSCRPN_ID
      ,CMPGN_OFFER_CHNL 
      ,CM_CONTENT_CAT
      ,CONTACT_CNT
      ,CONTACT_LIMIT
      ,BUSINESS_DATE
      ,PROCESS_NAME
      )
SELECT  CURRENT_DATE + 1
       ,SBSCRPN_ID
       ,CMPGN_OFFER_CHNL
       ,CM_CONTENT_CAT
       ,CONTACT_CNT
       ,CONTACT_LIMIT
       ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
       ,'CMPGN_CM_CONTACT_RULE_WEEK' AS PROCESS_NAME
FROM    VOL_CONTACT_RULE;
