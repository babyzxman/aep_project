/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_STG_DTN_DWO_CS_SPKD_PCN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_STG_DTN_DWO_CS_SPKD_PCN
#  Developer       :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  CLYMAPPO.STG_DTN_DWO_CS_SPKD_PCN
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
SELECT DROP_PARTITIONS ('DTPVTT.VC2VCDM_STG_DTN_DWO_CS_SPKD_PCN','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


CREATE TABLE DTPVTT.VC2VCDM_STG_DTN_DWO_CS_SPKD_PCN
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    seqn int NOT NULL,
    cust_numb int NOT NULL,
    subr_numb varchar(20) NOT NULL,
    pkgp_code varchar(32),
    pack_code varchar(32) NOT NULL,
    pack_type varchar(8),
    artm_code int,
    disc_code int,
    pack_strt_dttm timestamp,
    pack_end_dttm timestamp,
    swof_dttm timestamp,
    expr_flag varchar(8) NOT NULL,
    crtd_dttm timestamp,
    crtd_by varchar(48) NOT NULL,
    last_chng_dttm timestamp,
    last_chng_by varchar(48) NOT NULL,
    prov_strt_dttm timestamp,
    sbscrpn_id int NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL,
    SOURCE 	varchar(8),
    VC_PAR_KEY date,
    VC_SYN_DATE timestamp
    
)
PARTITION BY (VC2VCDM_STG_DTN_DWO_CS_SPKD_PCN.VC_PAR_KEY);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO DTPVTT.VC2VCDM_STG_DTN_DWO_CS_SPKD_PCN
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
VC_SYN_DT
)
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

