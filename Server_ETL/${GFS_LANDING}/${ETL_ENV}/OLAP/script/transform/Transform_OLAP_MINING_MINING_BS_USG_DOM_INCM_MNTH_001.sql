/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_USG_DOM_OUTG_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_USG_DOM_OUTG_MNTH
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.BS_USG_DOM_OUTG_MNTH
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
	
DROP TABLE IF EXISTS DTPVTT.TEMP_DOM_IN_FCT_USG_DAIL ;

CREATE  TABLE DTPVTT.TEMP_DOM_IN_FCT_USG_DAIL 
AS  SELECT 
  SUBR_ID
 ,OPR_ID
 ,DT
-- ,USG_TYPE
 ,USG_SRVC_PROD_ID
 ,PEAK_OFF_PEAK_PERIOD
 ,SUM(NO_OF_EVENTS) AS NO_OF_EVENTS
 ,SUM(SUM_OF_ACTL_DUR) AS SUM_OF_ACTL_DUR
 ,SUM(SUM_OF_MOU) AS SUM_OF_MOU
-- ,SUM(SUM_OF_ACTL_VOL) AS SUM_OF_ACTL_VOL
FROM DTPVTA.FCT_USG_DAIL AS FCT
WHERE FCT.DT BETWEEN '${MONTH_FDATE}' AND  '${MONTH_LDATE}'
      AND FCT.INCMNG_OUTGNG_IND = 'Incoming'
GROUP BY  
  SUBR_ID
 ,OPR_ID
 ,DT
-- ,USG_TYPE
 ,USG_SRVC_PROD_ID
 ,PEAK_OFF_PEAK_PERIOD

SEGMENTED BY HASH(SUBR_ID) ALL NODES;

SELECT ANALYZE_STATISTICS ('DTPVTT.TEMP_DOM_IN_FCT_USG_DAIL');


