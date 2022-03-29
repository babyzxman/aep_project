DROP TABLE IF EXISTS ${DB_STAGE}.DWO_CBS_CDR_F_MON;

CREATE TABLE ${DB_STAGE}.DWO_CBS_CDR_F_MON
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS (
SELECT sbscrpn_id,
    chargingpartynumber,
	timestampx,    
	accountid,
    paytype,
    elapsecycles,
    usageservicetype,
    offerid,
    offercode,
    actualprice,
    cyclebegintime,
    resultcode,
    prepaidbalance,
    CAST(FILE_DATE_P AS VARCHAR(100)) AS FILE_DATE_P
FROM DTPHTO.DWO_CBS_CDR_F_MON
WHERE FILE_DATE_P = '${DATE_DATE}');
