/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_USG_IDD_OUTG_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_USG_IDD_OUTG_MNTH
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.BS_USG_IDD_OUTG_MNTH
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
#  1.0		Owat      	  2021-03-04  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
	
DROP TABLE IF EXISTS DTPVTT.TEMP_IDD_CNTRY_FCT_USG_DAIL ;

CREATE  TABLE DTPVTT.TEMP_IDD_CNTRY_FCT_USG_DAIL 
AS  SELECT 
  SUBR_ID
 ,USG_SRVC_PROD_ID
 ,TRMNG_CNTRY_CD
 ,TRMNG_CNTRY_NM
 ,SUM(NO_OF_EVENTS) AS NO_OF_EVENTS
 ,SUM(SUM_OF_ACTL_DUR) AS SUM_OF_ACTL_DUR
FROM ${DB_AGG}.FCT_IDD_USG AS FCT
WHERE FCT.DT BETWEEN '${MONTH_FDATE}' AND  '${MONTH_LDATE}'
      AND FCT.INCMNG_OUTGNG_IND = 'Outgoing'
GROUP BY  
  SUBR_ID
 ,USG_SRVC_PROD_ID
 ,TRMNG_CNTRY_CD
 ,TRMNG_CNTRY_NM

SEGMENTED BY HASH(SUBR_ID) ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_IDD_CNTRY_FCT_USG_DAIL');


