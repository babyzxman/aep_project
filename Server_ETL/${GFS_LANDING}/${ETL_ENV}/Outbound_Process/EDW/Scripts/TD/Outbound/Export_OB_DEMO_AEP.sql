/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_DEMO_AEP.sql
-- Description    : export file for demo process on Framework
-- Script Author  : Suebsakul A.
-- Created Date   : 2025-02-11
------------------------------------------------------------------------------*/

--Header
SELECT
    'BILL_CYC_ID'     ,
    'BILL_CYC_DESC'   ,
    'BILL_CYC_FREQ_CD',
    'REC_START_DT'    ,
    'REC_END_DT'
;
--Data

select
	BILL_CYC_ID,
	BILL_CYC_DESC,
	BILL_CYC_FREQ_CD,
	REC_START_DT,
	REC_END_DT
from
	${DB_AGG}.BILL_CYC;
