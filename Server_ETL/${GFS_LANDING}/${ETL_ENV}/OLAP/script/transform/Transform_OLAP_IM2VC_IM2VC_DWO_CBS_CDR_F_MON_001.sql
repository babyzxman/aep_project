TRUNCATE TABLE DTPHTO.T_DWO_CBS_CDR_F_MON;

INSERT INTO DTPHTO.T_DWO_CBS_CDR_F_MON
SELECT
    CAST(sbscrpn_id AS varchar(100)) AS sbscrpn_id,
    chargingpartynumber,
    timestampx,
    accountid,
    paytype,
    elapsecycles,
    usageservicetype,
    offerid,
    offercode,
    CAST(actualprice AS varchar(100)) AS actualprice,
    cyclebegintime,
    resultcode,
    CAST(prepaidbalance AS varchar(100)) AS prepaidbalance,
    CAST(FILE_DATE_P AS varchar(10)) AS FILE_DATE_P
FROM DTPHTO.DWO_CBS_CDR_F_MON
WHERE FILE_DATE_P = '${DATE_DATE}'
;
