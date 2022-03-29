/*******************************************************************************
  Script     : Transform_OLAP_CBS_SUM_DWO_CBS_AR_LOG_TRX_001.sql 
  Developer  : Gun T.
  Create date: 14-FEB-2020
  Description:
*******************************************************************************/

TRUNCATE TABLE ${DB_STAGE}.SUM_DWO_CBS_AR_LOG_TRX_T1;

INSERT INTO ${DB_STAGE}.SUM_DWO_CBS_AR_LOG_TRX_T1
select file_date,
       count(*), 
       sum(trx_amt), 
       sum(tax_amt) 
from  ${DB_ODS}.dwo_cbs_ar_log_trx
where file_date = '${DATE_ID}'::DATE
group by file_date;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 file_date,
 total_record,
 total_amount,
 total_tax
)
select
 file_date,
 total_record,
 total_amount,
 total_tax
from ${DB_STAGE}.SUM_DWO_CBS_AR_LOG_TRX_T1;
-- DATE_ID = ${DATE_ID}

-- CYCLE_NO = ${CYCLE_NO}

-- MONTH_LDATE = ${MONTH_LDATE}
-- MONTH_FDATE = ${MONTH_FDATE}

-- PREV_DATE_ID='${PREV_DATE_ID}'
-- PREV_DATE_DAY='${PREV_DATE_DAY}'
-- PREV_DATE_MONTH='${PREV_DATE_MONTH}'
-- PREV_DATE_YEAR='${PREV_DATE_YEAR}'
-- PREV_DATE_DATE='${PREV_DATE_DATE}'

-- NEXT_DATE_ID='${NEXT_DATE_ID}'
-- NEXT_DATE_DAY='${NEXT_DATE_DAY}'
-- NEXT_DATE_MONTH='${NEXT_DATE_MONTH}'
-- NEXT_DATE_YEAR='${NEXT_DATE_YEAR}'
-- NEXT_DATE_DATE='${NEXT_DATE_DATE}'

-- PREV_MONTH_ID='${PREV_MONTH_ID}'
-- PREV_MONTH_YEAR='${PREV_MONTH_YEAR}'
-- PREV_MONTH_MONTH='${PREV_MONTH_MONTH}'
-- PREV_MONTH_LDAY='${PREV_MONTH_LDAY}'
-- PREV_MONTH_LDATE='${PREV_MONTH_LDATE}'

-- NEXT_MONTH_ID='${NEXT_MONTH_ID}'
-- NEXT_MONTH_YEAR='${NEXT_MONTH_YEAR}'
-- NEXT_MONTH_MONTH='${NEXT_MONTH_MONTH}'
-- NEXT_MONTH_LDAY='${NEXT_MONTH_LDAY}'
-- NEXT_MONTH_LDATE='${NEXT_MONTH_LDATE}'

