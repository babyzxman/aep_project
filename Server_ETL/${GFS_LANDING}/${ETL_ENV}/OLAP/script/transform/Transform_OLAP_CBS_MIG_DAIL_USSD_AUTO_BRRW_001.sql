/*******************************************************************************
  Script     : Transform_OLAP_CBS_MIG_DAIL_USSD_AUTO_BRRW_001.sql
  Developer  : Khachornpop W
  Create date: 25-FEB-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT*
FROM ${DB_STAGE}.MIG_DAIL_USSD_AUTO_BRRW
WHERE DAY_ID ='${DATE_DATE}'


