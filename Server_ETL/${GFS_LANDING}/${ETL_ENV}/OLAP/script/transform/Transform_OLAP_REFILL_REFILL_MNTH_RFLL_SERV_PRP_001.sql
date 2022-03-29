/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_MNTH_RFLL_SERV_PRP_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_MNTH_RFLL_SERV_PRP.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.MNTH_RFLL_SERV_PRP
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
#  1.0       Apicharn.L            2020-10-08      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--

CREATE TABLE IF NOT EXISTS ${DB_AGG}.MNTH_RFLL_SERV_PRP
(
       PRP_SERV_MNTH int NOT NULL,
    PARTY_ID int,
    ACCT_ID int,
    SBSCRPN_ID int,
    ACCS_METH_ID varchar(30),
    ACCS_METH_VAL varchar(30),
    COMP_CD varchar(2),
    COMP_SHRT_NM varchar(50),
    SOS_CNT int,
    SOS_AMT numeric(18,4),
    SOS_FEE_CNT int,
    SOS_FEE_AMT numeric(18,4),
    BUFF_CNT int,
    BUFF_AMT numeric(18,4),
    PKG_CNT int,
    PKG_AMT numeric(18,4),
    PRE2PRE_CNT int,
    PRE2PRE_AMT numeric(18,4),
    PRE2PRE_FEE_CNT int,
    PRE2PRE_FEE_AMT numeric(18,4),
    XCHG_M2DAY_CNT int,
    XCHG_M2DAY_AMT numeric(18,4),
    MNTH_FEE_CNT int,
    MNTH_FEE_AMT numeric(18,4),
    SOS_BORW_CNT int,
    SOS_BORW_AMT numeric(18,4),
    DAY_LOAD_AMT int,
    PARE_HAI_CNT numeric(18,4),
    PARE_HAI_AMT numeric(18,4),
    PARE_HAI_UNIT numeric(18,4),
    PARE_HAI_UNIT_SEC numeric(18,4),
    ALRT_NTWK_CNT numeric(18,4),
    CHUK_CHERN_CNT numeric(18,4),
    EDW_ACCS_METH_ID int,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0))
PARTITION BY (MNTH_RFLL_SERV_PRP.PRP_SERV_MNTH);

-- DELETE DATA BEFORE INSERT --
----------------------------------

SELECT DROP_PARTITIONS ('${DB_AGG}.MNTH_RFLL_SERV_PRP', ${MONTH_ID}, ${MONTH_ID});


--INSERT DATA TO TARGET TABLE--

 INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
				 PRP_SERV_MNTH
				,PARTY_ID
				,ACCT_ID
				,SBSCRPN_ID
				,ACCS_METH_ID
				,ACCS_METH_VAL
				,COMP_CD
				,COMP_SHRT_NM
				,SOS_CNT
				,SOS_AMT
				,SOS_FEE_CNT
				,SOS_FEE_AMT
				,BUFF_CNT
				,BUFF_AMT
				,PKG_CNT
				,PKG_AMT
				,PRE2PRE_CNT
				,PRE2PRE_AMT
				,PRE2PRE_FEE_CNT
				,PRE2PRE_FEE_AMT
				,XCHG_M2DAY_CNT
				,XCHG_M2DAY_AMT
				,MNTH_FEE_CNT
				,MNTH_FEE_AMT
				,SOS_BORW_CNT
				,SOS_BORW_AMT
				,DAY_LOAD_AMT
				,PARE_HAI_CNT
				,PARE_HAI_AMT
				,PARE_HAI_UNIT
				,PARE_HAI_UNIT_SEC
				,ALRT_NTWK_CNT
				,CHUK_CHERN_CNT
)
SELECT	${MONTH_ID} AS PRP_SERV_MNTH
				,PARTY_ID
				,ACCT_ID
				,SBSCRPN_ID
				,ACCS_METH_ID
				,ACCS_METH_VAL
				,COMP_CD
				,COMP_SHRT_NM
				,SUM(ZEROIFNULL(SOS_CNT)) AS SOS_CNT
				,SUM(ZEROIFNULL(SOS_AMT)) AS SOS_AMT
				,SUM(ZEROIFNULL(SOS_FEE_CNT)) AS SOS_FEE_CNT
				,SUM(ZEROIFNULL(SOS_FEE_AMT)) AS SOS_FEE_AMT
				,SUM(ZEROIFNULL(BUFF_CNT)) AS BUFF_CNT
				,SUM(ZEROIFNULL(BUFF_AMT)) AS BUFF_AMT
				,SUM(ZEROIFNULL(PKG_CNT)) AS PKG_CNT
				,SUM(ZEROIFNULL(PKG_AMT)) AS PKG_AMT
				,SUM(ZEROIFNULL(PRE2PRE_CNT)) AS PRE2PRE_CNT
				,SUM(ZEROIFNULL(PRE2PRE_AMT)) AS PRE2PRE_AMT
				,SUM(ZEROIFNULL(PRE2PRE_FEE_CNT)) AS PRE2PRE_FEE_CNT
				,SUM(ZEROIFNULL(PRE2PRE_FEE_AMT)) AS PRE2PRE_FEE_AMT
				,SUM(ZEROIFNULL(XCHG_M2DAY_CNT)) AS XCHG_M2DAY_CNT
				,SUM(ZEROIFNULL(XCHG_M2DAY_AMT)) AS XCHG_M2DAY_AMT
				,SUM(ZEROIFNULL(MNTH_FEE_CNT)) AS MNTH_FEE_CNT
				,SUM(ZEROIFNULL(MNTH_FEE_AMT)) AS MNTH_FEE_AMT
				,SUM(ZEROIFNULL(SOS_BORW_CNT)) AS SOS_BORW_CNT
				,SUM(ZEROIFNULL(SOS_BORW_AMT)) AS SOS_BORW_AMT
				,SUM(ZEROIFNULL(DAY_LOAD_AMT)) AS DAY_LOAD_AMT
				,SUM(ZEROIFNULL(PARE_HAI_CNT)) AS PARE_HAI_CNT
				,SUM(ZEROIFNULL(PARE_HAI_AMT)) AS PARE_HAI_AMT
				,SUM(ZEROIFNULL(PARE_HAI_UNIT)) AS PARE_HAI_UNIT
				,SUM(ZEROIFNULL(PARE_HAI_UNIT_SEC)) AS PARE_HAI_UNIT_SEC
				,SUM(ZEROIFNULL(ALRT_NTWK_CNT)) AS ALRT_NTWK_CNT
				,SUM(ZEROIFNULL(CHUK_CHERN_CNT)) AS CHUK_CHERN_CNT
FROM		${DB_AGG}.DAIL_RFLL_SERV_PRP
WHERE	 PRP_SERV_DT  BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
GROUP BY 1, 2, 3, 4, 5, 6,7,8;

