/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_STG_DTN_DWO_CCB_CS_CUST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_STG_DTN_DWO_CCB_CS_CUST
#  Developer       :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  CLYMAPPO.STG_DTN_DWO_CCB_CS_CUST
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Wattanachai P.          2025-03-10      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('DTPVTT.VC2VCDM_STG_DTN_DWO_CCB_CS_CUST','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO DTPVTT.VC2VCDM_STG_DTN_DWO_CCB_CS_CUST
(file_id, 
file_name, 
cust_numb, 
blpd_code, 
cust_stts, 
titl, 
frst_name, 
last_name, 
id_type, 
id_numb, 
gndr, 
date_of_brth, 
occp_code, 
ntnt_code, 
marl_stts, 
chld, 
faml_memb, 
salr_levl, 
incl_dict, 
good_stts, 
lang, 
grup_head, 
leaf_cust, 
pret_cust_numb, 
grup_code, 
grup_levl, 
empl_flag, 
rprt_levl_flag, 
pmnt_levl_flag, 
grup_subr_indc, 
home_telp_numb, 
home_fax_numb, 
offc_telp_numb, 
offc_fax_numb, 
emal_addr, 
docm_addr_type, 
crtd_dttm, 
crtd_by, 
last_chng_dttm, 
last_chng_by, 
comp_code, 
py_telp_numb, 
file_date, 
execution_id, 
load_date, 
load_user, 
process_name,
SOURCE,
DATA_DT,
VC_SYN_DT
)
SELECT 
    file_id,
    file_name,
    cust_numb,
    blpd_code,
    cust_stts,
    titl,
	VoltageSecureAccess(frst_name USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') as  frst_name,
	VoltageSecureAccess(last_name USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') as  last_name,
    id_type,
	VoltageSecureAccess(id_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as id_numb,
    gndr,
    date_of_brth,
    occp_code,
    ntnt_code,
    marl_stts,
    chld,
    faml_memb,
    salr_levl,
    incl_dict,
    good_stts,
    lang,
    grup_head,
    leaf_cust,
    pret_cust_numb,
    grup_code,
    grup_levl,
    empl_flag,
    rprt_levl_flag,
    pmnt_levl_flag,
    grup_subr_indc,
    VoltageSecureAccess(home_telp_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as home_telp_numb,
	VoltageSecureAccess(home_fax_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as home_fax_numb,
	VoltageSecureAccess(offc_telp_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as offc_telp_numb,
	VoltageSecureAccess(offc_fax_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as offc_fax_numb,
	VoltageSecureAccess(emal_addr USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')  as  emal_addr,
    docm_addr_type,
    crtd_dttm,
    crtd_by,
    last_chng_dttm,
    last_chng_by,
    comp_code,
    VoltageSecureAccess(py_telp_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as py_telp_numb,
    file_date,
    execution_id,
    load_date,
    load_user,
    process_name,
    'DTAC' AS SOURCE,
    COALESCE(stg_dtn_dwo_ccb_cs_csad.VC_PAR_KEY,AFTER_SHARE.VC_PAR_KEY) AS DATA_DT,
    CURRENT_TIMESTAMP AS VC_SYN_DT
FROM 
    dtpvto.dwo_ccb_cs_cust;