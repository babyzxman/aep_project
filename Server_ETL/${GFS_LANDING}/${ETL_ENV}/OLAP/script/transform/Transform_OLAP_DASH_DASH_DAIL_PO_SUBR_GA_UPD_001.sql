--##########################################################################--
--# Script        : Transform_OLAP_DASH_DASH_DAIL_PO_SUBR_GA_UPD_001.sql   #--
--# Project       :                                                        #--
--# Area Name     : Dashboard (DASH)                                       #--
--# Process name  : DASH_DAIL_PO_SUBR_GA_UPD                               #--
--# Team          : BI                                                     #--
--# SA            :                                                        #--
--# Developer     : Watcharin Ko.                                          #--
--# Description   : Postpaid Gross Add Transaction                         #--
--# ---------------------------------------------------------------------- #--
--# Purpose       : SQL Script to load T3                                  #--
--# Target table  : DTPVTA_DASH.DAIL_PO_SUBR_GA                            #--
--# ---------------------------------------------------------------------- #--
--# DATABASE VARIABLES AND SUBSTITUTE VALUES                               #--
--#     ${DATE_DATE}   = Businessdate                                      #--
--#     ${DB_RUNNING}  = VERTICA                                           #--
--#     ${DB_STAGE}    = DTPVTT                                            #--
--#     ${DB_ODS}      = DTPVTO                                            #--
--#     ${DB_AGG}      = DTPVTA                                            #--
--#     ${DB_TRG}      = DTPVTC                                            #--
--#     ${DB_COMMON}   = DTPVTC                                            #--
--#     ${DB_BASE}     = DTPVTB                                            #--
--#     ${DB_AGG_DASH} = DTPVTA_DASH                                       #--
--# ---------------------------------------------------------------------- #--
--# Change Log History:                                                    #--
--# Changed Date      Changed By             Descriptions                  #--
--# ---------------------------------------------------------------------- #--
--# 2022-01-21        Watcharin Ko.          Initial Version               #--
--# ---------------------------------------------------------------------- #--
--##########################################################################--


UPDATE ${DB_AGG_DASH}.DAIL_PO_SUBR_GA
SET  FIRST_BILL_PAYMENT_90D_FLAG   = 'N'
    ,FIRST_BILL_PAYMENT_120D_FLAG  = 'N'
    ,SECOND_BILL_PAYMENT_90D_FLAG  = 'N'
    ,SECOND_BILL_PAYMENT_120D_FLAG = 'N'
    ,ADVC_DVC_FLAG                 = 'N'
    ,DTACATHOME_FLAG               = 'N'
    ,BLACKLIST_SHARING_FLAG        = 'N'
    ,BUSINESS_DATE                 = DATE'${DATE_DATE}'
    ,EXECUTION_ID                  = ${EXECUTION_ID}
    ,DW_LAST_UPDATE_TIME           = CURRENT_TIMESTAMP(0)
WHERE SWON_DT =  DATE'${DATE_DATE}' ;
