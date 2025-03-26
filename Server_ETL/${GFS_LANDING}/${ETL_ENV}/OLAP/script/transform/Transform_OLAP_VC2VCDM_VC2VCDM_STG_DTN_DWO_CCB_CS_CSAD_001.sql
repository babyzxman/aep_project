/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_STG_DTN_DWO_CCB_CS_CSAD_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_STG_DTN_DWO_CCB_CS_CSAD
#  Developer       :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  CLYMAPPO.STG_DTN_DWO_CCB_CS_CSAD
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
SELECT DROP_PARTITIONS ('DTPVTT.VC2VCDM_STG_DTN_DWO_CCB_CS_CSAD','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


---STEP 2 INSERT DATA TO TABLE--
INSERT INTO DTPVTT.VC2VCDM_STG_DTN_DWO_CCB_CS_CSAD
(file_id, 
file_name, 
cust_numb, 
addr_type, 
adr1, adr2, 
cnty_code, 
addr_post_code, 
pscd_seqn_numb, 
addr_pcxt, 
last_chng_dttm, 
last_chng_by, 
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
    addr_type,
    VoltageSecureAccess(adr1 USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') as  adr1,
    VoltageSecureAccess(adr2 USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') as  adr2,
    cnty_code,
    addr_post_code,
    pscd_seqn_numb,
    addr_pcxt,
    last_chng_dttm,
    last_chng_by,
    file_date,
    execution_id,
    load_date,
    load_user,
    process_name,    
    'TRUE' AS SOURCE,
    COALESCE(stg_dtn_dwo_ccb_cs_csad.VC_PAR_KEY,AFTER_SHARE.VC_PAR_KEY) AS DATA_DT,
    CURRENT_TIMESTAMP AS VC_SYN_DT
FROM 
    dtpvto.dwo_ccb_cs_csad;

