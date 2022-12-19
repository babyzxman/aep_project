/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_CORP_CUST_PROF_003.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_CORP_CUST_PROF
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.CORP_CUST_PROF
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Kanokwan R.        29-01-2021       Initial Version
#  2.0        Surasak C.         26-07-2022       AEP: Vertica Optimization
#  3.0        Kanokwan R.        08-12-2022       Decrypt : modify column encrypt to decrypt
#  ---------------------------------------------------------------------
########################################################################*/

TRUNCATE TABLE DTPVTA_PRIVATE.CORP_CUST_PROF;
/* -------------------------------------------------------------
 -- Change value Encrypt to decrypt
----------------------------------------------------------------*/
INSERT INTO DTPVTA_PRIVATE.CORP_CUST_PROF
(CORP_GRP_CD
,PARTY_ID
,PARTY_NM
,CREATED_DT
,SBSCRPN_ID
,SWTCH_ON_DT
,SWTCH_OFF_DT
,SB_CUST_TITLE                                   
,SB_CUST_FN                                      
,SB_CUST_LN                                      
,SB_CUST_NM                                      
,SBSCRPN_CLASS_CD                                
,SBSCRPN_CLASS_NM                                
,SBSCRPN_STAT_TYPE_CD                            
,SBSCRPN_STAT_TYPE_NM                            
,SBSCRPN_STAT_RSN_CD
,SBSCRPN_STAT_RSN_TYPE_CD
,SBSCRPN_STAT_RSN_SRC_CD
,SB_ADD_CR_LMT_START_DT                          
,SB_ADD_CR_LMT_END_DT                            
,SB_LAST_INV_DT                                  
,SB_NEXT_INV_DT                                  
,PROD_ID
,PROD_NM
,ACCS_METH_ID
,SUBR_NUMB
,ACCT_ID
,COMP_CD
,COMP_SHRT_NM
,ACCT_TYPE_NM                                    
,ACCT_STAT_CD
,ACCT_STAT_NM                                    
,BILL_DAY
,IDFCN_TYPE_CD
,IDFCN_NUM
,HOME_PHONE_NM                                   
,HOME_FAX_NM                                     
,OFFC_TEL_NM                                     
,OFFC_FAX_NM                                     
,EMAIL_ADDR                                      
,LEGAL_ADDR_NM
,LEGAL_ADDR_NM2                                   
,LEGAL_AMPHUR_NM                                 
,LEGAL_PROVNC_NM                                 
,LEGAL_CNTRY_NM                                  
,LEGAL_POST_CD                                   
,ACCT_ADDR_NM
,ACCT_ADDR_NM2                                    
,ACCT_AMPHUR_NM                                  
,ACCT_PROVNC_NM                                  
,ACCT_CNTRY_NM                                   
,ACCT_POST_CD                                    
,SBSCRPN_IR_CR_LMT_AMT                           
,ACCT_ARRRS_PLAN_CD                              
,ACCT_ARRRS_PLAN_NM                              
,ACCT_ARRRS_STAT_NM                              
,ACCT_NEXT_COLLCT_EVENT_DT
,ACCT_CR_LMT_PLAN_CD
,ACCT_CR_LMT_PLAN_NM
,ACCT_CR_LMT_STAT_NM                             
,ACCT_CR_LMT_AMT                                 
,ACCT_SG_CR_LMT_AMT                              
,ACCT_ADD_CR_LMT_AMT                             
,ACCT_LST_AR_DT                                  
,ACCT_LST_AR_STAGE_CD                            
,ACCT_LST_AR_STAGE_NM                            
,ACCT_LST_CR_DT                                  
,ACCT_LST_CR_STAGE_CD                            
,ACCT_LST_CR_STAGE_NM                            
,ACCT_NEXT_INV_DT                                
,ACCT_NXT_CR_DT                                  
,ACCT_FUTURE_CR_DT                               
,NO_DAY_NXT_CR_DT
,NXT_CR_LMT_PLAN_STEP_NUM
,NXT_CR_LMT_PLAN_STEP_NM
,NXT_CR_LMT_STAT_CD
,NXT_CR_LMT_PLAN_CD
,ACCT_GRADE_CD                                   
,ACCT_GRADE_NM                                   
,ACCT_GRADE_SRC_CD
,ACCT_GRADE_DESC
,OFFER_ID                                        
,SB_DEAL_CD                                      
,ACCT_SEC_CUST_NUM                               
,SB_SEC_CUST_PREFX                               
,SB_SEC_CUST_FN                                  
,SB_SEC_CUST_LN                                  
,SB_SEC_CUST_LANG_CD                             
,SB_SEC_CUST_LANG_DESC                           
,ACCT_SEC_LEGAL_ADDR                             
,ACCT_SEC_LEGAL_CNTRY_NM                         
,ACCT_SEC_LEGAL_POST_CD                          
,ACCT_SEC_MAIL_ADDR                              
,ACCT_SEC_MAIL_CNTRY_NM                          
,ACCT_SEC_MAIL_POST_CD                           
,DEMOG_CD
,SB_E1_TYPE_CD                                   
,SB_E1_TYPE_DESC                                 
,AMPS_HNDST_ID
,PCN_HNDST_ID
,IMEI_NUM
,IMEI_RNG                                        
,SIM_INSTC_ID                                    
,IMSI_NUM                                        
,LEASING_CD                                      
,LEASING_DESC                                    
,LEASING_START_DT                                
,LEASING_EXPR_DT                                 
,COPR_GRP_BILL_DAY
,LEGAL_TMBN_NM
,ACCT_TMBN_NM  
,ACCT_SEC_LEGAL_TMBN_NM
,ACCT_SEC_LEGAL_AMPHUR_NM
,ACCT_SEC_LEGAL_PROVNC_NM    
,ACCT_SEC_MAIL_TMBN_NM
,ACCT_SEC_MAIL_AMPHUR_NM
,ACCT_SEC_MAIL_PROVNC_NM                  
,WTH_SRVC_FLG
,EDW_PROD_ID
,EDW_SIM_INSTC_ID
,EDW_SBSCRPN_STAT_RSN_CD
,REC_START_DT
,REC_END_DT
,REC_DELETED_FLAG
,CTL_ID
,INS_PROC_NAME
,INS_TXF_BATCHID
,UPD_PROC_NAME
,UPD_TXF_BATCHID
,BUSINESS_DATE
,EXECUTION_ID 
,PROCESS_NAME 
,DW_LAST_UPDATE_TIME
)
SELECT CORP_GRP_CD
      ,PARTY_ID
      ,VoltageSecureAccess(PARTY_NM USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS PARTY_NM
      ,CREATED_DT
      ,SBSCRPN_ID
      ,SWTCH_ON_DT
      ,SWTCH_OFF_DT
      ,SB_CUST_TITLE                                   
      ,VoltageSecureAccess(SB_CUST_FN USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS SB_CUST_FN
      ,VoltageSecureAccess(SB_CUST_LN USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS SB_CUST_LN
      ,VoltageSecureAccess(SB_CUST_NM USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS SB_CUST_NM                                     
      ,SBSCRPN_CLASS_CD                                
      ,SBSCRPN_CLASS_NM                                
      ,SBSCRPN_STAT_TYPE_CD                            
      ,SBSCRPN_STAT_TYPE_NM                            
      ,SBSCRPN_STAT_RSN_CD
      ,SBSCRPN_STAT_RSN_TYPE_CD
      ,SBSCRPN_STAT_RSN_SRC_CD
      ,SB_ADD_CR_LMT_START_DT                          
      ,SB_ADD_CR_LMT_END_DT                            
      ,SB_LAST_INV_DT                                  
      ,SB_NEXT_INV_DT                                  
      ,PROD_ID
      ,PROD_NM
      ,VoltageSecureAccess(ACCS_METH_ID USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS ACCS_METH_ID
      ,VoltageSecureAccess(SUBR_NUMB USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS SUBR_NUMB
      ,ACCT_ID
      ,COMP_CD
      ,COMP_SHRT_NM
      ,ACCT_TYPE_NM                                    
      ,ACCT_STAT_CD
      ,ACCT_STAT_NM                                    
      ,BILL_DAY
      ,IDFCN_TYPE_CD
      ,VoltageSecureAccess(IDFCN_NUM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS IDFCN_NUM
      ,VoltageSecureAccess(HOME_PHONE_NM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS HOME_PHONE_NM
      ,VoltageSecureAccess(HOME_FAX_NM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS HOME_FAX_NM  
      ,VoltageSecureAccess(OFFC_TEL_NM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS OFFC_TEL_NM  
      ,VoltageSecureAccess(OFFC_FAX_NM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS OFFC_FAX_NM  
      ,VoltageSecureAccess(EMAIL_ADDR USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS EMAIL_ADDR                                        
      ,VoltageSecureAccess(LEGAL_ADDR_NM USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS LEGAL_ADDR_NM
      ,VoltageSecureAccess(LEGAL_ADDR_NM2 USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS LEGAL_ADDR_NM2                                   
      ,LEGAL_AMPHUR_NM                                 
      ,LEGAL_PROVNC_NM                                 
      ,LEGAL_CNTRY_NM                                  
      ,LEGAL_POST_CD                                   
      ,VoltageSecureAccess(ACCT_ADDR_NM USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS ACCT_ADDR_NM
      ,VoltageSecureAccess(ACCT_ADDR_NM2 USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS ACCT_ADDR_NM2                                    
      ,ACCT_AMPHUR_NM                                  
      ,ACCT_PROVNC_NM                                  
      ,ACCT_CNTRY_NM                                   
      ,ACCT_POST_CD                                    
      ,SBSCRPN_IR_CR_LMT_AMT                           
      ,ACCT_ARRRS_PLAN_CD                              
      ,ACCT_ARRRS_PLAN_NM                              
      ,ACCT_ARRRS_STAT_NM                              
      ,ACCT_NEXT_COLLCT_EVENT_DT
      ,ACCT_CR_LMT_PLAN_CD
      ,ACCT_CR_LMT_PLAN_NM
      ,ACCT_CR_LMT_STAT_NM                             
      ,ACCT_CR_LMT_AMT                                 
      ,ACCT_SG_CR_LMT_AMT                              
      ,ACCT_ADD_CR_LMT_AMT                             
      ,ACCT_LST_AR_DT                                  
      ,ACCT_LST_AR_STAGE_CD                            
      ,ACCT_LST_AR_STAGE_NM                            
      ,ACCT_LST_CR_DT                                  
      ,ACCT_LST_CR_STAGE_CD                            
      ,ACCT_LST_CR_STAGE_NM                            
      ,ACCT_NEXT_INV_DT                                
      ,ACCT_NXT_CR_DT                                  
      ,ACCT_FUTURE_CR_DT                               
      ,NO_DAY_NXT_CR_DT
      ,NXT_CR_LMT_PLAN_STEP_NUM
      ,NXT_CR_LMT_PLAN_STEP_NM
      ,NXT_CR_LMT_STAT_CD
      ,NXT_CR_LMT_PLAN_CD
      ,ACCT_GRADE_CD                                   
      ,ACCT_GRADE_NM                                   
      ,ACCT_GRADE_SRC_CD
      ,ACCT_GRADE_DESC
      ,OFFER_ID                                        
      ,SB_DEAL_CD                                      
      ,ACCT_SEC_CUST_NUM                               
      ,SB_SEC_CUST_PREFX                               
      ,VoltageSecureAccess(SB_SEC_CUST_FN USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS SB_SEC_CUST_FN
      ,VoltageSecureAccess(SB_SEC_CUST_LN USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS SB_SEC_CUST_LN                                
      ,SB_SEC_CUST_LANG_CD                             
      ,SB_SEC_CUST_LANG_DESC                           
      ,ACCT_SEC_LEGAL_ADDR                            
      ,ACCT_SEC_LEGAL_CNTRY_NM                         
      ,ACCT_SEC_LEGAL_POST_CD                          
      ,ACCT_SEC_MAIL_ADDR                             
      ,ACCT_SEC_MAIL_CNTRY_NM                          
      ,ACCT_SEC_MAIL_POST_CD                           
      ,DEMOG_CD
      ,SB_E1_TYPE_CD                                   
      ,SB_E1_TYPE_DESC                                 
      ,AMPS_HNDST_ID
      ,VoltageSecureAccess(PCN_HNDST_ID USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS PCN_HNDST_ID
      ,VoltageSecureAccess(IMEI_NUM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS IMEI_NUM
      ,IMEI_RNG                                        
      ,SIM_INSTC_ID                                    
      ,VoltageSecureAccess(IMSI_NUM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS IMSI_NUM                                        
      ,LEASING_CD                                      
      ,LEASING_DESC                                    
      ,LEASING_START_DT                                
      ,LEASING_EXPR_DT                                 
      ,COPR_GRP_BILL_DAY
      ,LEGAL_TMBN_NM
      ,ACCT_TMBN_NM  
      ,ACCT_SEC_LEGAL_TMBN_NM
      ,ACCT_SEC_LEGAL_AMPHUR_NM
      ,ACCT_SEC_LEGAL_PROVNC_NM    
      ,ACCT_SEC_MAIL_TMBN_NM
      ,ACCT_SEC_MAIL_AMPHUR_NM
      ,ACCT_SEC_MAIL_PROVNC_NM                  
      ,WTH_SRVC_FLG
      ,EDW_PROD_ID
      ,EDW_SIM_INSTC_ID
      ,EDW_SBSCRPN_STAT_RSN_CD
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
      ,${EXECUTION_ID} AS EXECUTION_ID 
      ,'${PROCESS_NAME}' PROCESS_NAME 
      ,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME
	  
FROM  ${DB_STAGE}.${RTG_TABLE_NAME}
;
