/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_MDID_CUST_PROFL_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To To maintain transaction partner person.
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Krailas S.	           16-03-2022	   Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert => MDID_CUST_PROFL
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(SUBR_ID
,SBSCRPN_ID
,MSISDN
,ACCOUNT_ID
,CUST_STAT
,SIM_TYPE
,CONSENT_FLG
,DOC_ID_4DGT
,DOC_TYPE
,CNTRY_OF_ISSUER
,ACTN_BY
,TERM_RSN_DESC
,SUSP_RSN_DESC
,RTR_CD
,RTR_NM
,RTR_USER_NM
,AUDIT_STAT
,AUDIT_DTTM
,AUDIT_DESC
,CRTD_BY
,CRTD_DTTM
,UPDATED_BY
,UPDATED_DTTM
,BUSINESS_DATE
,FILE_DATE
)
select B.SUBR_ID
,B.CURR_SBSCRPN_ID as SBSCRPN_ID
,A.MobileNo as MSISDN
,B.ACCT_ID
,CASE WHEN A.STATUS = 'A' then 'Active'
	WHEN A.STATUS = 'S' then 'Suspended'
	ELSE 'Terminated' end as CUST_STAT 
,B.SUBR_TYPE_NM AS SIM_TYPE
,C.CONS_FLAG
,A.DocNo4Digit as DOC_ID_4DGT
,A.DocType as DOC_TYPE
,A.DocCountry as CNTRY_OF_ISSUER
,A.UpdatedBy as ACTN_BY
,A.TerminatedReason as TERM_RSN_DESC
,A.SuspendedReason as SUSP_RSN_DESC
,A.RetailerCode as RTR_CD
,A.RetailerName as RTR_NM
,A.RetailerUser as RTR_USER_NM
,A.AuditStatus as AUDIT_STAT
,A.AuditDateTime as AUDIT_DTTM
,A.AuditDesc as AUDIT_DESC
,A.CreatedBy as CRTD_BY
,A.CreatedDateTime as CRTD_DTTM
,A.UpdatedBy as UPDATED_BY
,A.UpdatedDateTime as UPDATED_DTTM
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
,A.FILE_DATE::DATE as FILE_DATE
from DTPVTB.DWR_MDID_CUSTOMER as A
Left join DTPVTA.SBSCRPN_LOGIC  as B
on A.CURR_SBSCRPN_ID = B.CURR_SBSCRPN_ID
Left join DTPVTB.DWR_CCB_CS_CONS_PROF as C
on A.CURR_SBSCRPN_ID = C.SBSCRPN_ID
AND  C.REGS_TYPE= '01' --MDID
--AND  C.CONS_FLAG = 'Y'
where A.RCRD_END_DT = '9999-12-31 23:59:59' 
and A.FILE_DATE = '${DATE_DATE}'::DATE
--and A.UpdatedDateTime = A.RCRD_STRT_DT