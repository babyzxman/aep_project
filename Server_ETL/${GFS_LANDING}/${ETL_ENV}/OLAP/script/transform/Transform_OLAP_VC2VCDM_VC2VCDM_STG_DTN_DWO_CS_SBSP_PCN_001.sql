/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_STG_DTN_DWO_CS_SBSP_PCN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_STG_DTN_DWO_CS_SBSP_PCN
#  Developer       :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  CLYMAPPO.STG_DTN_DWO_CS_SBSP_PCN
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
SELECT DROP_PARTITIONS ('DTPVTT.VC2VCDM_STG_DTN_DWO_CS_SBSP_PCN','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO DTPVTT.VC2VCDM_STG_DTN_DWO_CS_SBSP_PCN
(file_id, 
file_name, 
seqn, 
cust_numb, 
subr_numb, 
pkgp_code, 
pack_code, 
pack_type, 
artm_code, 
disc_code, 
pack_strt_dttm, 
pack_end_dttm, 
swof_dttm, 
expr_flag, 
crtd_dttm, 
crtd_by, 
last_chng_dttm, 
last_chng_by, 
prov_strt_dttm, 
sbscrpn_id, 
file_date, 
execution_id, 
load_date, 
load_user, 
process_name,
SOURCE,
DATA_DT,
VC_SYN_DT)
SELECT file_id, 
file_name, 
seqn, 
cust_numb, 
VoltageSecureAccess(subr_numb USING PARAMETERS format='Numeric', config_dfs_path='/voltagesecure/conf') as subr_numb, 
pkgp_code, 
pack_code, 
pack_type, 
artm_code, 
disc_code, 
pack_strt_dttm, 
pack_end_dttm, 
swof_dttm, 
expr_flag, 
crtd_dttm, 
crtd_by, 
last_chng_dttm, 
last_chng_by, 
prov_strt_dttm, 
sbscrpn_id, 
file_date, 
execution_id, 
load_date, 
load_user, 
process_name,
'DTAC' AS SOURCE,
COALESCE(stg_dtn_dwo_ccb_cs_csad.VC_PAR_KEY,AFTER_SHARE.VC_PAR_KEY) AS DATA_DT,
CURRENT_TIMESTAMP AS VC_SYN_DT
FROM dtpvto.dwo_ccb_cs_spkd_pcn;
