/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_SNP_SBSCRPN_UPD_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_SNP_SBSCRPN_UPD
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.SNP_SBSCRPN_PRP/DTPVTC.SNP_SBSCRPN_POP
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
#  1.0		Nattawut K.	           21-01-2021	   Initial Version
#  ---------------------------------------------------------------------

/**********************************************************************/
/*  Volatile : First usage date for prepaid                           */
/**********************************************************************/
CREATE LOCAL TEMPORARY TABLE VOL_FISRT_USAGE_PRP  ON COMMIT PRESERVE ROWS AS 
SELECT SBSCRPN_ID , MIN(FRST_USG_DT) AS FRST_USG_DT , MAX(HIST_FLAG) AS HIST_FLAG
	FROM (		
		-- Current usage  -   ( Prepaid)
		SELECT SBSCRPN_ID ,call_start_dt as FRST_USG_DT , 0 AS HIST_FLAG
		FROM ${DB_AGG}.DAIL_USG_OUT_PRP
		WHERE call_start_dt = DATE '${DATE_DATE}'
			AND VC_ONET_CNT + VC_OFNET_CNT + GPRS_BYTE_CNT + GPRS3G_BYTE_CNT + GPRS4G_BYTE_CNT > 0 
		GROUP BY 1,2
		
		UNION ALL
		-- Previous Latest usage ( Prepaid)
		SELECT SBSCRPN_ID ,FRST_USG_DT , 1 AS HIST_FLAG
		FROM ${DB_AGG}.SNP_SBSCRPN_PRP
		WHERE DAY_ID = DATE '${DATE_DATE}'- 1  AND FRST_USG_DT IS NOT NULL
	) FRST_USG
	GROUP BY SBSCRPN_ID
SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;


SELECT COUNT(*)
FROM   VOL_FISRT_USAGE_PRP;


CREATE LOCAL TEMPORARY TABLE VOL_FISRT_USAGE_PRP_FNL  ON COMMIT PRESERVE ROWS AS 
SELECT 	A.DAY_ID,
		A.SBSCRPN_ID,
		CASE WHEN FSTUSG.HIST_FLAG = 1 THEN FSTUSG.FRST_USG_DT -- data from snap (business date - 1)
			WHEN SBPRP.SWON_DT  >=  DATE '${DATE_DATE}' - 90 THEN FSTUSG.FRST_USG_DT -- data from usage (business date) / update when SWON_DT not over than 90 day
 	   END FRST_USG_DT
	FROM   ${DB_AGG}.SNP_SBSCRPN_PRP A

	LEFT JOIN VOL_FISRT_USAGE_PRP AS FSTUSG
	ON  A.SBSCRPN_ID = FSTUSG.SBSCRPN_ID

	LEFT JOIN ${DB_AGG}.DIM_SBSCRPN_PRP SBPRP
	ON A.SBSCRPN_ID = SBPRP.SBSCRPN_ID
	
	WHERE A.DAY_ID = '${DATE_DATE}'
SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

SELECT COUNT(*)
FROM   VOL_FISRT_USAGE_PRP_FNL;


/**********************************************************************/
/*  Volatile : First usage date for postpaid                          */
/**********************************************************************/

CREATE LOCAL TEMPORARY TABLE VOL_FISRT_USAGE_POP  ON COMMIT PRESERVE ROWS AS 
SELECT SBSCRPN_ID , MIN(FRST_USG_DT) AS FRST_USG_DT , MAX(HIST_FLAG) AS HIST_FLAG
	FROM (		
		-- Current usage  -   ( Prepaid)
		SELECT SBSCRPN_ID ,call_start_dt as FRST_USG_DT , 0 AS HIST_FLAG
		FROM ${DB_AGG}.DAIL_USG_OUT_POP
		WHERE call_start_dt = DATE '${DATE_DATE}'
			AND VC_ONET_CNT + VC_OFNET_CNT + GPRS_BYTE_CNT + GPRS3G_BYTE_CNT + GPRS4G_BYTE_CNT > 0 
		GROUP BY 1,2
		
		UNION ALL
		-- Previous Latest usage ( Prepaid)
		SELECT SBSCRPN_ID ,FRST_USG_DT , 1 AS HIST_FLAG
		FROM ${DB_AGG}.SNP_SBSCRPN_POP
		WHERE DAY_ID = DATE '${DATE_DATE}'- 1  AND FRST_USG_DT IS NOT NULL
	) FRST_USG
	GROUP BY SBSCRPN_ID
SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;


SELECT COUNT(*)
FROM   VOL_FISRT_USAGE_POP;

CREATE LOCAL TEMPORARY TABLE VOL_FISRT_USAGE_POP_FNL  ON COMMIT PRESERVE ROWS AS 
SELECT 	A.DAY_ID,
		A.SBSCRPN_ID,
		CASE WHEN FSTUSG.HIST_FLAG = 1 THEN  FSTUSG.FRST_USG_DT -- data from snap (business date - 1)
			WHEN SBPOP.SWON_DT  >=  DATE '${DATE_DATE}' - 90   THEN FSTUSG.FRST_USG_DT -- data from usage (business date) / update when SWON_DT not over than 90 day
 	   END FRST_USG_DT
	FROM   ${DB_AGG}.SNP_SBSCRPN_POP A

	LEFT JOIN VOL_FISRT_USAGE_POP AS FSTUSG
	ON  A.SBSCRPN_ID = FSTUSG.SBSCRPN_ID

	LEFT JOIN ${DB_AGG}.DIM_SBSCRPN_POP SBPOP
	ON A.SBSCRPN_ID = SBPOP.SBSCRPN_ID
	
	WHERE A.DAY_ID = '${DATE_DATE}'
SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;


SELECT COUNT(*)
FROM   VOL_FISRT_USAGE_POP_FNL;


/**********************************************************************/
/*      Volatile : First usage date for prepaid                       */
/**********************************************************************/
UPDATE ${DB_AGG}.SNP_SBSCRPN_PRP
FROM  VOL_FISRT_USAGE_PRP_FNL 
SET FRST_USG_DT = VOL_FISRT_USAGE_PRP_FNL.FRST_USG_DT 
WHERE SNP_SBSCRPN_PRP.DAY_ID = '${DATE_DATE}' 
AND SNP_SBSCRPN_PRP.SBSCRPN_ID = VOL_FISRT_USAGE_PRP_FNL.SBSCRPN_ID  
AND VOL_FISRT_USAGE_PRP_FNL.FRST_USG_DT is not null;


/**********************************************************************/
/*      Volatile : First usage date for postpaid                      */
/**********************************************************************/


UPDATE ${DB_AGG}.SNP_SBSCRPN_POP
FROM VOL_FISRT_USAGE_POP_FNL 
SET FRST_USG_DT = VOL_FISRT_USAGE_POP_FNL.FRST_USG_DT
WHERE SNP_SBSCRPN_POP.DAY_ID = '${DATE_DATE}' 
AND SNP_SBSCRPN_POP.SBSCRPN_ID = VOL_FISRT_USAGE_POP_FNL.SBSCRPN_ID  
AND VOL_FISRT_USAGE_POP_FNL.FRST_USG_DT is not null;