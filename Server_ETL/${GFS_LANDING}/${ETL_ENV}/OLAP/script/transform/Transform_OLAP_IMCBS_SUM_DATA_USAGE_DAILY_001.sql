/*******************************************************************************
  Script     : Transform_OLAP_IMCBS_SUM_DATA_USAGE_DAILY_001.sql
  Developer  : Gun T.
  Create date: 14-FEB-2020
  Description:
*******************************************************************************/

TRUNCATE TABLE ${DB_STAGE}.SUM_DATA_USAGE_TMP;

INSERT INTO ${DB_STAGE}.SUM_DATA_USAGE_TMP
(
 date_id,
 subscriberkey,
 total_subs,
 prepaid_amount,
 postpaid_amount
)
select 
    '${DATE_ID}' as date_id,
    cast(subscriberkey as string)  subscriberkey,
    cast(count(distinct callingpartynumber) as bigint) total_subs,
    cast(sum(chargefrompostpaid) as decimal(18,2))     prepaid_amount,
    cast(sum(postpaidbalance) as decimal(18,2))        postpaid_amount
from ${DB_ODS}.DWO_CBS_CDR_ODATA
where file_date_p = '${DATE_DATE}'
group by subscriberkey
;

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT 
 subscriberkey,
 total_subs,
 prepaid_amount,
 postpaid_amount,
 '${DATE_DATE}'
FROM ${DB_STAGE}.SUM_DATA_USAGE_TMP
;
