-- ODS

SET MEM_LIMIT = 200g;

truncate DTPHTT.ODS_VLDT;

--Voice prepaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'Voice-Prepaid'   AS CDR_TYPE
          ,  'Prepaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_REC' AS  ODS_TABLE
          ,  'DWB_NTWRK_VCE_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_REC dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--SMS prepaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'SMS-Prepaid'   AS CDR_TYPE
          ,  'Prepaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_SMS' AS  ODS_TABLE
          ,  'DWB_NTWRK_SMS_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_SMS dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--MMS prepaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'MMS-Prepaid'   AS CDR_TYPE
          ,  'Prepaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_MMS' AS  ODS_TABLE
          ,  'DWB_NTWRK_MMS_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_MMS dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--DATA prepaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'DATA-Prepaid'   AS CDR_TYPE
          ,  'Prepaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_DATA' AS  ODS_TABLE
          ,  'DWB_NTWRK_DTA_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_DATA dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--VAS prepaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'Content-Prepaid'   AS CDR_TYPE
          ,  'Prepaid'  AS   ACCT_TYPE
          , 'DWO_CBS_CDR_CONTENT,DWO_CBS_CDR_MGR'  AS ODS_TABLE
          , 'DWB_NTWRK_VAS_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
from (
SELECT
file_date_p,paytype
FROM dtphto.DWO_CBS_CDR_CONTENT dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
union all
select
file_date_p,paytype
FROM dtphto.DWO_CBS_CDR_OCONTENT dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
union all
SELECT
file_date_p,paytype
FROM dtphto.DWO_CBS_CDR_MGR ccr  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
and usageservicetype = 3906
and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
) v
where paytype = '0'
group by 1
order by 1;

-- on
--Voice Preapid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          , 'Non charge - Prepaid - Voice'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_MD_USAGE_FREE,DWO_MD_USAGE_IVR'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_VCE_USG'  AS T2_TABLE
          , count(*) RECORD_CNT
from
(
select file_date_p
        ,case when muf.el_file_prefix in ('120','121','125', '126', '991', '992', '035', '175', '176') then 'Prepaid' else 'Postpaid'
        end     as chrgd_subs_typ
from dtphto.dwo_md_usage_free muf
where file_date_p='${DATE_DATE}'
and cast(el_file_prefix as string) not in ('125','126','120','121')
union all
select file_date_p
    ,'Postpaid'  as chrgd_subs_typ
from dtphto.dwo_md_ousage_free muf
where file_date_p='${DATE_DATE}'
and  cast(el_file_prefix as string) not in ('125','126','120','121')
union all
select file_date_p
,case when ivr.EL_FILE_PREFIX IN ('080','081') then 'Prepaid'
else 'Postpaid' end as CHRGD_SUBS_TYP
from dtphto.DWO_MD_USAGE_IVR ivr
where file_date_p='${DATE_DATE}'
and cast(el_file_prefix as string) not in ('125','126','120','121')
) v
where chrgd_subs_typ='Prepaid'
group by 1
order by 1      ;

--SMS Preapid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          , 'Non charge - Prepaid - SMS'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_MD_USAGE_FREE'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_SMS_USG'  AS T2_TABLE
          , count(*) RECORD_CNT
from
(
select file_date_p
        ,case when muf.el_file_prefix IN ('120','121','125', '126', '991', '992', '035', '175', '176')then 'Prepaid' else 'Postpaid'
        end as chrgd_subs_typ
from dtphto.dwo_md_usage_free muf
where file_date_p='${DATE_DATE}'
and cast(el_file_prefix as string) in ('125','126','120','121')
union all
select file_date_p
        ,'Postpaid'  as chrgd_subs_typ
from dtphto.dwo_md_ousage_free muf
where file_date_p='${DATE_DATE}'
and  cast(el_file_prefix as string) in ('125','126','120','121')
) v
where chrgd_subs_typ='Prepaid'
group by 1
order by 1      ;

--DATA Preapid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          , 'Non charge - Prepaid - Data'  AS CDR_TYPE
          , 'Prepaid'  AS ACCT_TYPE
          , 'DWO_MD_USAGE_DATA'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_DTA_USG'  AS T2_TABLE
          , count(*) RECORD_CNT
from(
select
ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
,file_date_p
,case when muf.el_file_prefix in ('134','139') then 'Prepaid'
         else 'Postpaid'
         end   as chrgd_subs_typ
from dtphto.dwo_md_usage_data muf
where file_date_p='${DATE_DATE}'
and muf.RATING_GROUP <> '2'
AND (muf.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (muf.ARTM_TYPE = 0 AND muf.RATING_GROUP IN ('7','95')))
union all
select
ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
,file_date_p
,'Postpaid'   as chrgd_subs_typ
from dtphto.dwo_md_ousage_data mud
where file_date_p='${DATE_DATE}'
and mud.RATING_GROUP <> '2'
AND (mud.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (mud.ARTM_TYPE = 0 AND mud.RATING_GROUP IN ('7','95')))
) v
where chrgd_subs_typ='Prepaid'
and row_num=1
group by 1
order by 1;

--Voice postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'Voice-Postpaid'   AS CDR_TYPE
          ,  'Postpaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_OREC' AS  ODS_TABLE
          ,  'DWB_NTWRK_VCE_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_OREC dat  -- postpaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--SMS postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'SMS-Postpaid'   AS CDR_TYPE
          ,  'Postpaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_OSMS' AS  ODS_TABLE
          ,  'DWB_NTWRK_SMS_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_OSMS dat  -- postpaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--MMS postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'MMS-Postpaid'   AS CDR_TYPE
          ,  'Postpaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_OMMS' AS  ODS_TABLE
          ,  'DWB_NTWRK_MMS_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_OMMS dat  -- postpaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--DATA postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'DATA-Postpaid'   AS CDR_TYPE
          ,  'Postpaid'  AS   ACCT_TYPE
          ,  'DWO_CBS_CDR_ODATA' AS  ODS_TABLE
          ,  'DWB_NTWRK_DTA_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
FROM dtphto.DWO_CBS_CDR_ODATA dat  -- postpaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
group by 1
order by 1;

--VAS postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          ,  'Content-Postpaid'   AS CDR_TYPE
          ,  'Postpaid'  AS   ACCT_TYPE
          , 'DWO_CBS_CDR_OCONTENT'  AS ODS_TABLE
          , 'DWB_NTWRK_VAS_USG'  AS T2_TABLE
         ,   count(*)  AS  RECORD_CNT
from (
SELECT
file_date_p,paytype
FROM dtphto.DWO_CBS_CDR_CONTENT dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
union all
select
file_date_p,paytype
FROM dtphto.DWO_CBS_CDR_OCONTENT dat  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
union all
SELECT
file_date_p,paytype
FROM dtphto.DWO_CBS_CDR_MGR ccr  -- prepaid
WHERE file_date_p= '${DATE_DATE}'
and resultcode=0
and usageservicetype = 3906
and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
) v
where paytype = '1'
group by 1
order by 1;

--NON
--Voice Postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          , 'Non charge - Postpaid - Voice'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_MD_OUSAGE_FREE'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_VCE_USG'  AS T2_TABLE
          , count(*) RECORD_CNT
from
(
select file_date_p
        ,case when muf.el_file_prefix in ('120','121','125', '126', '991', '992', '035', '175', '176') then 'Prepaid' else 'Postpaid'
        end     as chrgd_subs_typ
from dtphto.dwo_md_usage_free muf
where file_date_p='${DATE_DATE}'
and cast(el_file_prefix as string) not in ('125','126','120','121')
union all
select file_date_p
    ,'Postpaid'  as chrgd_subs_typ
from dtphto.dwo_md_ousage_free muf
where file_date_p='${DATE_DATE}'
and  cast(el_file_prefix as string) not in ('125','126','120','121')
union all
select file_date_p
,case when ivr.EL_FILE_PREFIX IN ('080','081') then 'Prepaid'
else 'Postpaid' end as CHRGD_SUBS_TYP
from dtphto.DWO_MD_USAGE_IVR ivr
where file_date_p='${DATE_DATE}'
and cast(el_file_prefix as string) not in ('125','126','120','121')
) v
where chrgd_subs_typ='Postpaid'
group by 1
order by 1;

--SMS Postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          , 'Non charge - Postpaid - SMS'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_MD_OUSAGE_FREE'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_SMS_USG'  AS T2_TABLE
          , count(*) RECORD_CNT
from
(
select file_date_p
        ,case when muf.el_file_prefix IN ('120','121','125', '126', '991', '992', '035', '175', '176')then 'Prepaid' else 'Postpaid'
        end as chrgd_subs_typ
from dtphto.dwo_md_usage_free muf
where file_date_p='${DATE_DATE}'
and cast(el_file_prefix as string) in ('125','126','120','121')
union all
select file_date_p
        ,'Postpaid'  as chrgd_subs_typ
from dtphto.dwo_md_ousage_free muf
where file_date_p='${DATE_DATE}'
and  cast(el_file_prefix as string) in ('125','126','120','121')
) v
where chrgd_subs_typ='Postpaid'
group by 1
order by 1;

--DATA Postpaid
INSERT INTO DTPHTT.ODS_VLDT
SELECT  file_date_p as DATA_DATE
          , 'Non charge - Postpaid - Data'  AS CDR_TYPE
          , 'Postpaid'  AS ACCT_TYPE
          , 'DWO_MD_OUSAGE_DATA'  AS ODS_TABLE
       , 'DWB_NTWRK_RW_WRLSS_DTA_USG'  AS T2_TABLE
          , count(*) RECORD_CNT
from(
select
ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
,file_date_p
,case when muf.el_file_prefix in ('134','139') then 'Prepaid'
         else 'Postpaid'
         end   as chrgd_subs_typ
from dtphto.dwo_md_usage_data muf
where file_date_p='${DATE_DATE}'
and muf.RATING_GROUP <> '2'
AND (muf.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (muf.ARTM_TYPE = 0 AND muf.RATING_GROUP IN ('7','95')))
union all
select
ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
,file_date_p
,'Postpaid'   as chrgd_subs_typ
from dtphto.dwo_md_ousage_data mud
where file_date_p='${DATE_DATE}'
and mud.RATING_GROUP <> '2'
AND (mud.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (mud.ARTM_TYPE = 0 AND mud.RATING_GROUP IN ('7','95')))
) v
where chrgd_subs_typ='Postpaid'
and row_num=1
group by 1
order by 1;

-- Voice ACCT ODS
INSERT INTO DTPHTT.ODS_VLDT	
select   file_date_p as DATA_DATE	
          ,  'Voice-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_VCE, DWO_CBS_CDR_OREC, DWO_CBS_CDR_REC' AS  ODS_TABLE	
          ,  'DWB_NTWRK_VCE_USG_SB_ACCT'  AS T2_TABLE
		  ,   sum(used) as RECORD_CNT
from (
select file_date_p,sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_vce cti
inner join dtphto.DWO_CBS_CDR_orec dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p = '${DATE_DATE}'
group by 1
union all
select file_date_p,sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_vce cti
inner join dtphto.DWO_CBS_CDR_rec dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p = '${DATE_DATE}'
group by 1
) cti
group by 1
order by 1;

-- DATA ACCT ODS
INSERT INTO DTPHTT.ODS_VLDT	
select file_date_p as DATA_DATE	
          ,  'DATA-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_DTA, DWO_CBS_CDR_ODATA, DWO_CBS_CDR_DATA' AS  ODS_TABLE	
          ,  'DWB_NTWRK_DTA_USG_SB_ACCT'  AS T2_TABLE
		  ,  sum(used) AS RECORD_CNT
from (
select file_date_p, sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_dta cti
inner join dtphto.DWO_CBS_CDR_odata dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${DATE_DATE}'
group by 1
union all
select file_date_p, sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_dta cti
inner join dtphto.DWO_CBS_CDR_data dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${DATE_DATE}'
group by 1
) cti
group by 1
order by 1;

-- SMS ACCT ODS
INSERT INTO DTPHTT.ODS_VLDT	
select file_date_p as DATA_DATE	
          ,  'SMS-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_SMS, DWO_CBS_CDR_OSMS, DWO_CBS_CDR_SMS' AS  ODS_TABLE	
          ,  'DWB_NTWRK_SMS_USG_SB_ACCT'  AS T2_TABLE
		  ,  sum(used) AS RECORD_CNT
from (
select file_date_p, sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_sms cti
inner join dtphto.DWO_CBS_CDR_osms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${DATE_DATE}'
group by 1
union all
select file_date_p, sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_sms cti
inner join dtphto.DWO_CBS_CDR_sms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${DATE_DATE}'
group by 1
) cti
group by 1
order by 1;

-- MMS ACCT ODS
INSERT INTO DTPHTT.ODS_VLDT	
select file_date_p as DATA_DATE	
          ,  'MMS-ACCT'   AS CDR_TYPE	
          ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
          ,  'DWR_CHRG_TARIFF_INFO_MMS, DWO_CBS_CDR_OMMS, DWO_CBS_CDR_MMS' AS  ODS_TABLE	
          ,  'DWB_NTWRK_MMS_USG_SB_ACCT'  AS T2_TABLE
		  ,  sum(used) AS RECORD_CNT
from (
select file_date_p, sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_mms cti
inner join dtphto.DWO_CBS_CDR_omms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p = '${DATE_DATE}'
group by 1
union all
select file_date_p, sum(cast(cti.used as bigint)) as used
from dtphtb.dwr_chrg_tariff_info_mms cti
inner join dtphto.DWO_CBS_CDR_mms dat
on dat.chargingpartynumber = cti.chargingpartynumber
and dat.serialno =cti.serialno 
and dat.subsequence = cti.subsequence
and dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
where cti.data_date_p ='${DATE_DATE}'
group by 1
) cti
group by 1
order by 1;

-- VAS ACCT ODS
INSERT INTO DTPHTT.ODS_VLDT	
select 	file_date_p as DATA_DATE
		,  'Content-ACCT'   AS CDR_TYPE	
        ,  'Prepaid&Postpaid'  AS   ACCT_TYPE	
        ,  'DWO_CBS_CDR_CONTENT, DWO_CBS_CDR_OCONTENT, DWO_CBS_CDR_MGR' AS  ODS_TABLE	
        ,  'DWB_NTWRK_VAS_USG_SB_ACCT'  AS T2_TABLE
		,	sum(
			case when cdr_type = 'mgr' then
				cast(case 
				when ca.measureid = 101 and cf.feeid = 1 then (ccr.new_chargeamount/10000.0000) * (-1)
				when ca.measureid = 101 and cf.feeid <> 1 then (ccr.new_chargeamount/10000.0000)
				else new_chargeamount
				end
				as decimal(30,5))   
			else
				cast(case when ca.measureid =101 then (ccr.new_chargeamount/10000)
						else ccr.new_chargeamount
					end   as decimal(30,5))
			end) as RECORD_CNT
from
(
select file_date_p , 'content' cdr_type , feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype1 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype2 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype3 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype4 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype5 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype6 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype7 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype8 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype9 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype10 new_feetype, chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATE_DATE}' and accounttype10 >0
UNION ALL
select file_date_p , 'ocontent' cdr_type, feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype1 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype2 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype3 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype4 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype5 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype6 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype7 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype8 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype9 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype10 new_feetype, chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATE_DATE}' and accounttype10 >0
UNION ALL
select file_date_p , 'mgr' cdr_type, feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype1 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype2 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype3 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype4 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype5 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype6 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype7 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype8 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype9 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype10 new_feetype,chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATE_DATE}' and accounttype10 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
)ccr
left outer join (select distinct accounttype, measureid from DTPHTB.dim_cbs_account_type) ca 
ON ccr.new_accounttype=ca.accounttype
left outer join (select distinct feeid, feeclass from DTPHTB.dim_cbs_feeid) cf 
ON cf.feeid = ccr.new_feetype
where ccr.resultcode=0
group by 1
order by 1;

