/*------------------------------------------------------------------------------
-- Script Name    : Export_DAIL_CSHCARD_NOT_ALLC.sql
-- Description    : export file to landing zone for XXX
-- Script Author  : 
-- Created Date   :
------------------------------------------------------------------------------*/

-- ksh Master_Export_Outbound.sh -pn P_OB_MNTH_POST_ACTV_M -bd 20130425
SELECT
      COALESCE(CAST(RETL_CODE AS VARCHAR(255)),'') ,
      COALESCE(CAST(DLR_NUMB AS VARCHAR(255)),'') ,
      COALESCE(CAST(DLR_NM AS VARCHAR(255)),'') ,
      COALESCE(CAST(SIM_SRL_NUM AS VARCHAR(255)),'') ,
      COALESCE(CAST(ACCT_ID AS VARCHAR(255)),'') ,
      COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSISDN) AS VARCHAR(255)),'') ,
      COALESCE(CAST(SBSCRPN_STAT_CD AS VARCHAR(255)),'') ,
      COALESCE(TO_CHAR(SWON_DT,'DD/MM/YYYY'),'') ,
      COALESCE(CAST(SWON_RSN_CD AS VARCHAR(255)),'') ,
      COALESCE(CAST(SWON_RSN_NM AS VARCHAR(255)),'') ,
      COALESCE(TO_CHAR(SWOF_DT,'DD/MM/YYYY'),'') ,
      COALESCE(CAST(SWOF_RSN_CD AS VARCHAR(255)),''),
      COALESCE(CAST(SWOF_RSN_NM AS VARCHAR(255)),'') ,
      COALESCE(CAST(EIS_PKGP_NM AS VARCHAR(255)),'') ,
      COALESCE(CAST(FRST_PKGP_CD AS VARCHAR(255)),'') ,
      COALESCE(CAST(FRST_PKGP_NM AS VARCHAR(255)),'') ,
      COALESCE(CAST(CO_TYPE_SRC_CD AS VARCHAR(255)),''), 
      COALESCE(TO_CHAR(MIGRATE_DATE,'DD/MM/YYYY'),'') ,
      COALESCE(CAST(CONSENT_FLAG AS VARCHAR(255)),''), 
      COALESCE(CAST(CONSENT_TYPE AS VARCHAR(255)),'')
FROM  ${TGTVWDB}.OB_MNTH_POST_ACTV
WHERE MNTH_ID='${G_MNTH}' ;

