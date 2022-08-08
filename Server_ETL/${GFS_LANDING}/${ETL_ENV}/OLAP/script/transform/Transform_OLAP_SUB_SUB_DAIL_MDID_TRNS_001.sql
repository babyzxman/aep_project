/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_DAIL_MDID_TRNS_001.sql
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
#  1.1		Krailas S.	           10-05-2022	   delete condition LIMIT 1 Over(PARTITION BY C.SBSCRPN_ID ORDER BY C.SEQN,termi.CustomerId DESC)
#  1.2          Nattawut K. 		   05-08-2022	   edit condition LIMIT 1 Over(PARTITION BY C.SBSCRPN_ID,substr(regis.RegisteredDatetime::VARCHAR,12,8)::VARCHAR ORDER BY C.SEQN,regis.CustomerId DESC)
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert => DAIL_MDID_TRNS
----------------------------------------------------------------*/


insert into ${DB_STAGE}.${RTG_TABLE_NAME}
select substr(regis.RegisteredDatetime::VARCHAR,1,10)::DATE as TRNS_DATE,
substr(regis.RegisteredDatetime::VARCHAR,12,8)::VARCHAR as TRNS_DTTM ,
'Registration' as TRNS_TYPE,
regis.MobileNo as MSISDN,
logic.ACCT_ID,
logic.SUBR_ID,
logic.CURR_SBSCRPN_ID  as SBSCRPN_ID,
logic.SUBR_TYPE_NM as SIM_TYPE,
C.CONS_FLAG as CONSENT_FLG,
regis.DocNo4Digit as DOC_ID_4DGT,
regis.DocType as DOC_TYPE,
regis.DocCountry as CNTRY_OFF_ISSUER,
regis.RegisteredBy as REG_UNREG_CHNL,
regis.RetailerCode as RTR_CD,
regis.RetailerName as RTR_NM,
regis.RetailerUser as RTR_USER_NM,
regis.MobileIdSn as MOBL_SRL_NUM,
regis.CustomerId as CUST_ID,
regis.RegisteredBy as ACTION_BY,
'${DATE_DATE}'::DATE AS BUSINESS_DATE
from DTPVTO.DWO_MDID_REGISTRATIONS as regis
Left join DTPVTA.SBSCRPN_LOGIC  as logic
on regis.MobileNo = logic.MSISDN
Left join dtpvtb.DWR_CCB_CS_CONS_PROF as C
on logic.CURR_SBSCRPN_ID  = C.SBSCRPN_ID
where regis.RegisteredDatetime between logic.SBSCRPN_START_DT and logic.SBSCRPN_END_DT
and regis.file_date = '${DATE_DATE}'::DATE
LIMIT 1 Over(PARTITION BY C.SBSCRPN_ID,substr(regis.RegisteredDatetime::VARCHAR,12,8)::VARCHAR ORDER BY C.SEQN,regis.CustomerId DESC);
--group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19;


insert into ${DB_STAGE}.${RTG_TABLE_NAME}
select substr(termi.TerminatedDatetime::VARCHAR,1,10)::DATE as TRNS_DATE,
substr(termi.TerminatedDatetime::VARCHAR,12,8)::VARCHAR as TRNS_DTTM ,
'Un-Registration' as TRNS_TYPE,
termi.MobileNo as MSISDN,
logic.ACCT_ID,
logic.SUBR_ID,
logic.CURR_SBSCRPN_ID  as SBSCRPN_ID,
logic.SUBR_TYPE_NM as SIM_TYPE,
NULL as CONSENT_FLG,
termi.DocNo4Digit as DOC_ID_4DGT,
termi.DocType as DOC_TYPE,
termi.DocCountry as CNTRY_OFF_ISSUER,
termi.TerminatedBy as REG_UNREG_CHNL,
termi.RetailerCode as RTR_CD,
termi.RetailerName as RTR_NM,
termi.RetailerUser as RTR_USER_NM,
termi.MobileIdSn as MOBL_SRL_NUM,
termi.CustomerId as CUST_ID,
termi.TerminatedBy as ACTION_BY,
'${DATE_DATE}'::DATE AS BUSINESS_DATE
from DTPVTO.DWO_MDID_TERMINATIONS as termi
Left join DTPVTA.SBSCRPN_LOGIC  as logic
on termi.MobileNo = logic.MSISDN
Left join dtpvtb.DWR_CCB_CS_CONS_PROF as C
on logic.CURR_SBSCRPN_ID  = C.SBSCRPN_ID
where termi.TerminatedDatetime between logic.SBSCRPN_START_DT and logic.SBSCRPN_END_DT
and termi.file_date = '${DATE_DATE}'::DATE
;
--group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19;
--where  termi.TerminatedDatetime between logic.SBSCRPN_START_DT and '${DATE_DATE} 00:00:00'::timestamp
--where termi.TerminatedDatetime between logic.SBSCRPN_START_DT and logic.SBSCRPN_END_DT
;
