/*------------------------------------------------------------------------------
-- Script Name    : Export_INVOICE.sql
-- Description    : export file to landing zone for contextual marketing
-- Script Author  : 
-- Created Date   : 2019-11-14
-- Change Log :
-----------------------------------------------------------------------------*/



select CAST(SL.SUBR_ID AS BIGINT) AS SUBR_ID
, INV.INV_MNTH_VAL
, CAST(TO_CHAR(INV.INV_STRT_DATE,'YYYY/MM/DD') AS VARCHAR(10)) AS INV_STRT_DATE
from 
(
    SELECT ACCT_ID, INV_MNTH_VAL, INV_STRT_DATE,
    ROW_NUMBER() OVER(PARTITION BY ACCT_ID, INV_MNTH  ORDER BY INV_STRT_DATE ASC)as row_num
    FROM ${TGTVDB}.INV_INFO
    WHERE INV_MNTH_VAL= to_char(ADD_MONTHS('${BUSINESSDATE}'::DATE,-1),'YYYYMM')
    AND INV_RSN_TYPE = 'BLL'   
) AS INV INNER
JOIN ${TGTVDB}.SBSCRPN_LOGIC AS SL
ON INV.ACCT_ID = SL.ACCT_ID AND INV.INV_STRT_DATE BETWEEN CAST(SL.SBSCRPN_START_DT AS DATE) AND CAST(SL.SBSCRPN_END_DT AS DATE)
where INV.row_num=1 ;
