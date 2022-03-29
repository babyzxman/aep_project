/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_CSHCARD_NOT_ALLC_UPD_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_CSHCARD_NOT_ALLC_UPD.sql
#  Team            :  BI
#  Developer       :  Wilai P.
#  SA              :  Wiai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.DAIL_CSHCARD_NOT_ALLC_UPD
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Wilai P.            2021-05-05      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 


CREATE LOCAL TEMPORARY TABLE T_DAIL_CSHCARD_NOT_ALLC ON COMMIT PRESERVE ROWS	 
AS
(
SELECT A.ITEM_NO
    ,B.STTS_FOLW
    ,C.SERL_NUMB_STATUS
FROM ${DB_AGG}.DAIL_CSHCARD_NOT_ALLC A
LEFT JOIN (
SELECT * FROM ${DB_BASE}.DWR_VMS_VOCH WHERE SERL_NUMB IN 
(SELECT ITEM_NO FROM ${DB_AGG}.DAIL_CSHCARD_NOT_ALLC 
WHERE RFLL_DT BETWEEN '${DATE_DATE}'::DATE - INTERVAL '1' DAY AND '${DATE_DATE}'::DATE)) AS B
ON TRIM(A.ITEM_NO) = TRIM(B.SERL_NUMB)
LEFT JOIN ${DB_AGG}.MAST_CASHCARD_INTRNL_INTRNST C
ON TRIM(A.ITEM_NO) BETWEEN TRIM(C.SERL_NUMB_FROM) AND COALESCE(TRIM(C.SERL_NUMB_TO),TRIM(C.SERL_NUMB_FROM))
WHERE RFLL_DT BETWEEN '${DATE_DATE}'::DATE - INTERVAL '1' DAY AND '${DATE_DATE}'::DATE
LIMIT 1 OVER (PARTITION BY A.ITEM_NO ORDER BY C.SERL_NUMB_STATUS )
) SEGMENTED BY hash(ITEM_NO ) ALL NODES;

UPDATE ${DB_AGG}.DAIL_CSHCARD_NOT_ALLC
SET VG_LOCN_STAT = T_DAIL_CSHCARD_NOT_ALLC.STTS_FOLW
,USER_STAT = T_DAIL_CSHCARD_NOT_ALLC.SERL_NUMB_STATUS
,UPD_PROC_NAME = 'REFILL_DAIL_CSHCARD_NOT_ALLC'
FROM T_DAIL_CSHCARD_NOT_ALLC 
WHERE T_DAIL_CSHCARD_NOT_ALLC .ITEM_NO = DAIL_CSHCARD_NOT_ALLC.ITEM_NO
AND DAIL_CSHCARD_NOT_ALLC.RFLL_DT BETWEEN '${DATE_DATE}'::DATE - INTERVAL '1' DAY AND '${DATE_DATE}'::DATE;
	
	