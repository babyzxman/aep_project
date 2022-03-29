/*******************************************************************************
  Script     : Transform_OLAP_CBS_MIG_BS_DEBT_MNTH_001.sql
  Developer  : Khachornpop W
  Create date: 25-FEB-2020
  Description:
*******************************************************************************/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT ROOT_SBSCRPN_ID
,CURR_SBSCRPN_ID*-1
,KEY_MNTH
,FULL_MNTH_FLG
,PMT_PRTL_BLL_CNT
,PMT_ON_TIME_BLL_CNT
,BLL_CNT
,BLL_PAID_AFT_ISSU_DAY_CNT
,BLL_PAID_AFT_DUE_DAY_CNT
,BLL_UNPAID_CNT
,BLL_UNPAID_FST_DT
,CURR_OUTSTND_BAL_AMT
,DEBT_OUTSTND_BAL_AMT
from ${DB_STAGE}.MIG_BS_DEBT_MNTH
WHERE mod(CURR_SBSCRPN_ID,10) = 2;

