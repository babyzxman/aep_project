/*------------------------------------------------------------------------------
-- Script Name    : Export_OB_DEMO_VC.sql
-- Description    : export file for demo process on Framework
-- Script Author  : Suebsakul A.
-- Created Date   : 2025-02-11
------------------------------------------------------------------------------*/

--Header
SELECT
    'DATE'         ,
    'PROD_KEY'     ,
    'REF_RESRE_NBR',
    'PROD_TYP_NM'  ,
    'PROD_CTGRY'   ,
    'SOURCE'       ,
    'CHANNEL_NAME'
;
--Data
select
	 DT
	,PROD_KEY
	,REF_RESRE_NBR
	,PROD_TYP_NM
	,PROD_CTGRY
	,SRC
	,CHNL_NM
from
	EDWACSDEV.DG_FCT_MAU_ALL_CHNL
where
    DT = '${BUSINESSDATE}'::DATE
AND PROD_TYP_NM <> 'N/A';
