#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_MNTH_BILL_BNPL_DETL_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Kosin Y.
# Date Created   : 2022-12-28
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh


if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

## VALIDATE DATA
MSG="Check Sale order Charge Amount from Invoice & LCBS"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (
	select 
		a.INV_MNTH
		,a.acct_id
		,a.BILL_STMT_ID
		,a.BILL_CYC_ID 
		,a.SALE_ORDER_ID
		,a.INSTLMNT_CYCL_NMBR	
		,a.CHRG_AMNT
		,'xxx'
		,b.sale_order_id	
		,b.instalment_cycle_number
		,b.charged_amount
		,case 
			WHEN b.STATUS = 4 AND UPPER(COALESCE(TRIM(b.CLOSURE_DESCRIPTION), 'NA')) = 'EXPIRE SALE RETURN' THEN 'Terminate Sale Return'
			WHEN b.STATUS = 4 AND UPPER(COALESCE(TRIM(b.CLOSURE_DESCRIPTION), 'NA')) <> 'EXPIRE SALE RETURN' THEN 'Terminate Customer Request'
			WHEN b.STATUS = 3 then 'Terminate Force Churn'
			WHEN b.STATUS = 1 then 'Active'
		end as STATUS
		,zeroifnull(a.CHRG_AMNT) - zeroifnull(b.charged_amount) as diff_charged_amount
	from ${DB_AGG}.MNTH_BILL_BNPL_DETL as a 
	left join (
		select distinct 
			sale_order_id
			,instalment_cycle_number 
			,item_price
			,charged_amount
			,status
			,CLOSURE_DESCRIPTION
		from ${DB_BASE}.DWR_LCBS_INSTALLMENT_PLAN_DETAIL 
	) as b
		on a.sale_order_id = b.sale_order_id
		and a.INSTLMNT_CYCL_NMBR = b.instalment_cycle_number
	where 1=1
	and a.business_date = date '${DATA_DATE}'
	and a.CHRG_AMNT <> b.charged_amount
	and (
				(
					case
                        WHEN b.STATUS = 4 AND UPPER(COALESCE(TRIM(b.CLOSURE_DESCRIPTION), 'NA')) = 'EXPIRE SALE RETURN' THEN 'Terminate Sale Return'
                        WHEN b.STATUS = 4 AND UPPER(COALESCE(TRIM(b.CLOSURE_DESCRIPTION), 'NA')) <> 'EXPIRE SALE RETURN' THEN 'Terminate Customer Request'
                        WHEN b.STATUS = 3 then 'Terminate Force Churn'
                        WHEN b.STATUS = 1 then 'Active'
                	end <> 'Terminate Sale Return'
				) or (
					case
                        WHEN b.STATUS = 4 AND UPPER(COALESCE(TRIM(b.CLOSURE_DESCRIPTION), 'NA')) = 'EXPIRE SALE RETURN' THEN 'Terminate Sale Return'
                        WHEN b.STATUS = 4 AND UPPER(COALESCE(TRIM(b.CLOSURE_DESCRIPTION), 'NA')) <> 'EXPIRE SALE RETURN' THEN 'Terminate Customer Request'
                        WHEN b.STATUS = 3 then 'Terminate Force Churn'
                        WHEN b.STATUS = 1 then 'Active'
                	end = 'Terminate Sale Return'
					and a.CHRG_AMNT <> 0 
				)
		)

	order by 1,2,3
     ) A ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
