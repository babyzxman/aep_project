/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_PDS_ONPREMIS_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_PDS_ONPREMIS_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_PDS_ONPREMIS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

--STEP 1 TRUNCATE BEFORE INSERT DATA TO TABLE--
DELETE FROM EDWACS.SL_FCT_PDS_ONPREMIS;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_PDS_ONPREMIS
(
    src  
    ,record_id  
    ,contact_info  
    ,contact_info_type  
    ,record_type  
    ,record_status  
    ,call_result  
    ,attempt  
    ,dial_sched_time  
    ,call_time  
    ,daily_from  
    ,daily_till  
    ,tz_dbid  
    ,campaign_id  
    ,agent_id  
    ,chain_id  
    ,chain_n  
    ,group_id  
    ,app_id  
    ,treatments  
    ,media_ref  
    ,email_subject  
    ,email_template_id  
    ,switch_id  
    ,agent_group  
    ,agent_name  
    ,bu_code  
    ,email_addr  
    ,flg_export_date  
    ,flg_import_date  
    ,group_reason_code1  
    ,group_reason_code2  
    ,group_reason_code3  
    ,reason_code  
    ,sms_no  
    ,sub_reason_code1  
    ,sub_reason_code2  
    ,sub_reason_code3  
    ,targetagent  
    ,televoiceout  
    ,televoicein  
    ,televoice  
    ,teleusage  
    ,telethaiid  
    ,teletelco_offer  
    ,teletelco_discount  
    ,telereport_projname  
    ,teleregion_name  
    ,teleproject_name  
    ,teleproject_code  
    ,teleproduct_type  
    ,teleproduct_number  
    ,teleproduct  
    ,telepp  
    ,teleplan_lead  
    ,telepackage  
    ,teleoffer_sgm  
    ,telenontelco_offer  
    ,telelong  
    ,telelife_style  
    ,telelife_stage  
    ,telelead_sgm  
    ,telelat  
    ,telehophoz_name  
    ,teleexist_prod  
    ,teleend_date  
    ,telediscount_soc  
    ,telediscount_flg  
    ,teledata_usage  
    ,teledata_source  
    ,telecustomer_name  
    ,telecontract_flg  
    ,telecompetitor  
    ,telecams_transid  
    ,telecampaign_code  
    ,telecampaign  
    ,teleblacklist_tol  
    ,telearpu  
    ,teleaddress  
    ,teletmh_device  
    ,agentcallendtime  
    ,agentcallstarttime  
    ,agentixnstarttime  
    ,agentixnstoptime  
    ,group_reason_code1_text  
    ,group_reason_code2_text  
    ,group_reason_code3_text  
    ,sub_reason_code1_text  
    ,sub_reason_code2_text  
    ,reason_code_text  
    ,sub_reason_code3_text  
    ,teleamountblacklisttmh  
    ,teleamountblacklisttol  
    ,teleamountblacklisttvs  
    ,teleblacklist_tmh  
    ,teleblacklist_tvs  
    ,telecrm_sr  
    ,teledata1  
    ,teledata10  
    ,teledata11  
    ,teledata12  
    ,teledata13  
    ,teledata14  
    ,teledata15  
    ,teledata2  
    ,teledata3  
    ,teledata4  
    ,teledata5  
    ,teledata6  
    ,teledata7  
    ,teledata8  
    ,teledata9  
    ,telegroupprojectname  
    ,telelead_contacttimeend  
    ,telelead_contacttimestart  
    ,telelead_dimensions1  
    ,telelead_dimensions2  
    ,telelead_dimensions3  
    ,telelead_dimensions4  
    ,telelead_dimensions5  
    ,telelead_personar  
    ,telelead_secondoffer  
    ,telelead_targetagent  
    ,telelead_tier  
    ,telenontelco2ndoffer  
    ,telenontrue_2ndoffer  
    ,telenontrue_offer  
    ,teleproductexitingproductaging  
    ,teleremark  
    ,telesendattempt  
    ,telesubgroupprojectname  
    ,teletelco2ndoffer  
    ,teletelco3ndoffer  
    ,teletolcoverage  
    ,teletollifestyle  
    ,teletruecard  
    ,insert_dt  
    ,call_datetime 
    ,hd_loaddate 
    ,SOURCE 
    ,PAR_KEY 
    ,VC_PAR_KEY 
    ,VC_SYN_DATE 
)
SELECT    
    src
    ,record_id  
    ,contact_info  
    ,contact_info_type  
    ,record_type  
    ,record_status  
    ,call_result  
    ,attempt  
    ,dial_sched_time  
    ,call_time  
    ,daily_from  
    ,daily_till  
    ,tz_dbid  
    ,campaign_id  
    ,agent_id  
    ,chain_id  
    ,chain_n  
    ,group_id  
    ,app_id  
    ,treatments  
    ,media_ref  
    ,email_subject  
    ,email_template_id  
    ,switch_id  
    ,agent_group  
    ,agent_name  
    ,bu_code  
    ,email_addr  
    ,flg_export_date  
    ,flg_import_date  
    ,group_reason_code1  
    ,group_reason_code2  
    ,group_reason_code3  
    ,reason_code  
    ,sms_no  
    ,sub_reason_code1  
    ,sub_reason_code2  
    ,sub_reason_code3  
    ,targetagent  
    ,televoiceout  
    ,televoicein  
    ,televoice  
    ,teleusage  
    ,telethaiid  
    ,teletelco_offer  
    ,teletelco_discount  
    ,telereport_projname  
    ,teleregion_name  
    ,teleproject_name  
    ,teleproject_code  
    ,teleproduct_type  
    ,teleproduct_number  
    ,teleproduct  
    ,telepp  
    ,teleplan_lead  
    ,telepackage  
    ,teleoffer_sgm  
    ,telenontelco_offer  
    ,telelong  
    ,telelife_style  
    ,telelife_stage  
    ,telelead_sgm  
    ,telelat  
    ,telehophoz_name  
    ,teleexist_prod  
    ,teleend_date  
    ,telediscount_soc  
    ,telediscount_flg  
    ,teledata_usage  
    ,teledata_source  
    ,telecustomer_name  
    ,telecontract_flg  
    ,telecompetitor  
    ,telecams_transid  
    ,telecampaign_code  
    ,telecampaign  
    ,teleblacklist_tol  
    ,telearpu  
    ,teleaddress  
    ,teletmh_device  
    ,agentcallendtime  
    ,agentcallstarttime  
    ,agentixnstarttime  
    ,agentixnstoptime  
    ,group_reason_code1_text  
    ,group_reason_code2_text  
    ,group_reason_code3_text  
    ,sub_reason_code1_text  
    ,sub_reason_code2_text  
    ,reason_code_text  
    ,sub_reason_code3_text  
    ,teleamountblacklisttmh  
    ,teleamountblacklisttol  
    ,teleamountblacklisttvs  
    ,teleblacklist_tmh  
    ,teleblacklist_tvs  
    ,telecrm_sr  
    ,teledata1  
    ,teledata10  
    ,teledata11  
    ,teledata12  
    ,teledata13  
    ,teledata14  
    ,teledata15  
    ,teledata2  
    ,teledata3  
    ,teledata4  
    ,teledata5  
    ,teledata6  
    ,teledata7  
    ,teledata8  
    ,teledata9  
    ,telegroupprojectname  
    ,telelead_contacttimeend  
    ,telelead_contacttimestart  
    ,telelead_dimensions1  
    ,telelead_dimensions2  
    ,telelead_dimensions3  
    ,telelead_dimensions4  
    ,telelead_dimensions5  
    ,telelead_personar  
    ,telelead_secondoffer  
    ,telelead_targetagent  
    ,telelead_tier  
    ,telenontelco2ndoffer  
    ,telenontrue_2ndoffer  
    ,telenontrue_offer  
    ,teleproductexitingproductaging  
    ,teleremark  
    ,telesendattempt  
    ,telesubgroupprojectname  
    ,teletelco2ndoffer  
    ,teletelco3ndoffer  
    ,teletolcoverage  
    ,teletollifestyle  
    ,teletruecard  
    ,insert_dt  
    ,call_datetime 
    ,hd_loaddate 
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_PDS_ONPREMIS
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






