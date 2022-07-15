/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_MNTH_MDID_CONSENT_001.sql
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
 --Insert => MNTH_MDID_CONSENT
----------------------------------------------------------------*/

insert into ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT   '${MONTH_ID}' AS MNTH_ID
           , COUNT(DISTINCT A.ID_NUMB) AS NO_UNIQUE_ID
 , COUNT( A.SBSCRPN_ID) AS NO_SUBR_UPD 
 , SUM(CASE WHEN SL.SUBR_TYPE_NM = 'PREPAID' THEN '1' ELSE '0' END) AS NO_PP_SUBR
 , SUM(CASE WHEN SL.SUBR_TYPE_NM = 'POSTPAID' THEN '1' ELSE '0' END) AS NO_PO_SUBR
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM (select  prfl.ID_NUMB,prfl.sbscrpn_id,prfl.LAST_CHNG_DTTM,prfl.REGS_TYPE,prfl.CONS_FLAG  
	FROM DTPVTB.DWR_CCB_CS_CONS_PROF prfl
	inner JOIN DTPVTB.DWR_CCB_CS_CONS_BATCH btch
	ON prfl.SEQN  = btch.refn_seqn
	LIMIT 1 Over(PARTITION BY btch.refn_seqn ORDER BY btch.SEQN DESC)) as A
inner JOIN DTPVTA.SBSCRPN_LOGIC AS SL
ON A.sbscrpn_id  = SL.CURR_SBSCRPN_ID
WHERE A.LAST_CHNG_DTTM::DATE between '${MONTH_FDATE}' and  '${DATE_DATE}'::DATE
and A.LAST_CHNG_DTTM between SL.SBSCRPN_START_DT and SL.SBSCRPN_END_DT
AND  A.REGS_TYPE= '01' --MDID
AND  A.CONS_FLAG = 'Y';
