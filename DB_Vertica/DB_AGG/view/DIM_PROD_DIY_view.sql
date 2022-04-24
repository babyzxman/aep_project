CREATE  VIEW ${DB_AGG}.DIM_PROD_DIY AS
 SELECT coalesce(DPH.PROD_ID, DPHI.PROD_ID) AS PROD_ID,
        coalesce(DPH.PKG_CD, DPHI.PKG_CD) AS PKG_CD,
        coalesce(DPH.PKG_SNRO_ID, 0) AS PKG_SNRO_ID,
        coalesce(DPH.PROD_NM, DPHI.PROD_NM) AS PROD_NM,
        DPH.PKG_DESC,
        coalesce(DPH.ACCT_TYPE, DPHI.ACCT_TYPE) AS PROD_ACCT_TYPE,
        CASE WHEN (substr(coalesce(DPH.PKG_CD, DPHI.PKG_CD), 1, 1) = '2') THEN 'ADDITIONAL PACKAGE PLAN' 
		     WHEN (substr(coalesce(DPH.PKG_CD, DPHI.PKG_CD), 1, 1) = '3') THEN 'SUPPLEMENTARY PACKAGE'
			 ELSE NULL 
		END AS PROD_CLASS_TYPE,
        coalesce(DPHI.PROD_CUST_TYPE, DPH.PROD_CUST_TYPE) AS PROD_CUST_TYPE,
        coalesce(DPHI.SETUP_TYPE, DPH.SETUP_TYPE) AS SETUP_TYPE,
        coalesce(DPHI.PROD_CAT, DPH.PROD_CAT) AS PROD_CAT,
        coalesce(DPHI.PROD_SUB_CAT, DPH.PROD_SUB_CAT) AS PROD_SUB_CAT,
        coalesce(DPHI.VC_TYPE, DPH.VC_TYPE) AS VC_TYPE,
        CASE WHEN (coalesce(DPHI.PROD_CAT, DPH.PROD_CAT) = 'CONTENT') 
		     THEN CASE WHEN ((coalesce(DPHI.DATA_MB, DPH.DATA_MB, 0) > 0) OR (coalesce(DPHI.CONTNT_MB, DPH.CONTNT_MB, 0) > 0)) THEN 'DATA VOL' 
			 WHEN ((coalesce(DPHI.DATA_MB, DPH.DATA_MB, 0) = 0) AND (coalesce(DPHI.MAX_SPEED_MB, DPH.MAX_SPEED_MB, 0) > 0)) 
			 THEN 'FLAT SPEED' 
			 ELSE NULL 
		END ELSE coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE) END AS DATA_TYPE,
        coalesce(DPHI.CYCL_TYPE, DPH.CYCL_TYPE) AS CYCL_TYPE,
        coalesce(DPHI.BENEFIT_PRD_AMT, DPH.BENEFIT_PRD_AMT) AS BENEFIT_PRD_AMT,
        coalesce(DPHI.BENEFIT_PRD_UNIT, DPH.BENEFIT_PRD_UNIT) AS BENEFIT_PRD_UNIT,
        CASE WHEN (coalesce(DPHI.BENEFIT_PRD_UNIT, DPH.BENEFIT_PRD_UNIT) IN ('Day', 'Day(Time to Time)')) THEN coalesce(DPHI.BENEFIT_PRD_AMT, DPH.BENEFIT_PRD_AMT) 
		     WHEN (coalesce(DPHI.BENEFIT_PRD_UNIT, DPH.BENEFIT_PRD_UNIT) = 'Hour') THEN (coalesce(DPHI.BENEFIT_PRD_AMT, DPH.BENEFIT_PRD_AMT) / 24.00) 
			 WHEN (coalesce(DPHI.BENEFIT_PRD_UNIT, DPH.BENEFIT_PRD_UNIT) = 'Week') THEN (coalesce(DPHI.BENEFIT_PRD_AMT, DPH.BENEFIT_PRD_AMT) * 7) 
			 WHEN (coalesce(DPHI.BENEFIT_PRD_UNIT, DPH.BENEFIT_PRD_UNIT) = 'Month') THEN (coalesce(DPHI.BENEFIT_PRD_AMT, DPH.BENEFIT_PRD_AMT) * 30) 
			 WHEN (coalesce(DPHI.BENEFIT_PRD_UNIT, DPH.BENEFIT_PRD_UNIT) = 'Year') THEN (coalesce(DPHI.BENEFIT_PRD_AMT, DPH.BENEFIT_PRD_AMT) * 365) 
			 ELSE NULL 
		END AS BENEFIT_PRD_AMT_DAY,
        coalesce(DPHI.RCUR_PRD, DPH.RCUR_PRD) AS RCUR_PRD,
        coalesce(DPHI.PKG_FEE_INCL_VAT, DPH.PKG_FEE_INCL_VAT) AS PKG_FEE_INCL_VAT,
        coalesce(DPHI.PKG_FEE_EXCL_VAT, DPH.PKG_FEE_EXCL_VAT) AS PKG_FEE_EXCL_VAT,
        coalesce(DPHI.PKG_FEE_NRML_EXCL_VAT, DPH.PKG_FEE_NRML_EXCL_VAT) AS PKG_FEE_NRML_EXCL_VAT,
        coalesce(DPHI.TIER_RATE_FLG, DPH.TIER_RATE_FLG) AS TIER_RATE_FLG,
        coalesce(DPHI.SPEED_TYPE, DPH.SPEED_TYPE) AS SPEED_TYPE,
        coalesce(DPHI.MAX_SPEED_MB, DPH.MAX_SPEED_MB) AS MAX_SPEED_MB,
        coalesce(DPHI.THROTTLE_SPEED_KB, DPH.THROTTLE_SPEED_KB) AS THROTTLE_SPEED_KB,
        coalesce(DPHI.DATA_MB, DPH.DATA_MB) AS DATA_MB,
        coalesce(DPHI.DATA_MIN, DPH.DATA_MIN) AS DATA_MIN,
        coalesce(DPHI.VC_ONNET_MIN, DPH.VC_ONNET_MIN) AS VC_ONNET_MIN,
        coalesce(DPHI.VC_ANYNET_MIN, DPH.VC_ANYNET_MIN) AS VC_ANYNET_MIN,
        coalesce(DPHI.SMS_ONNET_TIME, DPH.SMS_ONNET_TIME) AS SMS_ONNET_TIME,
        coalesce(DPHI.SMS_ANYNET_TIME, DPH.SMS_ANYNET_TIME) AS SMS_ANYNET_TIME,
        coalesce(DPHI.MMS_TIME, DPH.MMS_TIME) AS MMS_TIME,
        coalesce(DPHI.IR_VC_MIN, DPH.IR_VC_MIN) AS IR_VC_MIN,
        coalesce(DPHI.IR_DATA_MB, DPH.IR_DATA_MB) AS IR_DATA_MB,
        coalesce(DPHI.IDD_VC_MIN, DPH.IDD_VC_MIN) AS IDD_VC_MIN,
        coalesce(DPHI.IDD_SMS_TIME, DPH.IDD_SMS_TIME) AS IDD_SMS_TIME,
        coalesce(DPHI.GLOBAL_DATA_MB, DPH.GLOBAL_DATA_MB) AS GLOBAL_DATA_MB,
        coalesce(DPHI.WIFI_FLAG, DPH.WIFI_FLAG) AS WIFI_FLAG,
        coalesce(DPHI.VAS_CARD_FLAG, DPH.VAS_CARD_FLAG) AS VAS_CARD_FLAG,
        coalesce(DPH.PKG_EXPR_DT, DPHI.PKG_EXPR_DT) AS PKG_EXPR_DT,
        coalesce(DPHI.ALLW_CMP_ONLY, DPH.ALLW_CMP_ONLY) AS ALLW_CMP_ONLY,
        CASE WHEN ((coalesce(DPHI.SETUP_TYPE, DPH.SETUP_TYPE) IN ('Block IFRS', 'Block'))
		      AND ((upper(coalesce(DPHI.PROD_NM, DPH.PROD_NM)) LIKE '%DV_BLOCKFLEX%') 
			   OR (upper(coalesce(DPHI.PROD_NM, DPH.PROD_NM)) LIKE '%DV_REDEEMUP_BLOCK%') 
			   OR (upper(coalesce(DPHI.PROD_NM, DPH.PROD_NM)) LIKE '%DV_FINANCING_BLOCK%') 
			   OR (upper(coalesce(DPHI.PROD_NM, DPH.PROD_NM)) LIKE '%DV_FNC%'))) 
			 THEN 'Y' ELSE 'N' 
		END AS BLCK_DVC_FLG,
        CASE WHEN ((coalesce(DPHI.SETUP_TYPE, DPH.SETUP_TYPE) IN ('Block IFRS', 'Block')) 
		      AND ((upper(coalesce(DPHI.PROD_NM, DPH.PROD_NM)) LIKE '%CHANGEMAIN%') 
			   OR (upper(coalesce(DPHI.PROD_NM, DPH.PROD_NM)) LIKE '%CHNGMAIN%'))) 
			 THEN 'Y' ELSE 'N' 
		END AS BLOCK_CHNG_MAIN_FLG,
        CASE WHEN (substr(coalesce(DPHI.PROD_ID, DPH.PROD_ID), 1, 2) = '01') THEN 'AMPS'
		     WHEN (substr(coalesce(DPHI.PROD_ID, DPH.PROD_ID), 1, 2) = '02') THEN 'PCN'
			 WHEN (substr(coalesce(DPHI.PROD_ID, DPH.PROD_ID), 1, 2) = '03') THEN 'SNGL'
			 WHEN (substr(coalesce(DPHI.PROD_ID, DPH.PROD_ID), 1, 2) = '04') THEN 'IEC' 
			 ELSE NULL 
		END AS BLPD_NM,
        CASE WHEN (substr(coalesce(DPHI.PKG_CD, DPH.PKG_CD), 1, 1) = '3') THEN 'N/A'
		     WHEN (coalesce(DPHI.PROD_CAT, DPH.PROD_CAT) = 'CONTENT') THEN 'Content' 
			 WHEN ((coalesce(DPHI.PROD_CAT, DPH.PROD_CAT) IN ('VOICE', 'COMBO')) AND (coalesce(DPHI.PROD_SUB_CAT, DPH.PROD_SUB_CAT) IN ('VOICE/OTHER', 'VOICE'))) THEN 'Voice' 
			 WHEN (coalesce(DPHI.PROD_CAT, DPH.PROD_CAT)  IN ('DATA', 'COMBO')) 
			 THEN CASE WHEN ((coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE) = 'FLAT SPEED') AND (coalesce(DPHI.MAX_SPEED_MB, DPH.MAX_SPEED_MB, 0) < 42)) THEN 'Flat speed no FUP' 
			           WHEN ((coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE) = 'ULM') AND (coalesce(DPHI.MAX_SPEED_MB, DPH.MAX_SPEED_MB, 0) < 42)) THEN 'Flat speed with FUP' 
					   WHEN ((coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE) = 'FLAT SPEED') AND (coalesce(DPHI.MAX_SPEED_MB, DPH.MAX_SPEED_MB, 0) >= 42)) THEN 'MAX speed no FUP' 
					   WHEN ((coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE) IN ('ULM', 'ULM ROLLOVER')) AND (coalesce(DPHI.MAX_SPEED_MB, DPH.MAX_SPEED_MB, 0) >= 42)) THEN 'MAX speed with FUP'
					   WHEN (coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE)  IN ('SUPERBOOSTER', 'VOL MB')) THEN 'Volume' 
					   WHEN (coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE)  IN ('BOOSTER', 'BOOSTER ROLLOVER')) THEN 'Booster'
					   WHEN (coalesce(DPHI.DATA_TYPE, DPH.DATA_TYPE) = 'VOL TIME') THEN 'Time' 
					   ELSE 'Others' 
				  END 
			ELSE 'Others' 
		END AS PKG_SERIES,
        DPH.AUTO_RECURRING_FLAG,
        DPH.AUTO_RECURRING_TIME,
        coalesce(DPH.DIY_PKG_FLAG, 'N') AS DIY_PKG_FLAG,
        coalesce(DPH.FLEXY_SOCIAL, 'N') AS FLEXY_SOCIAL,
        coalesce(DPH.FLEXY_ENT, 'N') AS FLEXY_ENT,
        coalesce(DPH.FLEXY_SHOPPING, 'N') AS FLEXY_SHOPPING,
        coalesce(DPH.FLEXY_GAME, 'N') AS FLEXY_GAME,
		coalesce(DPH.DISC_PERCENT,0.00) AS DISC_PERCENT
 FROM (${DB_AGG}.DIM_PROD_HRCY_INI DPHI FULL  JOIN ${DB_AGG}.DIM_PROD_DIY_HRCY DPH ON ((DPHI.PROD_ID = DPH.PROD_ID))) UNION ALL  SELECT A.PROD_ID,
        A.PKG_CD,
        A.PKG_SNRO_ID,
        A.PROD_NM,
        A.PKG_DESC,
        A.PROD_ACCT_TYPE,
        A.PROD_CLASS_TYPE,
        A.PROD_CUST_TYPE,
        A.SETUP_TYPE,
        A.PROD_CAT,
        A.PROD_SUB_CAT,
        A.VC_TYPE,
        A.DATA_TYPE,
        A.CYCL_TYPE,
        A.BENEFIT_PRD_AMT,
        A.BENEFIT_PRD_UNIT,
        A.BENEFIT_PRD_AMT_DAY,
        A.RCUR_PRD,
        A.PKG_FEE_INCL_VAT,
        A.PKG_FEE_EXCL_VAT,
        A.PKG_FEE_NRML_EXCL_VAT,
        A.TIER_RATE_FLG,
        A.SPEED_TYPE,
        A.MAX_SPEED_MB,
        A.THROTTLE_SPEED_KB,
        A.DATA_MB,
        A.DATA_MIN,
        A.VC_ONNET_MIN,
        A.VC_ANYNET_MIN,
        A.SMS_ONNET_TIME,
        A.SMS_ANYNET_TIME,
        A.MMS_TIME,
        A.IR_VC_MIN,
        A.IR_DATA_MB,
        A.IDD_VC_MIN,
        A.IDD_SMS_TIME,
        A.GLOBAL_DATA_MB,
        A.WIFI_FLAG,
        A.VAS_CARD_FLAG,
        A.PKG_EXPR_DT,
        A.ALLW_CMP_ONLY,
        A.BLCK_DVC_FLG,
        A.BLOCK_CHNG_MAIN_FLG,
        A.BLPD_NM,
        A.PKG_SERIES,
        A.AUTO_RECURRING_FLAG,
        A.AUTO_RECURRING_TIME,
        A.DIY_PKG_FLAG,
        A.FLEXY_SOCIAL,
        A.FLEXY_ENT,
        A.FLEXY_SHOPPING,
        A.FLEXY_GAME,
		A.DISC_PERCENT
 FROM ( SELECT '-1'::varchar(10) AS PROD_ID,
        'N/A'::varchar(3) AS PKG_CD,
        0 AS PKG_SNRO_ID,
        'N/A'::varchar(3) AS PROD_NM,
        NULL AS PKG_DESC,
        'N/A'::varchar(3) AS PROD_ACCT_TYPE,
        'N/A'::varchar(3) AS PROD_CLASS_TYPE,
        'N/A'::varchar(3) AS PROD_CUST_TYPE,
        'N/A'::varchar(3) AS SETUP_TYPE,
        'N/A'::varchar(3) AS PROD_CAT,
        'N/A'::varchar(3) AS PROD_SUB_CAT,
        'N/A'::varchar(3) AS VC_TYPE,
        'N/A'::varchar(3) AS DATA_TYPE,
        'N/A'::varchar(3) AS CYCL_TYPE,
        NULL::int AS BENEFIT_PRD_AMT,
        'N/A'::varchar(3) AS BENEFIT_PRD_UNIT,
        NULL::numeric(18,2) AS BENEFIT_PRD_AMT_DAY,
        NULL::int AS RCUR_PRD,
        NULL::numeric(18,4) AS PKG_FEE_INCL_VAT,
        NULL::numeric(18,4) AS PKG_FEE_EXCL_VAT,
        NULL::numeric(18,4) AS PKG_FEE_NRML_EXCL_VAT,
        'N'::varchar(1) AS TIER_RATE_FLG,
        'N/A'::varchar(3) AS SPEED_TYPE,
        NULL::numeric(18,2) AS MAX_SPEED_MB,
        NULL::numeric(18,2) AS THROTTLE_SPEED_KB,
        NULL::numeric(18,2) AS DATA_MB,
        NULL::int AS DATA_MIN,
        NULL::int AS VC_ONNET_MIN,
        NULL::int AS VC_ANYNET_MIN,
        NULL::int AS SMS_ONNET_TIME,
        NULL::int AS SMS_ANYNET_TIME,
        NULL::int AS MMS_TIME,
        NULL::int AS IR_VC_MIN,
        NULL::numeric(18,2) AS IR_DATA_MB,
        NULL::int AS IDD_VC_MIN,
        NULL::int AS IDD_SMS_TIME,
        NULL::numeric(18,2) AS GLOBAL_DATA_MB,
        'N'::varchar(1) AS WIFI_FLAG,
        'N'::varchar(1) AS VAS_CARD_FLAG,
        NULL::date AS PKG_EXPR_DT,
        'N'::varchar(1) AS ALLW_CMP_ONLY,
        'N'::varchar(1) AS BLCK_DVC_FLG,
        'N'::varchar(1) AS BLOCK_CHNG_MAIN_FLG,
        'N/A'::varchar(3) AS BLPD_NM,
        'N/A'::varchar(3) AS PKG_SERIES,
        NULL AS AUTO_RECURRING_FLAG,
        NULL::int AS AUTO_RECURRING_TIME,
        'N'::varchar(1) AS DIY_PKG_FLAG,
        'N'::varchar(1) AS FLEXY_SOCIAL,
        'N'::varchar(1) AS FLEXY_ENT,
        'N'::varchar(1) AS FLEXY_SHOPPING,
        'N'::varchar(1) AS FLEXY_GAME,
		0.00::numeric(18,2) AS DISC_PERCENT
 FROM v_catalog.dual) A;
 