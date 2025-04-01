 /*#######################################################################
-- Script Name    : Transform_OLAP_SUB_SUB_API_CREDITSCORE_DTAC_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_SUB_API_CREDITSCORE_DTAC 
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.API_CREDITSCORE_DTAC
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
#  1.0       Phuwasit C.           2024-11-26      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
------------------------------------------------------------------------------------------
-- CONSENT NON-TELCO
------------------------------------------------------------------------------------------
--DROP TABLE IF EXISTS DTPVTA.API_CREDITSCORE_DTAC; 
TRUNCATE TABLE DTPVTT.API_CREDITSCORE_DTAC_SUB;
INSERT INTO DTPVTT.API_CREDITSCORE_DTAC_SUB 
with subs_plain as (
		SELECT
        --MNTH_ID,
        --SUBR_ID, 
        MSISDN,
        VoltageSecureAccess(MSISDN USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ) as MSISDN_DECRYPT,
        --ACCT_TYPE_CD
        CASE WHEN CONSENT_NONTELCO_DTAC_STAT = 'CONSENT' OR CONSENT_NONTELCO_AFFILIATE_STAT = 'CONSENT' 
             THEN 'Y' ELSE 'N' END AS CREDIT_CONSENT_FLG
        FROM DTPVTA.SNP_MNTH_SUBR_PROFL
        WHERE MNTH_ID = ${DATE_YEAR}${DATE_MONTH}
        AND SUBR_PROFL_TYPE = 'EOM' 
        AND ACCT_TYPE_CD IN (1,0)
        AND CCB_STAT_CD IN ('A', 'S')
), join_credit as (
		select a.*
		from (
		select 
		KEY_MNTH as MNTH_ID,
		SUBR_NUMB as SUBSCRIBER,
		'DTN' as SUBSCRIBER_COMPANY,
		'Credit limit' as CREDIT_TYPE,
		SCORE as CREDIT_SCORE,
		SCORE_GROUP as CREDIT_SCORE_COLOR,
		CRTD_BY as CREDIT_TIER
		from DTPVTA_MN.PO_CREDIT_SCOR
		where 1=1
		and KEY_MNTH = ${DATE_YEAR}${DATE_MONTH} 
		--limit 5
		) a
		union all

		select b.* 
		from (
		select 
		key_mnth as MNTH_ID,
		msisdn as SUBSCRIBER,
		'DTN' as SUBSCRIBER_COMPANY,
		'Device financing' as CREDIT_TYPE,
		score as CREDIT_SCORE,
		score_group as CREDIT_SCORE_COLOR,
		score_decile as CREDIT_TIER
		from DTPVTA_MN.MN_PO_BNPL_SCOR 
		where 1=1
		and KEY_MNTH = ${DATE_YEAR}${DATE_MONTH} 
		--limit 5
		) b
)

select a.MNTH_ID,
b.MSISDN_DECRYPT as SUBSCRIBER,
a.SUBSCRIBER_COMPANY, a.CREDIT_TYPE,
CASE WHEN b.CREDIT_CONSENT_FLG='Y' THEN a.CREDIT_SCORE ELSE NULL END AS CREDIT_SCORE,
CASE WHEN b.CREDIT_CONSENT_FLG='Y' THEN a.CREDIT_SCORE_COLOR ELSE NULL END AS CREDIT_SCORE_COLOR,
CASE WHEN b.CREDIT_CONSENT_FLG='Y' THEN a.CREDIT_TIER ELSE NULL END AS CREDIT_TIER,
b.CREDIT_CONSENT_FLG
from join_credit a
left join subs_plain b on a.SUBSCRIBER=b.MSISDN
where b.msisdn is not null;

