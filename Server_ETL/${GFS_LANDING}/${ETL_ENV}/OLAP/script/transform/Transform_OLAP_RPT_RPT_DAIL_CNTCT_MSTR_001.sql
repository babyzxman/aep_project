/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_CNTCT_MSTR_001.sql
# Project               : Qlik Report (T4)
# Area                  : RPT 
# Process Name          : RPT_CNTCT_MSTR
# Team                  : BI
# Description           : 
# --------------------------------------------------------------------
# Source table          :  ${DB_AGG}.MAST_CORP_GRP
#                          ${DB_AGG}.MAST_CORP_GRP_CONTACT
#                          ${DB_AGG}.ODS_DEF_MAST_GRP_NM
#                          ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE
#                          ${DB_AGG}.CORP_CUST_PROF
#                          ${DB_AGG}.CURR_SBSCRPN_POP
# ---------------------------------------------------------------------
# Target Table          :  ${DB_TRG}.CNTCT_MSTR
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          CYCLE_NO      =  ${CYCLE_NO}
#          MONTH_ID      =  ${MONTH_ID}
#          PREV_MONTH_ID =  ${PREV_MONTH_ID}
#          DTPVTT        =  ${DB_STAGE}
#          DTPVTO        =  ${DB_ODS}
#          DTPVTA        =  ${DB_AGG}
#          DTPVTR        =  ${DB_TRG}
#          DTPVTR        =  ${DB_RPT}
#          DTPVTC        =  ${DB_COMMON}
#          DTPVTB        =  ${DB_BASE}
#          DTPVTA_OPR    =  ${DB_OPR}
#          DTPVTA_MN     =  ${DB_MN}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Naruebej H.           2023-10-05        Initial Version
# ---------------------------------------------------------------------
########################################################################*/


-- RPT_DAIL_CNTCT_MSTR
CREATE LOCAL TEMP TABLE TMP_CNT_INFO
ON COMMIT PRESERVE ROWS
AS 
SELECT
	MAST.CORP_GRP_CD, 
	MCGCT.CORP_CNTACT_PREFX 	AS CONTACT_PERSON_TITLE,--1
	MCGCT.CORP_CNTACT_FM 		AS CONTACT_PERSON_FIRSTNAME,--2
	MCGCT.CORP_CNTACT_LM 		AS CONTACT_PERSON_LASTNAME,--3
	MAX(MCGCT.CORP_MOBILE_NO) 	AS CONTACT_PERSON_MOBILENUM, 
	MAX(MCGCT.CORP_OFFC_NO) 	AS CONTACT_PERSON_OFFICENUM,
	MAX((
		CASE WHEN MCGCT.CORP_EMAIL_ADDR = 'yourname@dtaccoth'  THEN NULL 
			 WHEN MCGCT.CORP_EMAIL_ADDR = 'yourname@dtac.co.th' THEN NULL 
			 ELSE MCGCT.CORP_EMAIL_ADDR 
		END)) 									AS CONTACT_PERSON_EMAIL
FROM
	${DB_AGG}.MAST_CORP_GRP MAST
LEFT JOIN ${DB_AGG}.MAST_CORP_GRP_CONTACT MCGCT ON
	MAST.CORP_GRP_CD = CAST(TO_NUMBER(REGEXP_SUBSTR(MCGCT.CORP_GRP_CD, '[^_,]+', 1)) AS INTEGER)
LEFT JOIN ${DB_AGG}.ODS_DEF_MAST_GRP_NM ODS_DEF_MAST_GRP_NM 
   ON MAST.CORP_GRP_CD = ODS_DEF_MAST_GRP_NM.CORP_GRP_CD-- FOR MAX
	WHERE REPLACE(MCGCT.CORP_GRP_CD, '_', '') IN (
	SELECT
		MAX(REPLACE(CORP_GRP_CD, '_', '')) AS AA
		--,  CAST(TO_NUMBER(REGEXP_SUBSTR(MCGCT.CORP_GRP_CD,'[^_,]+',1)) AS INTEGER) AS MAX_ID
		FROM ${DB_AGG}.MAST_CORP_GRP_CONTACT
	GROUP BY
		CAST(TO_NUMBER(REGEXP_SUBSTR(CORP_GRP_CD, '[^_,]+', 1)) AS INTEGER))
GROUP BY
	MAST.CORP_GRP_CD, MCGCT.CORP_CNTACT_PREFX ,
	--1
MCGCT.CORP_CNTACT_FM ,
	--2
MCGCT.CORP_CNTACT_LM
;

TRUNCATE TABLE ${DB_TRG}.CNTCT_MSTR_BEJ;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
	${DB_BASE}.SECUREACCESS('Alphanumeric',PROF.IDFCN_NUM)AS BRN,
	MAST_GRP.MAST_GRP_CD,
	MAST_GRP.MAST_GRP_NM,
	MCG.CORP_GRP_CD,
	MCG.ORG_NM,
	MCG.SLMN_NM,
	MCG.SLTM_NM,
	INDUSTRY_LV1,
	INDUSTRY_LV2,
	CONTACT.CONTACT_PERSON_TITLE,
	CONTACT.CONTACT_PERSON_FIRSTNAME,
	CONTACT.CONTACT_PERSON_LASTNAME,
	CONTACT.CONTACT_PERSON_MOBILENUM,
	CONTACT.CONTACT_PERSON_OFFICENUM,
	CONTACT.CONTACT_PERSON_EMAIL,
	CURRENT_DATE,
	'AEPDEV',
	CURRENT_TIMESTAMP
FROM
	${DB_AGG}.CORP_CUST_PROF PROF
INNER JOIN ${DB_AGG}.CURR_SBSCRPN_POP SUB_POP ON
	PROF.SBSCRPN_ID = SUB_POP.SBSCRPN_ID
LEFT JOIN ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE MAST_PK ON
	SUB_POP.CURR_PKG_CD = MAST_PK.PACK_CD
LEFT JOIN ${DB_AGG}.MAST_CORP_GRP MCG ON
	PROF.CORP_GRP_CD = MCG.CORP_GRP_CD
LEFT JOIN ${DB_AGG}.ODS_DEF_MAST_GRP_NM MAST_GRP ON
	PROF.CORP_GRP_CD = MAST_GRP.CORP_GRP_CD
LEFT JOIN TMP_CNT_INFO CONTACT ON
	PROF.CORP_GRP_CD = CONTACT.CORP_GRP_CD
WHERE
	PROF.SBSCRPN_STAT_TYPE_CD IN ('A','S');
