/*------------------------------------------------------------------------------
-- Script Name    : Export_DAIL_CSHCARD_NOT_ALLC.sql
-- Description    : export file to landing zone for XXX
-- Script Author  : Sunisa N.
-- Created Date   :
------------------------------------------------------------------------------*/

SELECT DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS MSISDN
    ,USG_SGMT
    ,to_char(DOM_REVN_AMT::DECIMAL(18,2),'FM9999999999999999999.99') DOM_REVN_AMT
    ,CAST(DTAC_RWRD_SGMT AS VARCHAR(50))
    ,to_char(CURR_DVC_START_DT,'YYYY-MM-DD') CURR_DVC_START_DT
FROM ${TGTVDB}.OB_LBS_PROFL
WHERE PROFL_DT = DATE'${BUSINESSDATE}';
