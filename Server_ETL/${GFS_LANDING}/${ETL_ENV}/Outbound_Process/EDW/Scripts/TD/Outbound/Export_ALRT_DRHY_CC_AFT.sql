/*------------------------------------------------------------------------------
-- Script Name    : Export_DAILY_PP2PO_OUTBASKET.sql
-- Description    : export file to landing zone for commission
-- Script Author  : Sunisa N.
-- Created Date   : 2018-04-27
------------------------------------------------------------------------------*/
SELECT CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)) AS F1,
      TO_CHAR(DATE_OF_FILE, 'DD/MM/YYYY') AS F2,
      CAST(SMS_MSG AS VARCHAR(255)) AS F3,
      CAST(ARLT_TYPE AS VARCHAR(1)) AS F4,
      TO_CHAR(EXPR_DT, 'DD/MM/YYYY') AS F5,
      CAST('' AS VARCHAR(10)) AS F6,
      CAST('0.00' AS VARCHAR(1)) AS F7,
      CAST('0.00' AS VARCHAR(4)) AS F8,
      CAST('0' AS VARCHAR(1)) AS F9,
      CAST('S' AS VARCHAR(1)) AS F10
FROM ${TGTVDB}.DRHY_TARGET_SUBR WHERE DATE_OF_FILE IS NULL
 AND CONTROL_SIZE=0;
