/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_DAIL_MDID_USG_001.sql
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
 --Insert => DAIL_MDID_USG
----------------------------------------------------------------*/

Insert into ${DB_STAGE}.${RTG_TABLE_NAME}
select UsedDateTime as TRNS_DTTM,
Case when TransactionType = 'KYC' then 'QR' Else 'App-To-App' END TRNS_TYPE,
MOBILENO as MSISDN,
MobileIDSn as MSISDN_SRL_NUM,
CustomerId as CUSTOMER_ID,
ConsentGUID as CONSENT_GUID,
ConsentDatetime as CONSENT_DTTM,
ExpiryDateTime as EXPIRE_DTTM,
Requestor as REQUESTER_NM,
'${DATE_DATE}'::DATE AS BUSINESS_DATE
from DTPVTO.DWO_MDID_USAGES
where FILE_DATE = '${DATE_DATE}'::DATE ;
