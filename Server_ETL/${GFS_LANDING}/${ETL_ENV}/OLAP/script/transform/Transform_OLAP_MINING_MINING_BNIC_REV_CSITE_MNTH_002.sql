/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_MINING_MINING_BNIC_REV_CSITE_MNTH_002.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.BNIC_REV_CSITE_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTA
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.           2024-07-16        Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

select current_timestamp(0);

--**************************************************************************************--
-- FCT_MNTH_REVN
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_FCT_MNTH_REVN;

/*CREATE TABLE ${DB_STAGE}.MINING_BNIC_FCT_MNTH_REVN
AS
(
SELECT SUBR_ID 
    ,COST_CPA
    ,COST_IDD
    ,COST_IR 
	,REVN_USG_PRP
	,REVN_FEE_PRP
	,REVN_BILL
	,REVN_NON_BILL
	,ZEROIFNULL(REVN_USG_PRP) + ZEROIFNULL(REVN_FEE_PRP) + ZEROIFNULL(REVN_BILL) + ZEROIFNULL(REVN_NON_BILL) AS REVN_AMT
FROM ${DB_AGG}.FCT_MNTH_REVN AS FCT
WHERE FCT.MNTH_ID = ${MONTH_ID}
AND (COST_CPA > 0 OR
     COST_IDD > 0 OR
     COST_IR  > 0 OR
	 REVN_USG_PRP > 0 OR
	 REVN_FEE_PRP > 0 OR
	 REVN_BILL > 0 OR
	 REVN_NON_BILL > 0)
)SEGMENTED BY HASH(SUBR_ID) ALL NODES;
*/
CREATE TABLE ${DB_STAGE}.MINING_BNIC_FCT_MNTH_REVN
AS
(
SELECT
 SUBR_ID
,IMSI_NUM
,ACCT_TYPE
,ACCT_TYPE_CD
,ACCT_CLASS_CD
,SBSCRPN_CLASS_CD
,CCB_STAT_CD
,SWTCH_OFF_DT
,SIM_SPCL_TYPE_CD
,CLT_REVN_AF_SHRE AS REVN_AMT
FROM ${DB_AGG}.SNP_MNTH_SUBR_ANLS
WHERE MNTH_ID = ${MONTH_ID}
)SEGMENTED BY HASH(SUBR_ID) ALL NODES;


select current_timestamp(0);

--**************************************************************************************--
-- Summary with profile.
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_BS_USG_CSITE_MNTH_PRE;
CREATE TABLE ${DB_STAGE}.MINING_BNIC_BS_USG_CSITE_MNTH_PRE
AS
( 
SELECT COALESCE(USG.ROOT_SBSCRPN_ID, FCT.SUBR_ID) AS ROOT_SBSCRPN_ID
    ,FCT.IMSI_NUM AS IMSI_NUM
    ,COALESCE(USG.ACCT_TYPE, FCT.ACCT_TYPE) AS ACCT_TYPE
    ,USG.CELL_SITE_ID
    ,USG.CALL_NATION
    ,USG.FULL_MNTH_FLG
    ,USG.SUM_USG
    ,USG.SUM_VC_USG
    ,USG.SUM_ALC_SUM_VC_USG
    ,USG.SUM_DATA_USG
    ,USG.SUM_VC_MOU
    ,USG.SUM_VC_DURN
    ,USG.SUM_ALC_SUM_VC_DURN
    ,USG.SUM_VC_MOU_INCOM
    ,USG.SUM_VC_DURN_INCOM
    ,USG.SUM_VC_MOU_OUTG
    ,USG.SUM_VC_DURN_OUTG
    ,USG.SUM_ALC_VC_DURN_OUTG
    ,USG.SUM_DATA_MOU
    ,USG.SUM_DATA_DURN
    ,USG.SUM_ALC_DATA_DURN
    ,USG.SUM_VOL_MB
    ,USG.SUM_ALC_VOL_MB
    ,USG.SUM_VOL_BYTE
    ,USG.SUM_ALC_VOL_BYTE
--  ,USG.SUM_REVENUE
--  ,USG.SUM_ALC_REVENUE
    ,USG.ALC_TYPE
    ,USG.MIX_VC_DATA
    ,USG.CSITE_RANK
    ,USG.PCT_SITE_ACCUM
    ,USG.NTWK_SITE_ID
    ,USG.CELL_SITE_DESC
    ,USG.CELL_NM
    ,USG.TUMBON_CD
    ,USG.TUMBON_EN
    ,USG.TUMBON_TH
    ,USG.AMPHUR_CD
    ,USG.AMPHUR_EN
    ,USG.AMPHUR_TH
    ,USG.PROVINCE_CD
    ,USG.PROVINCE_EN
    ,USG.PROVINCE_TH
    ,USG.CCAATT_CD
    ,USG.STD_SITE_NM
    ,USG.STD_SITE_REF
    ,USG.LATITUDE
    ,USG.LONGITUDE
    ,USG.MNTH_ID
    ,FCT.REVN_AMT
    ,COALESCE((FCT.REVN_AMT*(MIX_VC_DATA)),FCT.REVN_AMT)::DECIMAL(38,20) AS ALC_REVN
 /* ,(FCT.COST_CPA*(MIX_VC_DATA))::DECIMAL(38,20) AS CPA_ALC_REVN
    ,(FCT.COST_IDD*(MIX_VC_DATA))::DECIMAL(38,20) AS IDD_ALC_REVN
    ,(FCT.COST_IR *(MIX_VC_DATA))::DECIMAL(38,20) AS IR_ALC_REVN */
FROM ${DB_STAGE}.MINING_BNIC_FCT_MNTH_REVN AS FCT
FULL JOIN ${DB_STAGE}.MINING_BNIC_USG_MNTH_PRFL_INFO AS USG
  ON FCT.SUBR_ID = USG.ROOT_SBSCRPN_ID
--AND USG.MNTH_ID = ${MONTH_ID}
)SEGMENTED BY HASH(ROOT_SBSCRPN_ID) ALL NODES;

select current_timestamp(0);

--DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_MNTH_PRFL_INFO;

--**************************************************************************************--
-- Prepaid, DOB revenue
--**************************************************************************************--
/* DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_MNTH_PP_SUBR_REVN;
CREATE TABLE ${DB_STAGE}.MINING_BNIC_MNTH_PP_SUBR_REVN
AS
(
SELECT 
 SUBR_ID
,DOB_REVN
FROM ${DB_AGG}_DASH.MNTH_PP_SUBR_REVN
WHERE MNTH_ID = ${MONTH_ID}
and DOB_REVN > 0
)SEGMENTED BY HASH(SUBR_ID) ALL NODES;

select current_timestamp(0);

--**************************************************************************************--
-- MNTH_DTAC_RWRD
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_MNTH_DTAC_RWRD;
CREATE TABLE ${DB_STAGE}.MINING_BNIC_MNTH_DTAC_RWRD
AS
(
SELECT SUBR_ID
	,ARPU_3MNTH ARPU
FROM ${DB_AGG}.MNTH_DTAC_RWRD
WHERE MNTH_ID = ${MONTH_ID}
AND ARPU_3MNTH > 0
)SEGMENTED BY HASH(SUBR_ID) ALL NODES;

select current_timestamp(0);

--**************************************************************************************--
-- Prepaid, DOB revenue
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_BS_USG_CSITE_MNTH_PRE;
CREATE TABLE ${DB_STAGE}.MINING_BNIC_BS_USG_CSITE_MNTH_PRE
AS
(
SELECT REVN.*
    ,PP_REVN.DOB_REVN
    ,(PP_REVN.DOB_REVN*(MIX_VC_DATA))::DECIMAL(38,20)  AS DOB_ALC_REVN
FROM ${DB_STAGE}.MINING_BNIC_BS_USG_CSITE_MNTH_REVN AS REVN
LEFT JOIN ${DB_STAGE}.MINING_BNIC_MNTH_PP_SUBR_REVN AS PP_REVN
  ON PP_REVN.SUBR_ID = REVN.ROOT_SBSCRPN_ID
WHERE 1=1
)
SEGMENTED BY HASH(ROOT_SBSCRPN_ID) ALL NODES
;
*/
select current_timestamp(0);

--DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_BS_USG_CSITE_MNTH_REVN;
--DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_MNTH_PP_SUBR_REVN;

