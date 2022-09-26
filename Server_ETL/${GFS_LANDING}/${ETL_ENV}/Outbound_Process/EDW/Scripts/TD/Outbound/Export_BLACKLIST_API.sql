/*------------------------------------------------------------------------------
-- Script Name    : Export_BLACKLIST_API.sql
-- Description    : export file to landing zone
-- Script Author  : Apipa k.
-- Created Date   : 2025-06-30
-- Change Log :
-- 2022-07-23 : Watcharin KO.    : Change VoltageSecureAccess To SecureAccess
-- 2022-08-17 : Nattawoot K.     : Change SecureAccess to VoltageSecureAccess
------------------------------------------------------------------------------*/

SELECT
     COALESCE(TO_CHAR(VoltageSecureAccess(ID_NUMBER USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' )),'')
       --COALESCE(TO_CHAR(${DB_BASE}.SECUREACCESS('Alphanumeric', ID_NUMBER) ),'')
||','||COALESCE(TO_CHAR(TRUE_BLACKLIST_FLG),'')
||','||COALESCE(TO_CHAR(AIS_BLACKLIST_FLG),'')
||','||COALESCE(TO_CHAR(LAST_UPDATE_DTTM,'yyyy-MM-dd HH:MI:ss'),'')
FROM ${TGTVDB}.BLACKLIST_AISTRUE; 
