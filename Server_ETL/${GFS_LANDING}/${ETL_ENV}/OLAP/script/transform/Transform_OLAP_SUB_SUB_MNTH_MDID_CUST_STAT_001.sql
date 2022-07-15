/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_MNTH_MDID_CUST_STAT_001.sql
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
 --Insert => MNTH_MDID_CUST_STAT
----------------------------------------------------------------*/


insert into ${DB_STAGE}.${RTG_TABLE_NAME}
select '${MONTH_ID}' AS MNTH_ID,
sum(case when CUST_STAT = 'Active' then '1' else '0' end ) as NO_ACTV_SUBR,
sum(case when CUST_STAT = 'Suspended' then '1' else '0' end ) as NO_SUSP_SUBR,
sum(case when CUST_STAT = 'Terminated' then '1' else '0' end ) as NO_TERM_SUBR,
'${DATE_DATE}'::DATE AS BUSINESS_DATE
from  DTPVTA.MDID_CUST_PROFL
where  FILE_DATE::DATE between '${MONTH_FDATE}' and  '${DATE_DATE}'::DATE
;