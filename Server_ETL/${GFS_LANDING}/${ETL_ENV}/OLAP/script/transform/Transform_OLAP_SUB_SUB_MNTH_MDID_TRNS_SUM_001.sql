/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_MNTH_MDID_TRNS_SUM_001.sql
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
 --Insert => MNTH_MDID_TRNS_SUM
----------------------------------------------------------------*/

Insert into ${DB_STAGE}.${RTG_TABLE_NAME}
select '${MONTH_ID}' as MNTH_ID,
sum(case when TRNS_TYPE = 'Registration' then '1' else '0' end ) as NO_TRNS_REG,
sum(case when TRNS_TYPE = 'Un-Registration' then '1' else '0' end )  as NO_TRNS_UNREG,
'${DATE_DATE}'::DATE AS BUSINESS_DATE
from  DTPVTA.DAIL_MDID_TRNS
where  TRNS_DATE between '${MONTH_FDATE}' and  '${DATE_DATE}'::DATE ;
