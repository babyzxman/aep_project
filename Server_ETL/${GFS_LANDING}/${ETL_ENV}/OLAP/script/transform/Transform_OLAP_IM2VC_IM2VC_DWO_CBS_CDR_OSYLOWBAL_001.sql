TRUNCATE TABLE DTPHTO.T_DWO_CBS_CDR_OSYLOWBAL;

INSERT INTO DTPHTO.T_DWO_CBS_CDR_OSYLOWBAL
SELECT
      cast(file_id             as int)
      ,cast(file_name          as varchar(600))
      ,cast(original_filename  as varchar(600))
      ,cast(msisdn             as varchar(80))
      ,cast(senddate           as timestamp)
      ,cast(account_type       as varchar(80))
      ,cast(thresholdx         as int)
      ,cast(file_date          as varchar(10))
      ,cast(execution_id       as bigint)
      ,cast(load_date          as timestamp)
      ,cast(load_user          as varchar(80))
      ,cast(comp_cd            as varchar(20))
      ,cast(process_name       as varchar(600))
      ,cast(load_date_p        as varchar(10))
      ,cast(file_date_p        as varchar(10))
      ,cast(hour_key_p         as varchar(10))
FROM DTPHTO.DWO_CBS_CDR_OSYLOWBAL
WHERE FILE_DATE_P = '${DATE_DATE}';
