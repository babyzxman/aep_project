/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_IC_IC_DAIL_MKS_IC_GA_TMBN_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DAIL_MKS_IC_GA_TMBN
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Paradee L.            2023-08-04         Initial Version
#  2.0       Naruebej H.           2024-05-15         dash_fb_mktshare_locn Project
#  ---------------------------------------------------------------------
########################################################################*/
---------------------------------
-- INSERT INTO READY TO TARGET --
---------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(       DAY_ID
       ,REGION
       ,CLSTR_NM
       ,PROVNC_NM
       ,AMPHUR_NM
       ,TMBN_NM
       ,GA_FLG
       ,SUBR_TYPE_NM
       ,DTAC_IC_GA_NSUBR
       ,TRUE_IC_GA_NSUBR
       ,AIS_IC_GA_NSUBR
       ,BUSINESS_DATE
)
SELECT DAY_ID
      ,REGION
      ,CLSTR_NM
      ,PROVNC_NM
      ,AMPHUR_NM
      ,TMBN_NM
      ,GA_FLG
      ,SUBR_TYPE_NM
      ,SUM(DTAC_IC_GA_NSUBR) AS DTAC_IC_GA_NSUBR
      ,SUM(TRUE_IC_GA_NSUBR) AS TRUE_IC_GA_NSUBR
      ,SUM(AIS_IC_GA_NSUBR) AS AIS_IC_GA_NSUBR
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  ${DB_AGG}.DAIL_MKS_IC_GA_SUBR_TMBN
WHERE BUSINESS_DATE = '${DATE_DATE}'::DATE
AND   GA_FLG IN ('Y','R')
GROUP BY 1,2,3,4,5,6,7,8
;
