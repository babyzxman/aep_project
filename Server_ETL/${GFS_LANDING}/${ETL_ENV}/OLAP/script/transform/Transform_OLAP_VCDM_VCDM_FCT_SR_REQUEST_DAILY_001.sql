/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_FCT_SR_REQUEST_DAILY_001.sql
#  Project         :  Cust360
#  Process name    :  VCDM_FCT_SR_REQUEST_DAILY
#  Developer       :  Siriwan P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.FCT_SR_REQUEST_D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#      ${DB_STAGETMP} =  EDMTMP
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Nattaya P.           2025-06-04      Initial Version
#  2.0		 Siriwan P.	      	  2025-06-09	  Develop process
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert TABLE EDMTMP.table_name as select from EDWOACS
TRUNCATE TABLE ${DB_STAGETMP}.FCT_SR_REQUEST_D;

INSERT INTO ${DB_STAGETMP}.FCT_SR_REQUEST_D
(
KEY_DAY,
DATA_DT,
SR_NBR,
SR_CTGRY_ID,
SR_CTGRY,
SR_SUB_CTGRY,
PROD_LINE,
PROD_TYPE,
SR_ISSUE,
SR_OPEN_DT,
SR_CLOSE_DT,
CREATOR_DIVISION,
CREATOR_ID,
ACCT_TYPE,
PROD_KEY,
SR_RSN,
SR_STAT,
SR_SUB_STAT,
SR_RESOLUTION,
SR_SRC,
SR_RESULT,
SEVERITY,
SOURCE,
VC_DATA_DT,
VC_LOAD_DT)
(

WITH DTN_TMP_SR AS (
	SELECT *,ROW_NUMBER() OVER (PARTITION BY ITEMSUBSCRIBERNUMBER, ITEMCUSTOMERNUMBER ORDER BY ITEMENDDATETIME DESC) AS row_num
	FROM EDWOACS.DTN_IM_OMR_EXT_CI
	WHERE ITEMSTARTDATETIME::DATE = '${DATE_DATE}'::DATE
)

----- TRUE -----------------
SELECT 
PAR_KEY AS KEY_DAY
,VC_PAR_KEY AS DATA_DT
,SR_NBR
,NULL AS SR_CTGRY_ID
,SR_CTGRY
,SR_SUB_CTGRY
,PROD_LINE
,PROD_TYPE
,SR_ISSUE
,SR_OPEN_DT
,SR_CLOSE_DT
,CREATER_DIVISION AS CREATOR_DIVISION
,CREATOR_ID
,ACCT_TYPE
,CAST(PROD_KEY AS INT) AS PROD_KEY
,SR_RSN
,SR_STAT
,SR_SUB_STAT
,SR_RESOLUTION
,SR_SRC
,SR_RESULT
,SEVERITY
,'TRUE'AS SOURCE
,VC_PAR_KEY AS VC_DATA_DT
,CURRENT_TIMESTAMP AS VC_LOAD_DT

FROM EDWOACS.TRU_SL_FCT_CRM_SR
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE


UNION ALL

----- DTAC -----------------
SELECT 
	TO_NUMBER(TO_CHAR(A.VC_PAR_KEY, 'YYYYMMDD')) AS KEY_DAY
	,A.VC_PAR_KEY AS DATA_DT
	,A.ITEMOBJECTID AS SR_NBR
	,A.ITEMTSCID AS SR_CTGRY_ID
	,A.ITEMTYPE AS SR_CTGRY
	,A.ITEMSUBTYPE AS SR_SUB_CTGRY
	,A.ITEMCOMPANYNAME AS PROD_LINE
	,CASE WHEN A.ITEMTELEPHONETYPE = 'Prepaid' THEN 'Prepay' 
		  WHEN A.ITEMTELEPHONETYPE = 'Postpaid' THEN 'Postpay' 
		  ELSE A.ITEMTELEPHONETYPE
	END AS PROD_TYPE
	,A.ITEMCATEGORY AS SR_ISSUE
	,A.ITEMSTARTDATETIME AS SR_OPEN_DT
	,A.ITEMENDDATETIME AS SR_CLOSE_DT
	,A.HEADERUSERTEAM AS CREATOR_DIVISION
	,A.ITEMCREATEDBY AS CREATOR_ID
	,CASE WHEN B.ACCT_CLASS_CD = 'I' THEN 'Individual'
		  WHEN B.ACCT_CLASS_CD = 'C' THEN 'Corporate'
		  WHEN B.ACCT_CLASS_CD = 'S' THEN 'SME'
	END AS ACCT_TYPE
	,CAST(B.SBSCRPN_ID AS INT) AS PROD_KEY
	,A.ITEMDESCRIPTION AS SR_RSN
	,A.ITEMSTATUS AS SR_STAT
	,A.HEADERCTISUBSTATUS AS SR_SUB_STAT
	,CASE 
		WHEN ITEMDESCRIPTION LIKE '%ลูกค้าไม่สนใจรับข้อเสนอ%' OR ITEMDESCRIPTION LIKE '%ลูกค้าไม่สนใจ%' OR ITEMDESCRIPTION LIKE '%ลูกค้าไม่รับข้อเสนอ%' OR ITEMDESCRIPTION LIKE '%ไม่รับข้อเสนอ%' OR ITEMDESCRIPTION LIKE '%ไม่สนใจข้อเสนอ%' THEN 'ลูกค้าไม่สนใจรับข้อเสนอ'
		WHEN ITEMDESCRIPTION LIKE '%ลูกค้ารับข้อเสนอ%' OR ITEMDESCRIPTION LIKE '%ลูกค้า รับข้อเสนอ%' OR ITEMDESCRIPTION LIKE '%ลูกค้าตกลงรับข้อเสนอ%' OR ITEMDESCRIPTION LIKE '%ลูกค้ารับข้อ%' OR ITEMDESCRIPTION LIKE '%ลูกค้าสนใจรับข้อเสนอ%' OR ITEMDESCRIPTION LIKE '%รับข้อเสน%'  OR ITEMDESCRIPTION LIKE '%รับ ข้อเสน%' THEN 'ลูกค้ารับข้อเสนอ'
		WHEN ITEMDESCRIPTION LIKE '%ไม่สะดวกสนทนา%' OR ITEMDESCRIPTION LIKE '%ลูกค้าไม่สะดวก%' THEN 'ลูกค้าไม่สะดวกสนทนา'
		WHEN ITEMDESCRIPTION LIKE '%ลูกค้าตัดสาย%' OR ITEMDESCRIPTION LIKE '%ตัดสาย%' THEN 'ลูกค้าตัดสาย'
		WHEN ITEMDESCRIPTION LIKE '%ไม่สามารถสมัครแพ็กเกจเสริมได้%' THEN 'ไม่สามารถสมัครแพ็กเกจเสริมได้'
		WHEN ITEMDESCRIPTION LIKE '%ลูกค้าไม่รับสาย%' OR ITEMDESCRIPTION LIKE '%ไม่รับสาย%' THEN 'ลูกค้าไม่รับสาย'
		ELSE 'Other'
	END AS SR_RESOLUTION
	,A.ITEMCHANNEL AS SR_SRC
	,NULL AS SR_RESULT
	,NULL AS SEVERITY
	,'DTN' AS SOURCE
	,A.VC_PAR_KEY AS VC_DATA_DT
	,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM DTN_TMP_SR A
INNER JOIN EDWOACS.DTN_SUB_D_PROFILE_SUBSCRIPTION_DAILY B
	ON A.ITEMSUBSCRIBERNUMBER = B.MSISDN
	AND A.ITEMCUSTOMERNUMBER = B.ACCT_ID
	AND B.DAY_ID = '${DATE_DATE}'::DATE
WHERE row_num = 1

);

--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 '${DB_STAGETMP}.FCT_SR_REQUEST_D'
,'${DATE_DATE}'::DATE
,'${DATE_DATE}'::DATE
,'${DB_TRG}.FCT_SR_REQUEST_D'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE ${DB_STAGETMP}.FCT_SR_REQUEST_D;
