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
spnd_resn_code,
crtd_dttm,
crtd_by,
ussp_dttm,
ussp_by,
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
seqn,
cust_numb,
VoltageSecureAccess(subr_numb USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')  as  subr_numb,
spnd_resn_code,
crtd_dttm,
crtd_by,
ussp_dttm,
ussp_by,
sbscrpn_id,
file_date,
execution_id,
load_date,
load_user,
process_name
FROM dtpvto.dwo_ccb_cs_sbsp_pcn
where file_date = '${DATE_DATE}';
