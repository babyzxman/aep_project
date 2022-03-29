/*******************************************************************************
  Script     : Transform_OLAP_CBS_MIG_MNTH_USG_001.sql
  Developer  : Khachornpop W
  Create date: 25-FEB-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT*
FROM ${DB_STAGE}.MIG_MNTH_USG
WHERE DAY_ID ='${MONTH_LDATE}';

