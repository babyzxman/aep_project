/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_MNTH_RFLL_ADJ_PRP_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_MNTH_RFLL_ADJ_PRP 
#  Team          :  BI
#  Developer     :  Puvadee
#  SA            :  Kosin Yodped
#  Description   :  Monthly Refill Adjust
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTPVTA.MNTH_RFLL_ADJ_PRP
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Puvade I.        2020-12-04         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 
------------------------Check for fully Daily before summarized to monthly

SELECT DROP_PARTITIONS('${DB_AGG}.MNTH_RFLL_ADJ_PRP','${MONTH_ID}','${MONTH_ID}','true');
SELECT PARTITION_TABLE('${DB_AGG}.MNTH_RFLL_ADJ_PRP');


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	 PRP_ADJ_MNTH
	,PARTY_ID
	,ACCT_ID
	,SBSCRPN_ID
	,ACCS_METH_ID
	,ACCS_METH_VAL
	,ADJ_DB_AMT
	,ADJ_CR_AMT
	,ADJ_DB_DAY
	,ADJ_CR_DAY
	,ADJ_EXPR_DB_AMT
	,ADJ_EXPR_CR_AMT
	,COMP_CD
	,COMP_SHRT_NM
	,BUSINESS_DATE
)
SELECT
    ${MONTH_ID} AS PRP_ADJ_MNTH
	,PARTY_ID
	,ACCT_ID
	,SBSCRPN_ID
	,ACCS_METH_ID
	,ACCS_METH_VAL
	,SUM(ZEROIFNULL(ADJ_DB_AMT)) AS ADJ_DB_AMT
	,SUM(ZEROIFNULL(ADJ_CR_AMT)) AS ADJ_CR_AMT
	,SUM(ZEROIFNULL(ADJ_DB_DAY)) AS ADJ_DB_DAY
	,SUM(ZEROIFNULL(ADJ_CR_DAY)) AS ADJ_CR_DAY
	,SUM(ZEROIFNULL(ADJ_EXPR_DB_AMT)) AS ADJ_EXPR_DB_AMT
	,SUM(ZEROIFNULL(ADJ_EXPR_CR_AMT)) AS ADJ_EXPR_CR_AMT
	,COMP_CD
	,COMP_SHRT_NM
	,DATE '${MONTH_LDATE}' AS BUSINESS_DATE
FROM	${DB_AGG}.DAIL_RFLL_ADJ_PRP
WHERE	TO_CHAR(PRP_ADJ_DT,'YYYYMM') = '${MONTH_ID}'
GROUP BY 1, 2, 3, 4, 5, 6 ,13 ,14, 15;
