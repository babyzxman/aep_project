/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_MDID_CUSTOMER_001.sql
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
 --Insert => DWR_MDID_CUSTOMER
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(ID,
 MobileNo,
 MobileIdSn,
 CURR_SBSCRPN_ID,
 IAL,
 DocType,
 DocCountry,
 DocNo4Digit,
 SimRegisteredDateTime,
 Status,
 TerminatedReason,
 SuspendedReason,
 RetailerCode,
 RetailerName,
 RetailerUser,
 AuditStatus,
 AuditDateTime,
 AuditDesc,
 CreatedDateTime,
 CreatedBy,
 UpdatedDateTime,
 UpdatedBy,
 FILE_NAME,
FILE_DATE,
BUSINESS_DATE
)
select 
A.ID as ID,
 A.MobileNo as MobileNo,
 A.MobileIdSn as MobileIdSn,
 B.skey_sub_id as CURR_SBSCRPN_ID,
 A.IAL as IAL,
 A.DocType as DocType,
 A.DocCountry as DocCountry,
 A.DocNo4Digit as DocNo4Digit,
 A.SimRegisteredDateTime as SimRegisteredDateTime,
 A.Status as Status,
 A.TerminatedReason as TerminatedReason,
 A.SuspendedReason  as SuspendedReason,
 A.RetailerCode as RetailerCode,
 A.RetailerName as RetailerName,
 A.RetailerUser as RetailerUser,
 A.AuditStatus as AuditStatus ,
 A.AuditDateTime as AuditDateTime,
 A.AuditDesc as AuditDesc,
 A.CreatedDateTime as CreatedDateTime,
 A.CreatedBy as CreatedBy ,
 A.UpdatedDateTime as UpdatedDateTime,
 A.UpdatedBy as UpdatedBy,
 A.FILE_NAME as FILE_NAME,
A.FILE_DATE as FILE_DATE ,
'${DATE_DATE}'::DATE AS BUSINESS_DATE
from DTPVTO.dwo_mdid_customer as A
inner join dtpvto.dwl_primary_msisdn_lkp as B 
on A.MobileNo = B.msisdn_encr
where B.end_date = '9999-12-31 23:59:59'
and A.file_date = '${DATE_DATE}'::DATE