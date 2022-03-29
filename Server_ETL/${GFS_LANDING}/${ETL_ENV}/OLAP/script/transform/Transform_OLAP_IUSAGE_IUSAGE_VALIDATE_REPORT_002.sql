--T2

SET MEM_LIMIT = 200g;

truncate DTPHTT.T2_VLDT;

--Voice prepaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Voice-Prepaid'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_REC'  AS ODS_TABLE
          , 'DWB_NTWRK_VCE_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_VCE_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '0' -- prepaid
GROUP BY 1
ORDER BY 1;

--SMS prepaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'SMS-Prepaid'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_SMS'  AS ODS_TABLE
          , 'DWB_NTWRK_SMS_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_SMS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '0' -- prepaid
GROUP BY 1
ORDER BY 1;

--MMS prepaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'MMS-Prepaid'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_MMS'  AS ODS_TABLE
          , 'DWB_NTWRK_MMS_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_MMS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '0' -- prepaid
GROUP BY 1
ORDER BY 1;

--DATA prepaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'DATA-Prepaid'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_DATA'  AS ODS_TABLE
          , 'DWB_NTWRK_DTA_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_DTA_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '0' -- prepaid
GROUP BY 1
ORDER BY 1;

--VAS prepaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Content-Prepaid'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_CONTENT,DWO_CBS_CDR_MGR'  AS ODS_TABLE
          , 'DWB_NTWRK_VAS_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_VAS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '0' -- prepaid
GROUP BY 1
ORDER BY 1;

--ON
--Voice Preapid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Non charge - Prepaid - Voice'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_MD_USAGE_FREE,DWO_MD_USAGE_IVR'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_VCE_USG'  AS T2_TABLE
          , count(*) tot_cnt
          , CAST(0 AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_RW_WRLSS_VCE_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = 'Prepaid' -- prepaid
GROUP BY 1
ORDER BY 1;

--SMS Preapid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Non charge - Prepaid - SMS'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_MD_USAGE_FREE'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_SMS_USG'  AS T2_TABLE
          , count(*) tot_cnt
          , CAST(0 AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_RW_WRLSS_SMS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = 'Prepaid' -- prepaid
GROUP BY 1
ORDER BY 1;

--DATA Preapid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Non charge - Prepaid - Data'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_MD_USAGE_DATA'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_DTA_USG'  AS T2_TABLE
          , count(*) tot_cnt
          , CAST(0 AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_RW_WRLSS_DTA_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = 'Prepaid' -- prepaid
GROUP BY 1
ORDER BY 1;

--Voice postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Voice-Postpaid'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_OREC'  AS ODS_TABLE
          , 'DWB_NTWRK_VCE_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_VCE_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '1' -- postpaid
GROUP BY 1
ORDER BY 1;

--SMS postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'SMS-Postpaid'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_OSMS'  AS ODS_TABLE
          , 'DWB_NTWRK_SMS_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_SMS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '1' -- postpaid
GROUP BY 1
ORDER BY 1;

--MMS postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'MMS-Postpaid'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_OMMS'  AS ODS_TABLE
          , 'DWB_NTWRK_MMS_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_MMS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '1' -- postpaid
GROUP BY 1
ORDER BY 1;

--DATA postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'DATA-Postpaid'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_ODATA'  AS ODS_TABLE
          , 'DWB_NTWRK_DTA_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_DTA_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '1' -- postpaid
GROUP BY 1
ORDER BY 1;

--VAS postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Content-Postpaid'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_CBS_CDR_OCONTENT'  AS ODS_TABLE
          , 'DWB_NTWRK_VAS_USG'  AS T2_TABLE
          , count(*) tot_cnt
                  , CAST(sum(RVNUE_AMT) AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_VAS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = '1' -- postpaid
GROUP BY 1
ORDER BY 1;

--NON
--Voice Postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Non charge - Postpaid - Voice'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_MD_OUSAGE_FREE'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_VCE_USG'  AS T2_TABLE
          , count(*) tot_cnt
          , CAST(0 AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_RW_WRLSS_VCE_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = 'Postpaid' -- postpaid
GROUP BY 1
ORDER BY 1;

--SMS Postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Non charge - Postpaid - SMS'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_MD_USAGE_FREE'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_SMS_USG'  AS T2_TABLE
          , count(*) tot_cnt
          , CAST(0 AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_RW_WRLSS_SMS_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = 'Postpaid' -- postpaid
GROUP BY 1
ORDER BY 1;

--DATA Postpaid
INSERT INTO DTPHTT.T2_VLDT
SELECT data_date_p as data_Dt
          , 'Non charge - Postpaid - Data'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_MD_OUSAGE_DATA'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_DTA_USG'  AS T2_TABLE
          , count(*) tot_cnt
          , CAST(0 AS DECIMAL(38,6)) tot_rvnue_amt
FROM dtphtb.DWB_NTWRK_RW_WRLSS_DTA_USG
WHERE data_date_p= '${DATE_DATE}'
AND CHRGD_SUBS_TYP = 'Postpaid' -- postpaid
GROUP BY 1
ORDER BY 1;	

-- Voice ACCT T2
INSERT INTO DTPHTT.T2_VLDT
select fle_dt as DATA_DATE	
          ,  'Voice-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_VCE, DWO_CBS_CDR_OREC, DWO_CBS_CDR_REC' AS  ODS_TABLE	
          ,  'DWB_NTWRK_VCE_USG_SB_ACCT'  AS T2_TABLE
		, sum(chrg_dur_meas) RECORD_CNT
		, CAST(sum(coalesce(sb_acct_chrg,0)) AS DECIMAL(38,6)) source_sb_acct_chrg_amt
from dtphtb.dwb_ntwrk_vce_usg_sb_acct as t1
where fle_dt ='${DATE_DATE}'
group by 1
order by 1;

-- DATA ACCT T2
INSERT INTO DTPHTT.T2_VLDT
select fle_dt as DATA_DATE	
          ,  'DATA-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_DTA, DWO_CBS_CDR_ODATA, DWO_CBS_CDR_DATA' AS  ODS_TABLE	
          ,  'DWB_NTWRK_DTA_USG_SB_ACCT'  AS T2_TABLE
		, sum(chrg_dur_meas) RECORD_CNT
		, CAST(sum(coalesce(sb_acct_chrg,0)) AS DECIMAL(38,6)) source_sb_acct_chrg_amt
from dtphtb.dwb_ntwrk_dta_usg_sb_acct as t1
where fle_dt ='${DATE_DATE}'
group by 1
order by 1;

-- SMS ACCT T2
INSERT INTO DTPHTT.T2_VLDT
select data_date_p as DATA_DATE	
          ,  'SMS-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_SMS, DWO_CBS_CDR_OSMS, DWO_CBS_CDR_SMS' AS  ODS_TABLE	
          ,  'DWB_NTWRK_SMS_USG_SB_ACCT'  AS T2_TABLE
		, sum(chrg_dur_meas) RECORD_CNT
		, CAST(sum(coalesce(sb_acct_chrg,0)) AS DECIMAL(38,6)) source_sb_acct_chrg_amt
from dtphtb.dwb_ntwrk_sms_usg_sb_acct as t1
where data_date_p ='${DATE_DATE}'
group by 1
order by 1;

-- MMS ACCT T2
INSERT INTO DTPHTT.T2_VLDT
select data_date_p as DATA_DATE	
          ,  'MMS-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_MMS, DWO_CBS_CDR_OMMS, DWO_CBS_CDR_MMS' AS  ODS_TABLE	
          ,  'DWB_NTWRK_MMS_USG_SB_ACCT'  AS T2_TABLE
		, sum(chrg_dur_meas) RECORD_CNT
		, CAST(sum(coalesce(sb_acct_chrg,0)) AS DECIMAL(38,6)) source_sb_acct_chrg_amt
from dtphtb.dwb_ntwrk_mms_usg_sb_acct as t1
where data_date_p ='${DATE_DATE}'
group by 1
order by 1;

-- VAS ACCT T2
INSERT INTO DTPHTT.T2_VLDT
select fle_dt as DATA_DATE
		,  'Content-ACCT'   AS CDR_TYPE	
        ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
        ,  'DWO_CBS_CDR_CONTENT, DWO_CBS_CDR_OCONTENT, DWO_CBS_CDR_MGR' AS  ODS_TABLE	
        ,  'DWB_NTWRK_VAS_USG_SB_ACCT'  AS T2_TABLE
		, sum(sb_acct_chrg) RECORD_CNT
		, CAST(sum(coalesce(sb_acct_chrg,0)) AS DECIMAL(38,6)) source_sb_acct_chrg_amt
from dtphtb.dwb_ntwrk_vas_usg_sb_acct as t1
where fle_dt ='${DATE_DATE}'
group by 1
order by 1;



