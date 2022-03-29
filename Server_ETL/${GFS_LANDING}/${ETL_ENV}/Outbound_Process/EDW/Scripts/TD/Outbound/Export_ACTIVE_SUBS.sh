#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_ACTIVE_SUBS.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: MNTHLY_ACTIVE_SUBS_YYYYMM.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

TOTAL_ROWS=0

#PROGNAME=`basename $0`

Usage()
{
        echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]"
}

if [ $# -ge 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
        SplitRows=$7
else
        Usage
        return 9
fi

PathName=$(dirname "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


Output_path="/gfs_landing1/OUTPUT/USERDATA/SALEPREF"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`


#### EXPORT file register_yyyymmdd.txt #### 
FileName="MNTHLY_ACTIVE_SUBS_${BD_YEAR}${BD_MNTH}$.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}MNTHLY_ACTIVE_SUBS_${BD_YEAR}${BD_MNTH}.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----MONTH--
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_EOM ON COMMIT PRESERVE ROWS AS 
(

SELECT
CAST(TO_CHAR(ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-2),'YYYYMM') AS INT) AS M2 ---201906
,CAST(TO_CHAR(ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-1), 'YYYYMM') AS INT) AS M1 ---201905

)SEGMENTED BY HASH(M1)ALL NODES;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--ACTIVE TELENOR BY ZONE, PROVINCE, AMPHUR
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE ALL_ACTV_TELENOR ON COMMIT PRESERVE ROWS AS 
(

SELECT
  DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.MNTH_ID,
  COALESCE(DIM_ACCT_TYPE_MNTH.ACCT_TYPE_NM, 'N/A') AS ACCT_TYPE_NM,
  CASE WHEN ( DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.ACCT_CLASS_CD ) = 'C' THEN 'Corporate'
              WHEN ( DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.ACCT_CLASS_CD ) = 'I' THEN 'Individual'
              WHEN ( DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.ACCT_CLASS_CD ) = 'S' THEN 'SME'
              END AS ACCT_CLASS_NM,
 ( CASE WHEN CAST(TRIM(DTPVTA.SNP_MNTH_SUBR_LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN L4W_CLSTR_MAST_MNTH.ZONE_EN
               WHEN DTPVTA.SNP_MNTH_SUBR_LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN SWON_CLSTR_MAST_MNTH.ZONE_EN
               WHEN COALESCE(DTPVTA.SNP_MNTH_SUBR_LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN SIM_CLSTR_MAST_MNTH.ZONE_EN
               ELSE L4W_CLSTR_MAST_MNTH.ZONE_EN END ) AS ZONE_EN,
 ( CASE WHEN CAST(TRIM(DTPVTA.SNP_MNTH_SUBR_LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN L4W_CLSTR_MAST_MNTH.PROVINCE_EN
              WHEN DTPVTA.SNP_MNTH_SUBR_LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN SWON_CLSTR_MAST_MNTH.PROVINCE_EN
              WHEN COALESCE(DTPVTA.SNP_MNTH_SUBR_LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN SIM_CLSTR_MAST_MNTH.PROVINCE_EN
              ELSE L4W_CLSTR_MAST_MNTH.PROVINCE_EN END ) AS PROVINCE_EN,
( CASE WHEN CAST(TRIM(DTPVTA.SNP_MNTH_SUBR_LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN L4W_CLSTR_MAST_MNTH.AMPHUR_EN
              WHEN DTPVTA.SNP_MNTH_SUBR_LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN SWON_CLSTR_MAST_MNTH.AMPHUR_EN
              WHEN COALESCE(DTPVTA.SNP_MNTH_SUBR_LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN SIM_CLSTR_MAST_MNTH.AMPHUR_EN
              ELSE L4W_CLSTR_MAST_MNTH.AMPHUR_EN END ) AS AMPHUR_EN,
( CASE WHEN CAST(TRIM(DTPVTA.SNP_MNTH_SUBR_LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN L4W_CLSTR_MAST_MNTH.TUMBON_EN
              WHEN DTPVTA.SNP_MNTH_SUBR_LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN SWON_CLSTR_MAST_MNTH.TUMBON_EN
              WHEN COALESCE(DTPVTA.SNP_MNTH_SUBR_LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN SIM_CLSTR_MAST_MNTH.TUMBON_EN
              ELSE L4W_CLSTR_MAST_MNTH.AMPHUR_EN END ) AS TUMBON_EN,
 COUNT(DISTINCT CASE WHEN DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.ACTV_TELENOR_FLG = 'Y' THEN DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.SUBR_ID END) AS ACTV_TELENOR

FROM DTPVTA.DIM_ACCT_TYPE AS DIM_ACCT_TYPE_MNTH 
LEFT JOIN DTPVTA.SNP_MNTH_SUBR_PROFL_UNV 
ON DIM_ACCT_TYPE_MNTH.ACCT_TYPE_CD=DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.ACCT_TYPE_CD,
  DTPVTA.CLSTR_MAST_POPP  L4W_CLSTR_MAST_MNTH 
  
RIGHT JOIN DTPVTA.SNP_MNTH_SUBR_LOCN
ON DTPVTA.SNP_MNTH_SUBR_LOCN.ACCT_TYPE_CD=L4W_CLSTR_MAST_MNTH.ACCT_TYPE_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.L4W_TMBN_CD=L4W_CLSTR_MAST_MNTH.TUMBON_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.L4W_AMPHUR_CD=L4W_CLSTR_MAST_MNTH.AMPHUR_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.L4W_PROVNC_CD=L4W_CLSTR_MAST_MNTH.PROVINCE_CD

LEFT JOIN DTPVTA.CLSTR_MAST_POPP AS SIM_CLSTR_MAST_MNTH 
ON DTPVTA.SNP_MNTH_SUBR_LOCN.ACCT_TYPE_CD=SIM_CLSTR_MAST_MNTH.ACCT_TYPE_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.SIM_TMBN_CD=SIM_CLSTR_MAST_MNTH.TUMBON_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.SIM_AMPHUR_CD=SIM_CLSTR_MAST_MNTH.AMPHUR_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.SIM_PROVNC_CD=SIM_CLSTR_MAST_MNTH.PROVINCE_CD

LEFT JOIN DTPVTA.CLSTR_MAST_POPP AS SWON_CLSTR_MAST_MNTH 
ON DTPVTA.SNP_MNTH_SUBR_LOCN.ACCT_TYPE_CD=SWON_CLSTR_MAST_MNTH.ACCT_TYPE_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.SWON_TMBN_CD=SWON_CLSTR_MAST_MNTH.TUMBON_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.SWON_AMPHUR_CD=SWON_CLSTR_MAST_MNTH.AMPHUR_CD 
and DTPVTA.SNP_MNTH_SUBR_LOCN.SWON_PROVNC_CD=SWON_CLSTR_MAST_MNTH.PROVINCE_CD

WHERE
  ( DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.SUBR_ID=DTPVTA.SNP_MNTH_SUBR_LOCN.SUBR_ID  AND DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.MNTH_ID=DTPVTA.SNP_MNTH_SUBR_LOCN.MNTH_ID  )
  AND  
  ( DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.MNTH_ID  BETWEEN (SELECT M2 FROM TEMP_EOM)  AND (SELECT M1 FROM TEMP_EOM)
   AND
   ( DTPVTA.SNP_MNTH_SUBR_PROFL_UNV.SUBR_PROFL_TYPE = 'EOM'  )
  )
  
GROUP BY  1,2,3,4,5,6,7

)SEGMENTED BY HASH(MNTH_ID,ACCT_TYPE_NM,ACCT_CLASS_NM,ZONE_EN,PROVINCE_EN,AMPHUR_EN)ALL NODES;



DROP TABLE IF EXISTS  ${STGDB}.ALL_ACTV_TELENOR;

CREATE TABLE ${STGDB}.ALL_ACTV_TELENOR AS SELECT *  FROM ALL_ACTV_TELENOR;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT  'MNTH_ID'
,'ACCT_TYPE_NM'
,'ACCT_CLASS_NM'
,'ZONE_EN'
,'PROVINCE_EN'
,'AMPHUR_EN'
,'TUMBON_EN'
,'ACTV_TELENOR'

;

--Data
--- EXPORT ---
SELECT MNTH_ID
,ACCT_TYPE_NM
,ACCT_CLASS_NM
,ZONE_EN
,PROVINCE_EN
,AMPHUR_EN
,TUMBON_EN
,ACTV_TELENOR

 
 FROM ${STGDB}.ALL_ACTV_TELENOR 
;


"`

rm -f ${FullFileName}

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"


RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
#TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
#iecho "RETURN CODE = ${RETURN_CODE}"
#iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

if [ ${RETURN_CODE} -ne 0 ]
then
	 iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
	 iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
	 return 9;
 fi


if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi
