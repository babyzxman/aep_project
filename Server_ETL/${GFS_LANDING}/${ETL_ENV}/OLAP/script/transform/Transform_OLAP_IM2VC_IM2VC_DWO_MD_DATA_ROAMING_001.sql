TRUNCATE TABLE ${DB_ODS}.T_DWO_MD_DATA_ROAMING;

INSERT INTO ${DB_ODS}.T_DWO_MD_DATA_ROAMING
SELECT
        cast(substring(cast(strt_call_dttm as varchar(255)),1,10) as varchar(10)) as strt_call_dttm,
        plmn,
        cast(sum(up_volumn) as decimal(18,2)) as up_volumn,
        cast(sum(down_volumn) as decimal(18,2)) as down_volumn,
        cast(sum(durn) as decimal(12,0)) as durn,
        cast(file_date_p as varchar(10)) as business_date
FROM ${DB_ODS}.DWO_MD_DATA_ROAMING
WHERE FILE_DATE_P = '${DATE_DATE}'
AND PLMN in ('52099','52019')
GROUP BY STRT_CALL_DTTM, PLMN, BUSINESS_DATE
;

REFRESH ${DB_ODS}.T_DWO_MD_DATA_ROAMING;