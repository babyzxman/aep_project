/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_CBS_OCS_LOAN_HIST_001.sql 
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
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
#  1.0       NARUEBEJ H.            29-09-2020      Initial Version
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	MAINPRODUCTKEY,
	OFFERKEY,
	LOANTYPE,
	LOANAMOUNT,
	COMP_CD,
	APPLYTIME,
	EXPIRETIME,
    	FILE_DATE,
    	FILE_NAME,
    	RCRD_STRT_DT
)
SELECT
	MAINPRODUCTKEY,
        coalesce(OFFERKEY,0) as OFFERKEY,
        LOANTYPE,
        LOANAMOUNT,
        COMP_CD,
        APPLYTIME,
        EXPIRETIME,
	FILE_DATE,
	FILE_NAME,
	'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_CBS_OCS_LOAN
WHERE FILE_DATE = DATE'${NEXT_DATE_DATE}';


