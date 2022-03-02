#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_GA_REFILL_ACC_GA_D.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: GA&Refill_by_Account_Pum_Bteq_GA.txt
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
FileName="GA&Refill_by_Account_Pum_Bteq_GA.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}GA&Refill_by_Account_Pum_Bteq_GA.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
CREATE LOCAL TEMPORARY TABLE TEMP_DATE ON COMMIT PRESERVE ROWS AS 
(
SELECT 
ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-1) AS A,
CURRENT_DATE -1 AS B
)SEGMENTED BY HASH(A)ALL NODES;

CREATE LOCAL TEMPORARY TABLE PTAB_GA  ON COMMIT PRESERVE ROWS AS (
SELECT
   CAST(TO_CHAR(A.DAY_ID , 'YYYYMM') AS INT) AS MNTH_ID
  ,A.DAY_ID
  ,F.ZONE_EN
  ,F.CLSTR_NM  
  ,CASE WHEN A.DAY_ID>='2016-06-01' THEN( 
     CASE WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'FOFO'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' THEN 'dtac Hall'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac express' THEN 'dtac Express'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
          WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
     ELSE 'Other'   
    END )
  ELSE ( CASE WHEN RTR_INFO.PRTNR_CHNL_SUB_TYPE IN ('Service Hall', 'dtac Center','Modern Trade', 'Telesales') THEN RTR_INFO.PRTNR_CHNL_SUB_TYPE
              WHEN  RTR_INFO.PRTNR_CHNL_SUB_TYPE = 'Key Account' THEN
                    CASE WHEN RTR_INFO.RTR_TYPE = 'Dtac Center' THEN 'dtac Center' ELSE RTR_INFO.PRTNR_CHNL_SUB_TYPE END 
         ELSE (CASE WHEN RTR_INFO.PRTNR_CHNL_SUB_TYPE = 'Van' THEN 'Direct Sales'
                     WHEN RTR_INFO.PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
					 WHEN RTR_INFO.PRTNR_CHNL_SUB_TYPE IN ( 'Whole Sales' , 'Alternative') THEN 'Whole Sales'
                     WHEN RTR_INFO.PRTNR_CHNL_SUB_TYPE = 'Area Distribution' THEN 'Retail Sales'
                     WHEN  A.CHNL = 'Corp/SME' THEN 'Corp/SME'
                ELSE 'Other'
                END )
         END)
  END AS DIST_CHNL
  ,DTR_INFO.PRTNR_CHNL_TYPE
  ,DTR_INFO.PRTNR_CHNL_SUB_TYPE 
  ,DTR_INFO.PRTNR_COMP_NM 
  ,DTR_INFO.PRTNR_CD 
  ,DTR_INFO.PRTNR_NM
  ,RTR_INFO.PRTNR_CD AS RTR_CD
  ,RTR_INFO.PRTNR_NM AS RTR_NM
  ,E.SIM_SPCL_TYPE_CD
  ,E.SIM_SPCL_TYPE_NM
  ,DTR_INFO.DTR_CLASS  
  ,COUNT(DISTINCT A.SUBR_ID) AS PP_GA
FROM  ${DB_AGG}.CLSTR_DAIL_NET_ADD AS A
LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_HRCY AS B
ON B.PRTNR_ID = A.RTR_ID
LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS DTR_INFO 
ON DTR_INFO.PRTNR_ID = B.DTR_ID 
LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS RTR_INFO 
ON RTR_INFO.PRTNR_ID = B.RTR_ID
LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS C
ON A.RTR_ID = C.PRTNR_ID  
LEFT JOIN ${DB_AGG}.DIM_SUBR_PROFL AS D
ON  A.SUBR_ID = D.SUBR_ID 
LEFT JOIN ${DB_AGG}.DIM_SIM_SPCL_TYPE AS E
ON  D.SIM_SPCL_TYPE_CD = E.SIM_SPCL_TYPE_CD
LEFT JOIN ${DB_AGG}.CLSTR_MAST_POPP AS F
ON A.AMPHUR_CD= F.AMPHUR_CD
AND A.TMBN_CD= F.TUMBON_CD
AND A.PROVNC_CD= F.PROVINCE_CD 
AND A.ACCT_TYPE_CD= F.ACCT_TYPE_CD
WHERE A.DAY_ID BETWEEN (SELECT A FROM TEMP_DATE) AND (SELECT B FROM TEMP_DATE)
AND A.ACCT_TYPE_CD = 0
AND (A.ACTVN > 0 OR A.PORT_IN > 0)
GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
)SEGMENTED BY HASH(DAY_ID)ALL NODES;

CREATE LOCAL TEMPORARY TABLE TEMP_GA_2  ON COMMIT PRESERVE ROWS AS 
(
SELECT A.DAY_ID	
	,A.MNTH_ID	
	,A.ZONE_EN	
	,A.CLSTR_NM	
	,CASE WHEN A.DIST_CHNL = 'Other' THEN 'Others' ELSE A.DIST_CHNL END AS DIST_CHNL
	,A.PRTNR_CHNL_TYPE	
	,A.PRTNR_CHNL_SUB_TYPE	
	,A.PRTNR_COMP_NM	
	,A.PRTNR_CD	
	,A.PRTNR_NM	
    ,CAST(TO_CHAR(A.DAY_ID , 'DD') AS INT) AS DAY_NO
	,CASE 
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) IN ('B95', 'D25') THEN 'Family_SIM'
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) IN ('B95', 'D25','D69','D79','E21') THEN 'Gift_SIM'
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) IN ('D31', 'D35','E28','E29','E30','E31','E47','E48','E49','E50','E51') THEN 'GOINTER_SIM'
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) IN ('D01','D02','D03','D06','D34','B83','D64','D94','E02') THEN 'Device Bundled SIM'
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) = 'D08' THEN 'Device bundled at Vivo'
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) IN ('D38','E21','D74') THEN 'Device bundled at Wiko'
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) IN ('D28','D68','D26','D76','E06','F09') THEN 'Finland'
				 WHEN UPPER(TRIM(A.SIM_SPCL_TYPE_CD)) IN ('D77','D78') THEN 'GoldenDog'
				 WHEN UPPER(trim(A.SIM_SPCL_TYPE_CD)) = 'D33' THEN 'Somjade'
				 WHEN  A.PRTNR_NM LIKE 'NetArsa%' THEN 'NetArsa'
				 WHEN  A.PRTNR_NM LIKE 'Prepaid Special Project%' THEN 'Prepaid Special Project'
				 WHEN UPPER(A.SIM_SPCL_TYPE_NM) LIKE '%TOUR%' OR UPPER(A.SIM_SPCL_TYPE_NM) LIKE '%FOREIGN%' THEN 'Tourist SIM'
				 WHEN (A.PRTNR_CHNL_TYPE LIKE 'Partner Channel%' 
				 AND A.PRTNR_CHNL_SUB_TYPE LIKE 'Alternative%' 
				 AND A.DTR_CLASS LIKE 'Direct Sales Partner%')  THEN 'DSP'
				 ELSE 'Others' END AS Project
		,SUM(A.PP_GA) AS GA
	FROM PTAB_GA AS A
	GROUP BY 1,2,3,4,5,6,7,8,9,10,12
)SEGMENTED BY HASH(PRTNR_CD)ALL NODES;


DROP TABLE IF EXISTS ${STGDB}.REFILL_ACC_GA ;

CREATE TABLE ${STGDB}.REFILL_ACC_GA AS 
SELECT MNTH_ID
,DAY_ID
,DIST_CHNL
,PRTNR_CD
,PRTNR_NM
,COALESCE(TRIM(DIST_CHNL), NULL)||COALESCE(TRIM(PRTNR_NM), NULL) AS KEY_NM
,SUM(PP_GA) AS PP_GA
FROM PTAB_GA
GROUP BY 1,2,3,4,5,6
;

DROP TABLE IF EXISTS ${STGDB}.REFILL_ACC_GA_SUMMMARY ;

CREATE TABLE ${STGDB}.REFILL_ACC_GA_SUMMMARY AS 
SELECT A.DAY_ID	
,A.MNTH_ID	
,A.ZONE_EN	
,A.CLSTR_NM	
,A.DIST_CHNL
,A.PRTNR_CHNL_TYPE	
,A.PRTNR_CHNL_SUB_TYPE	
,A.PRTNR_COMP_NM	
,A.PRTNR_CD	
,A.PRTNR_NM	
,A.GA
,A.DAY_NO
,A.PROJECT
FROM TEMP_GA_2 AS A
;
	
	
DROP TABLE IF EXISTS ${STGDB}.REFILL_ACC_GA_MODERNTRADE ;

CREATE TABLE ${STGDB}.REFILL_ACC_GA_MODERNTRADE AS 
SELECT
A.DAY_ID	
,A.MNTH_ID	
,A.ZONE_EN	
,A.CLSTR_NM	
,CASE WHEN A.DIST_CHNL = 'Other' THEN 'Others' ELSE A.DIST_CHNL END AS DIST_CHNL
,A.PRTNR_CHNL_TYPE	
,A.PRTNR_CHNL_SUB_TYPE	
,A.PRTNR_COMP_NM	
,A.PRTNR_CD	
,A.PRTNR_NM	
,A.RTR_CD	
,A.RTR_NM	
,TRIM(A.SIM_SPCL_TYPE_CD) AS SPCL_TYPE_CD	
,A.SIM_SPCL_TYPE_NM	
,A.DTR_CLASS	
,SUM(A.PP_GA) as GA	
,CASE WHEN A.SIM_SPCL_TYPE_CD IN ('B95', 'D25','D69','D79','E21') THEN 'GIFT SIM' 
   WHEN A.SIM_SPCL_TYPE_CD IN ('D64','D94','E02','D38','E21','D74') THEN 'Device Bundled SIM' ELSE 
   (CASE WHEN UPPER(A.SIM_SPCL_TYPE_NM) LIKE '%MASS%' THEN 'MASS SIM'
   WHEN UPPER(A.SIM_SPCL_TYPE_NM) LIKE '%MM%' THEN 'MIGRANT SIM'
   WHEN UPPER(A.SIM_SPCL_TYPE_NM) LIKE '%CM%' THEN 'MIGRANT SIM'
   WHEN UPPER(A.SIM_SPCL_TYPE_NM) LIKE '%TOUR%' THEN 'TOURIST SIM'
   ELSE 'OTHERS' END)
END AS SIM_SEGEMNT
,EXTRACT (DAY FROM A.DAY_ID) AS DAY_NO
FROM PTAB_GA AS A
WHERE DIST_CHNL = 'Modern Trade'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

--XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
--##File1 - GA
--XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
--Header
SELECT 'MNTH_ID|DAY_ID|DIST_CHNL|PRTNR_CD|PRTNR_NM|KEY_NM|PP_GA' AS '' ;

--Data
SELECT CAST(MNTH_ID AS VARCHAR(6))
|| '|' || COALESCE(TO_CHAR(DAY_ID , 'YYYY-MM-DD' ) , '')
|| '|' || COALESCE(DIST_CHNL  , '')
|| '|' || COALESCE(PRTNR_CD  , '')
|| '|' || COALESCE(PRTNR_NM  , '')
|| '|' || COALESCE(KEY_NM  , '')
|| '|' || COALESCE(CAST(PP_GA  AS VARCHAR(50)), '') AS ''
FROM (
SELECT MNTH_ID
,DAY_ID
,DIST_CHNL
,PRTNR_CD
,PRTNR_NM
,KEY_NM
,PP_GA
FROM ${STGDB}.REFILL_ACC_GA
) TMPEXP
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
