/*******************************************************************************
  Script     : Transform_OLAP_PRM_PRM_D_CCB_CS_CUST_001.sql
  Developer  : Nut
  Create date: 09-JUL-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
    CUST_NUMB,
    BLPD_CODE,
    CUST_STTS,
    TITL,
    FRST_NAME,
    LAST_NAME,
    ID_TYPE,
    ID_NUMB,
    GNDR,
    DATE_OF_BRTH,
    OCCP_CODE,
    NTNT_CODE,
    MARL_STTS,
    CHLD,
    FAML_MEMB,
    SALR_LEVL,
    INCL_DICT,
    GOOD_STTS,
    LANG,
    GRUP_HEAD,
    LEAF_CUST,
    PRET_CUST_NUMB,
    GRUP_CODE,
    GRUP_LEVL,
    EMPL_FLAG,
    RPRT_LEVL_FLAG,
    PMNT_LEVL_FLAG,
    GRUP_SUBR_INDC,
    HOME_TELP_NUMB,
    HOME_FAX_NUMB,
    OFFC_TELP_NUMB,
    OFFC_FAX_NUMB,
    EMAL_ADDR,
    DOCM_ADDR_TYPE,
    CRTD_DTTM,
    CRTD_BY,
    LAST_CHNG_DTTM,
    LAST_CHNG_BY,
    COMP_CODE,
    PY_TELP_NUMB,
    FILE_ID,
    FILE_DATE,
    ${EXECUTION_ID} AS EXECUTION_ID
 FROM  ${DB_ODS}.DWO_CCB_CS_CUST
 WHERE FILE_DATE = '${DATE_DATE}'::DATE;
 
