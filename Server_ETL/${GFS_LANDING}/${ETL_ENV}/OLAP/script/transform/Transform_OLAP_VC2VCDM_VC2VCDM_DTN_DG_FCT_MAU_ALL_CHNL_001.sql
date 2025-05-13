/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_DG_FCT_MAU_ALL_CHNL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DTN_DG_FCT_MAU_ALL_CHNL
#  Team            :  Marketing
#  Developer       :  Suebsakul A.
#  SA              :  Suebsakul A.
#  Description     :  Monthly Active User (MAU)
#  --------------------------------------------------------------------
#  Purpose         :  Marketing data platform
#  Target Table    :  EDMOACS.DTN_DG_FCT_MAU_ALL_CHNL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#
#  Source Tables
#  DTPVTA.FCT_MAU_DTAC_CHNL
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Suebsakul A.           2025-01-20	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VC2VCDM_DTN_DG_FCT_MAU_ALL_CHNL CASCADE;
CREATE TABLE ${DB_STAGE}.VC2VCDM_DTN_DG_FCT_MAU_ALL_CHNL like ${DB_AGG}.FCT_MAU_DTAC_CHNL INCLUDING PROJECTIONS;

ALTER TABLE ${DB_STAGE}.VC2VCDM_DTN_DG_FCT_MAU_ALL_CHNL ADD COLUMN VC_PAR_KEY  date;
ALTER TABLE ${DB_STAGE}.VC2VCDM_DTN_DG_FCT_MAU_ALL_CHNL ADD COLUMN VC_SYN_DATE timestamp;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_DG_FCT_MAU_ALL_CHNL
SELECT
       *
      ,DT                as VC_PAR_KEY
      ,CURRENT_TIMESTAMP as VC_SYN_DATE
FROM ${DB_AGG}.FCT_MAU_DTAC_CHNL
WHERE DT = '${DATE_DATE}'::DATE;
