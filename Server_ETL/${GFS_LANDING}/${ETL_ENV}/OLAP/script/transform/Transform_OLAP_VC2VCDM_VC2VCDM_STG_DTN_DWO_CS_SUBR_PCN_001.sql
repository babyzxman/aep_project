/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_STG_DTN_DWO_CS_SUBR_PCN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_STG_DTN_DWO_CS_SUBR_PCN
#  Developer       :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  CLYMAPPO.STG_DTN_DWO_CS_SUBR_PCN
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
SELECT DROP_PARTITIONS ('DTPVTT.VC2VCDM_STG_DTN_DWO_CS_SUBR_PCN','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO DTPVTT.VC2VCDM_STG_DTN_DWO_CS_SUBR_PCN
(file_id, 
file_name, 
cust_numb, 
subr_numb, 
blpd_code, 
subr_type, 
telp_type, 
titl, 
frst_name, 
last_name, 
subr_stts, 
frst_pkgp_code, 
pkgp_strt_date, 
new_ppty_code, 
dpst_txtp_code, 
conx_txtp_code, 
telp_allc_type, 
hrdw_numb, 
card_numb, 
sms_lang, 
deal_numb, 
slmn_code, 
agmt_chck_flag, 
agmt_chck_date, 
swon_dttm, 
swon_by, 
swon_resn_code, 
swon_area_code, 
swof_dttm, 
swof_by, 
swof_resn_code, 
rcnx_resn_code, 
leas_code, 
leas_strt_date, 
leas_expr_date, 
leas_acex_date, 
pswd_flag, 
pswd, 
memb_id, 
remk, 
rcnx_paid_flag, 
stop_bill_flag, 
rfnd_dttm, 
old_cust_numb, 
old_subr_numb, 
new_cust_numb, 
new_subr_numb, 
last_chng_dttm, 
last_chng_by, 
id_type, 
id_numb, 
gndr, 
occp_code, 
marl_stts, 
salr_levl, 
educ_levl, 
emal_addr, 
ivr_lang, 
ussd_lang, 
from_optr_code, 
mnpi_stts, 
mnpo_stts, 
chwr_cont_aou, 
cc_lang, 
sbscrpn_id, 
file_date, 
execution_id, 
load_date, 
load_user, 
process_name
)

SELECT 
    file_id,
    file_name,
    cust_numb,
    VoltageSecureAccess(subr_numb USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')  as  subr_numb, 
    blpd_code,
    subr_type,
    telp_type,
    titl,
	VoltageSecureAccess(frst_name USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') as  frst_name,
	VoltageSecureAccess(last_name USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') as  last_name,
    subr_stts,
    frst_pkgp_code,
    pkgp_strt_date,
    new_ppty_code,
    dpst_txtp_code,
    conx_txtp_code,
    telp_allc_type,
    VoltageSecureAccess(hrdw_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as hrdw_numb,
    card_numb,
    sms_lang,
    deal_numb,
    slmn_code,
    agmt_chck_flag,
    agmt_chck_date,
    swon_dttm,
    swon_by,
    swon_resn_code,
    swon_area_code,
    swof_dttm,
    swof_by,
    swof_resn_code,
    rcnx_resn_code,
    leas_code,
    leas_strt_date,
    leas_expr_date,
    leas_acex_date,
    pswd_flag,
    pswd,
    memb_id,
    remk,
    rcnx_paid_flag,
    stop_bill_flag,
    rfnd_dttm,
    old_cust_numb,
    VoltageSecureAccess(old_subr_numb USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')  as  old_subr_numb, 
    new_cust_numb,
    VoltageSecureAccess(new_subr_numb USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')  as  new_subr_numb,
    last_chng_dttm,
    last_chng_by,
    id_type,
    id_numb,
    gndr,
    occp_code,
    marl_stts,
    salr_levl,
    educ_levl,
    VoltageSecureAccess(emal_addr USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')  as  emal_addr,
    ivr_lang,
    ussd_lang,
    from_optr_code,
    mnpi_stts,
    mnpo_stts,
    chwr_cont_aou,
    cc_lang,
    sbscrpn_id,
    file_date,
    execution_id,
    load_date,
    load_user,
    process_name
FROM 
    dtpvto.dwo_ccb_cs_subr_pcn
        where file_date = '${DATE_DATE}';