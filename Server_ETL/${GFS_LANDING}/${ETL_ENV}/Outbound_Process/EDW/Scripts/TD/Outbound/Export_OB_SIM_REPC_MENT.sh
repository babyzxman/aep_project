#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_OB_SIM_REPC_MENT.sh
# AUTHOR			: Wasan P.
# CREATED DATE		: 2016-02-09
# USAGE			: Export_OB_SIM_REPC_MENT.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]
#-------------------------------------------------------------------------------------------------
# 2016-02-09    - Wasan P.   : Initial by Q96470 Port dtac to DTN & SIM Replacement
#  2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
#  2020-12-22     : Suebsakul A. Change Schema Database migrate to Vertica
#  2021-01-08     : Suebsakul A. Change Schema Database migrate to Vertica
#  2023-02-27     : Kanokwan R. Add step file control and send via mail 
#  2023-08-17     : Watcharin Ko. Change email 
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


Output_path="/gfs_landing1/OUTPUT/OUTBOUND/SIM_Replacement"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`


#### EXPORT file register_yyyymmdd.txt #### 
FileName="SIMReplacement_${BD_YEAR}${BD_MNTH}${BD_DAY}.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}SIM_Replacement_${BD_YEAR}${BD_MNTH}${BD_DAY}.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
CREATE LOCAL TEMP TABLE VOL_OB_DAIL_SIM_REPLACE ON COMMIT PRESERVE ROWS  AS (
	SELECT  COMP_NM
			,SUBR_NUMB
			,CUST_NUMB
			,PROD_NM
			,ACCT_CLASS_NM
			,SBSCRPN_STAT_TYPE_CD
			,AOU
			,SWON_REGION_NM
			,SWON_LOCN
			,SWON_BY_NM
			,ZONE_EN
			,SITE_ID
			,REGION_EN
			,PROVINCE_EN
			,AMPHUR_EN
			,TUMBON_EN
			,PCN_CODE
			,SITE_NAME_TH
			,SITE_NAME_EN
			,LATITUDE	
			,LONGITUDE
			,OLD_CARD_NUMB
			,OLD_CARD_STYL_NM
			,NEW_CARD_NUMB
			,NEW_CARD_STYL_NM
			,RSN_CD
			,RSN_DESC

			,CHNG_SIM_BY
			,CHNG_SIM_CHNL
			,CHNG_SIM_LOCN
			,SWON_DT
			,CHNG_SIM_DT
			,SITE_4G
			,DVC_4G_2100_CAPABLE
			,DVC_GRP
			,DVC_BRAND
			,DVC_MODEL
	FROM (
		SELECT 
			CASE WHEN SR.COMP_CD = '10' THEN 'DTAC' ELSE 'DTN' END COMP_NM
			,SR.SUBR_NUMB
			,SR.CUST_NUMB

			--,CASE WHEN ACI.ACCT_TYPE_CD = '0' THEN 'Prepaid' ELSE 'Postpaid' END AS PROD_NM
			,A.PROD_NM

			--,AC.ACCT_CLASS_NM
			,A.ACCT_CLASS_NM
			
			--,SSH.SBSCRPN_STAT_TYPE_CD
			,A.ACCT_STAT_CD AS SBSCRPN_STAT_TYPE_CD

			,SL.AOU
			,DIM.SWON_REGION_NM
			,DIM.SWON_LOCN
			,DIM.SWON_BY_NM
			,DCM.ZONE_EN
			,MCS.SITE_ID
			,MCS.REGION_EN
			,MCS.PROVINCE_EN
			,MCS.AMPHUR_EN
			,MCS.TUMBON_EN
			,MCS.PCN_CODE
			,MCS.SITE_NAME_TH
			,MCS.SITE_NAME_EN
			,MCS.LATITUDE	
			,MCS.LONGITUDE
			,SR.OLD_CARD_NUMB
			,SR.OLD_CARD_STYL_NM
			,SR.NEW_CARD_NUMB
			,SR.NEW_CARD_STYL_NM
			,SR.RSN_CD
			--,SR.RSN_DESC

			-- G-Able Migrate to Vetica
			-- 2021-01-11
			-- ,SUBSTR(RSN_DESC,  INDEX(RSN_DESC, '(')+1 , (LENGTH(SUBSTR(RSN_DESC, INDEX(RSN_DESC, '(')+1))-1) ) AS RSN_DESC
			,SUBSTR(RSN_DESC,  INSTR(RSN_DESC, '(')+1 , (LENGTH(SUBSTR(RSN_DESC, INSTR(RSN_DESC, '(')+1))-1) ) AS RSN_DESC

			,SR.CHNG_SIM_BY
			,SR.CHNG_SIM_CHNL
			,SR.CHNG_SIM_LOCN
			--,SR.SWON_DT
			--,CAST(SR.RPL_DT AS DATE) AS CHNG_SIM_DT
			,COALESCE(CAST(CAST(TO_CHAR(SR.SWON_DT , 'DD/MM/YYYY') AS CHAR(10))||' '||CAST(TO_CHAR(CAST(SR.SWON_DT AS TIME ), 'HH:MI:SS') AS CHAR(8)) AS VARCHAR(255)),'') AS SWON_DT
			,COALESCE(CAST(CAST(TO_CHAR(SR.RPL_DT , 'DD/MM/YYYY') AS CHAR(10))||' '||CAST(TO_CHAR(CAST(SR.RPL_DT AS TIME ), 'HH:MI:SS') AS CHAR(8)) AS VARCHAR(255)),'') AS CHNG_SIM_DT
			,CASE WHEN SUBSTR(MCS.PCN_CODE,1,3) = 'L21' THEN 'Y' ELSE 'N' END AS SITE_4G
			,DVC.DVC_4G_2100_CAPABLE
			,DVC.DVC_GRP
			,DVC.DVC_BRAND
			,'\"' || TRIM(COALESCE(DVC.DVC_MODEL,'')) || '\"' AS DVC_MODEL
			,ROW_NUMBER() OVER(PARTITION BY CAST(SR.RPL_DT AS DATE), SR.CUST_NUMB, SR.SUBR_NUMB ORDER BY SR.RPL_DT DESC, SR.LOCN_CD DESC) AS ROW_NUMB
		FROM
			${TGTVDB}.OB_DAIL_SIM_REPLACE AS SR
			--------------- Status ----------------
			-- G-Able Migrate to Vetica
			-- 2021-01-08				
			-- INNER JOIN ${TXVDB}.ACCT AS A
			INNER JOIN (
				           select ACCT_ID,ACCT_CLASS_NM, ACCT_STAT_CD, 'Postpaid' AS PROD_NM, 1 ACCT_TYPE_CD from ${TXVDB}.SNP_ACCOUNT_POP where DAY_ID = '${BUSINESSDATE}'
						   union
						   select ACCT_ID,ACCT_CLASS_NM, ACCT_STAT_CD, 'Prepaid'  AS PROD_NM, 0 ACCT_TYPE_CD from ${TXVDB}.SNP_ACCOUNT_PRP where DAY_ID = '${BUSINESSDATE}'
			           ) AS A
		    	ON SR.CUST_NUMB = A.ACCT_ID
				
			-- G-Able Migrate to Vetica
			-- 2020-12-22						
			-- LEFT JOIN ${TXVDB}.ACCT_CLASS_HIST AS ACH
			LEFT JOIN ${DB_BASE}.DWR_ACCT_CLASS_HIST AS ACH

		    	ON SR.CUST_NUMB = ACH.ACCT_ID 

				-- G-Able Migrate to Vetica
				-- 2020-12-22					
		    	-- AND SR.RPL_DT BETWEEN ACH.REC_START_DT AND ACH.REC_END_DT
				AND SR.RPL_DT BETWEEN ACH.RCRD_STRT_DT AND ACH.RCRD_END_DT

			-- G-Able Migrate to Vetica
			-- 2021-01-11
			-- LEFT JOIN ${DB_AGG}.ACCT_INFO AS ACI
            --     ON ACI.ACCT_ID = ACH.ACCT_ID

			-- LEFT JOIN ${TXVDB}.ACCT_CLASS AS AC
		    	-- ON ACH.ACCT_CLASS_CD = AC.ACCT_CLASS_CD
			-- 	ON AC.ACCT_CLASS_CD = ACI.ACCT_CLASS_CD

			LEFT JOIN (
				SELECT *
				FROM (
					SELECT
						A.SBSCRPN_ID
						,SSH.SBSCRPN_STAT_TYPE_CD
						,ROW_NUMBER() OVER(PARTITION BY A.SBSCRPN_ID ORDER BY SSH.REC_END_DT DESC) AS ROW_NUMB
					FROM
						${TGTVDB}.OB_DAIL_SIM_REPLACE AS A
												
						-- G-Able Migrate to Vetica
						-- 2021-01-11						
                        --INNER JOIN ${TXVDB}.SBSCRPN_STAT_HIST AS SSH						
						-- INNER JOIN ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS SSH
				  		-- 	ON A.SBSCRPN_ID = SSH.SBSCRPN_ID
			  			-- 	AND SSH.SBSCRPN_STAT_CLASS_CD = 0 -- CCB
						-- 	AND A.RPL_DT BETWEEN SSH.REC_START_DT AND SSH.REC_END_DT 
						INNER JOIN ${DB_AGG}.SBSCRPN_INFO AS SSH
				  			ON A.SBSCRPN_ID = SSH.SBSCRPN_ID
			  				-- AND SSH.SBSCRPN_STAT_CLASS_CD = 0 -- CCB
							  --g_able comment test
							-- AND A.RPL_DT BETWEEN SSH.REC_START_DT AND SSH.REC_END_DT 

						-- G-Able Migrate to Vetica
						-- 2021-01-08								
						-- WHERE A.RPL_DT = DATE '${BUSINESSDATE}'
						WHERE A.RPL_DT BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'

						-- QUALIFY ROW_NUMBER() OVER(PARTITION BY A.SBSCRPN_ID ORDER BY SSH.REC_END_DT DESC) = 1 
						) T
						WHERE T.ROW_NUMB =1
			) AS SSH
		    	ON SR.SBSCRPN_ID = SSH.SBSCRPN_ID
			--------------- Aou ----------------
			LEFT JOIN (
					SELECT
						A.SBSCRPN_ID
						,((
							   CASE 
							    WHEN COALESCE(CAST(SL.SBSCRPN_END_DT AS DATE), DATE '9999-12-31') = '9999-12-31' THEN DATE'${BUSINESSDATE}' 
							    ELSE (
							        CASE WHEN COALESCE(CAST(SL.SBSCRPN_END_DT AS DATE), DATE '9999-12-31') > DATE'${BUSINESSDATE}' THEN DATE'${BUSINESSDATE}' ELSE COALESCE(CAST(SL.SBSCRPN_END_DT AS DATE), DATE '9999-12-31')
							       END
							    )
							   END
						) - CAST(SL2.SBSCRPN_START_DT AS DATE) + 1) AS AOU
					FROM
						${TGTVDB}.OB_DAIL_SIM_REPLACE AS A
						-- G-Able Migrate to Vetica
						-- 2020-12-22							
						-- INNER JOIN ${TODSDB}.SBSCRPN_LOGIC AS SL
						INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
				  			ON A.SBSCRPN_ID = SL.CURR_SBSCRPN_ID 
						-- G-Able Migrate to Vetica
						-- 2020-12-22							
						-- INNER JOIN ${TODSDB}.SBSCRPN_LOGIC AS SL2
						INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL2
				  			ON SL.SUBR_ID = SL2.CURR_SBSCRPN_ID
							
						-- G-Able Migrate to Vetica
						-- 2021-01-08								
						-- WHERE A.RPL_DT = DATE '${BUSINESSDATE}'
						WHERE A.RPL_DT BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'						 
			) AS SL
				ON SR.SBSCRPN_ID = SL.SBSCRPN_ID
			--------------- Most Usage Cell Site ----------------
			LEFT JOIN (
				SELECT * 
				FROM (
					SELECT
						BUCW.CURR_SBSCRPN_ID
						,BUCW.CELL_SITE_ID
						,BUCW.WEEK_DT
						,SUM(BUCW.SUM_USG) AS S_USG	 
						,SUM(BUCW.SUM_MOU) AS S_MOU 
						,SUM(BUCW.SUM_DURN) AS S_DURN
						,SUM(BUCW.SUM_VOL) AS S_VOL
						,SUM(BUCW.SUM_REVENUE) AS S_REVENUE 
						--,ROW_NUMBER() OVER( PARTITION BY BUCW.CURR_SBSCRPN_ID ORDER BY BUCW.WEEK_DT DESC, S_USG DESC, S_MOU DESC, S_DURN DESC, S_VOL DESC, S_REVENUE DESC) AS ROW_NUMB
						,ROW_NUMBER() OVER( PARTITION BY BUCW.CURR_SBSCRPN_ID 
						                    ORDER BY BUCW.WEEK_DT DESC, 
						                             SUM(BUCW.SUM_USG) DESC, 
													 SUM(BUCW.SUM_MOU) DESC, 
													 SUM(BUCW.SUM_DURN) DESC, 
													 SUM(BUCW.SUM_VOL) DESC, 
													 SUM(BUCW.SUM_REVENUE) DESC) AS ROW_NUMB
					FROM
						${TGTVDB}.OB_DAIL_SIM_REPLACE AS SR1
						INNER JOIN ${TMPDB}.BS_USG_CSITE_WEEK AS BUCW
							ON BUCW.CURR_SBSCRPN_ID = SR1.SBSCRPN_ID
						INNER JOIN ${TGTVDB}.GEOG_CLDR AS GC
							ON BUCW.WEEK_DT = GC.GREG_DT_DT
					WHERE GC.GREG_WK_ID IN (SELECT DISTINCT GREG_WK_ID FROM ${TGTVDB}.GEOG_CLDR WHERE GREG_DT_DT BETWEEN (DATE '${BUSINESSDATE}' - 37) AND (CAST(DATE '${BUSINESSDATE}' AS DATE) - 7))
					
					-- G-Able Migrate to Vetica
					-- 2021-01-08					
					-- AND SR1.RPL_DT = DATE '${BUSINESSDATE}' 
					AND SR1.RPL_DT BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'

		
					-- QUALIFY ROW_NUMBER() OVER( PARTITION BY BUCW.CURR_SBSCRPN_ID ORDER BY BUCW.WEEK_DT DESC, S_USG DESC, S_MOU DESC, S_DURN DESC, S_VOL DESC, S_REVENUE DESC) = 1
		
					GROUP BY 1,2,3
					) T
					WHERE T.ROW_NUMB = 1
			) AS MOST
				ON SR.SBSCRPN_ID = MOST.CURR_SBSCRPN_ID
			LEFT JOIN ${TGTVDB}.MAST_CELL_SITE AS MCS
				ON MOST.CELL_SITE_ID = MCS.CELL_ID
			LEFT JOIN ${TGTVDB}.ODS_DEF_CLSTR_MAST_POPP AS DCM
			  ON MCS.PROVINCE_CD = DCM.PROVINCE_CD
			  AND MCS.AMPHUR_CD = DCM.AMPHUR_CD
			  AND MCS.TUMBON_CD = DCM.TUMBON_CD
			  -- AND ACI.ACCT_TYPE_CD = DCM.ACCT_TYPE_CD
			  AND A.ACCT_TYPE_CD = DCM.ACCT_TYPE_CD
			  AND MOST.WEEK_DT BETWEEN DCM.REC_START_DT AND DCM.REC_END_DT
			--------------- Switch on Location ----------------	
			LEFT JOIN  (
					SELECT 
						DIM.SBSCRPN_ID
						,DIM.SWON_REGION_NM
						,DIM.SWON_LOCN
						,DIM.SWON_BRNC
						,DIM.IMEI_RNG
						,DIM.SWON_BY_NM
					FROM ${TGTVDB}.OB_DAIL_SIM_REPLACE AS A
					-- G-Able Migrate to Vetica
					-- 2021-01-08			
					-- INNER JOIN ${SRPCDB}.SNP_SBSCRPN_PRP AS DIM
					INNER JOIN ${DB_AGG}.SNP_SBSCRPN_PRP AS DIM
			    			ON A.SBSCRPN_ID = DIM.SBSCRPN_ID
							AND CAST(A.RPL_DT AS DATE) = DIM.DAY_ID
					
					-- G-Able Migrate to Vetica
					-- 2021-01-08								
					-- WHERE A.RPL_DT = DATE '${BUSINESSDATE}'
					WHERE A.RPL_DT BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'

					AND DIM.DAY_ID = DATE '${BUSINESSDATE}'
					
					UNION ALL
					
					SELECT 
						DIM.SBSCRPN_ID
						,DIM.SWON_REGION_NM
						,DIM.SWON_LOCN
						,DIM.SWON_BRNC
						,DIM.IMEI_RNG
						,DIM.SWON_BY_NM
					FROM ${TGTVDB}.OB_DAIL_SIM_REPLACE AS A
					-- G-Able Migrate to Vetica
					-- 2021-01-08						
					-- INNER JOIN ${SRPCDB}.SNP_SBSCRPN_POP AS DIM
					INNER JOIN ${DB_AGG}.SNP_SBSCRPN_POP AS DIM
			    			ON A.SBSCRPN_ID = DIM.SBSCRPN_ID
							AND CAST(A.RPL_DT AS DATE) = DIM.DAY_ID

					-- G-Able Migrate to Vetica
					-- 2021-01-08								
					-- WHERE A.RPL_DT = DATE '${BUSINESSDATE}'
					WHERE A.RPL_DT BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'

					AND DIM.DAY_ID = DATE '${BUSINESSDATE}'
			) AS DIM
				ON SR.SBSCRPN_ID = DIM.SBSCRPN_ID
			--------------- Divice ----------------
			-- G-Able Migrate to Vetica
			-- 2021-01-08
			-- LEFT JOIN ${TODSDB}.DIM_DVC AS DVC
			LEFT JOIN ${DB_AGG}.DIM_DVC AS DVC
		 		ON DIM.IMEI_RNG = DVC.IMEI_RNG
				
		-- G-Able Migrate to Vetica
		-- 2021-01-08					
		-- WHERE SR.RPL_DT = DATE '${BUSINESSDATE}'
		WHERE SR.RPL_DT BETWEEN '${BUSINESSDATE} 00:00:00' AND '${BUSINESSDATE} 23:59:59'
		

		-- QUALIFY ROW_NUMBER() OVER(PARTITION BY CAST(SR.RPL_DT AS DATE), SR.CUST_NUMB, SR.SUBR_NUMB ORDER BY SR.RPL_DT DESC, SR.LOCN_CD DESC) = 1 
		) T 
		WHERE T.ROW_NUMB =1
) 
;  
-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${STGDB}.VOL_OB_DAIL_SIM_REPLACE;
-- .SET ERRORLEVEL 3807 SEVERITY 8;

CREATE TABLE ${STGDB}.VOL_OB_DAIL_SIM_REPLACE AS SELECT *  FROM VOL_OB_DAIL_SIM_REPLACE;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


#header_file="Company Name|Subscriber No|Customer No|Product|Sub Product|Subscriber Status|AOU|Activation Region|Activation Location|Activation Branch Name|Most Used Zone|Most Used Site ID|Most Used Region|Most Used Province|Most Used Amphur|Most Used Tumbon|Most Used Cell ID|Cell Name TH|Cell Name  EN|LATITUDE|LOUNGTIUDE|Old SIM Number|Old SIM_Card Style|New SIM Number|New SIM_Card Style|Change SIM Code|Change SIM Description|Change SIM_BY|Change SIM_CHANNEL|Switch On Date|Change SIM Date|Device Group|Device Brand|Device Model|Model 4G|Site 4G"
header_file="
    'CompanyName'         ,
    'SubscriberNo'        ,
    'CustomerNo'          ,
    'Product'             ,
    'SubProduct'          ,
    'SubscriberStatus'    ,
    'AOU'                 ,
    'ActivationRegion'    ,
    'ActivationLocation'  ,
    'ActivationBY'        ,
    'MostUsedZone'        ,
    'MostUsedSiteID'      ,
    'MostUsedRegion'      ,
    'MostUsedProvince'    ,
    'MostUsedAmphur'      ,
    'MostUsedTumbon'      ,
    'MostUsedCellID'      ,
    'CellNameTH'          ,
    'CellNameEN'          ,
    'LATITUDE'            ,
    'LOUNGTIUDE'          ,
    'OldSIMNumber'        ,
    'OldSIMCardStyle'     ,
    'NewSIMNumber'        ,
    'NewSIMCardStyle'     ,
    'ChangeSIMCode'       ,
    'ChangeSIMDescription',
    'ChangeSIMBY'         ,
    'ChangeSIMCHANNEL'    ,
    'ChangeSIMLocation'   ,
    'SwitchOnDate'        ,
    'ChangeSIMDate'       ,
    'Site4G'              ,
    'Model4G'             ,
    'DeviceGroup'         ,
    'DeviceBrand'         ,
    'DeviceModel'
;"

ExpQry=`echo "
--Header
SELECT ${header_file};

--Data
SELECT
    COALESCE(CAST(COMP_NM AS VARCHAR(255)),'')
	,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'')
	,COALESCE(CAST(CUST_NUMB AS VARCHAR(255)),'')
	,COALESCE(CAST(PROD_NM AS VARCHAR(255)),'')
	,COALESCE(CAST(ACCT_CLASS_NM AS VARCHAR(255)),'')
	,COALESCE(CAST(SBSCRPN_STAT_TYPE_CD AS VARCHAR(255)),'')
	,COALESCE(CAST(AOU AS VARCHAR(255)),'')
	,COALESCE(CAST(SWON_REGION_NM AS VARCHAR(255)),'')
	,COALESCE(CAST(SWON_LOCN AS VARCHAR(255)),'')
	,COALESCE(CAST(SWON_BY_NM AS VARCHAR(255)),'')
	,COALESCE(CAST(ZONE_EN AS VARCHAR(255)),'')
	,COALESCE(CAST(SITE_ID AS VARCHAR(255)),'')
	,COALESCE(CAST(REGION_EN AS VARCHAR(255)),'')
	,COALESCE(CAST(PROVINCE_EN AS VARCHAR(255)),'')
	,COALESCE(CAST(AMPHUR_EN AS VARCHAR(255)),'')
	,COALESCE(CAST(TUMBON_EN AS VARCHAR(255)),'')
	,COALESCE(CAST(PCN_CODE AS VARCHAR(255)),'')
	,COALESCE(CAST(SITE_NAME_TH AS VARCHAR(255)),'')
	,COALESCE(CAST(SITE_NAME_EN AS VARCHAR(255)),'')
	,COALESCE(CAST(TO_CHAR(LATITUDE,'FM9999999990.99999990')	 AS VARCHAR(255)),'')
	,COALESCE(CAST(TO_CHAR(LONGITUDE,'FM9999999990.99999990') AS VARCHAR(255)),'')
	,COALESCE(CAST(OLD_CARD_NUMB AS VARCHAR(255)),'')
	,COALESCE(CAST(OLD_CARD_STYL_NM AS VARCHAR(255)),'')
	,COALESCE(CAST(NEW_CARD_NUMB AS VARCHAR(255)),'')
	,COALESCE(CAST(NEW_CARD_STYL_NM AS VARCHAR(255)),'')
	,COALESCE(CAST(RSN_CD AS VARCHAR(255)),'')
	,COALESCE(CAST(RSN_DESC AS VARCHAR(255)),'')
	,COALESCE(CAST(CHNG_SIM_BY AS VARCHAR(255)),'')
	,COALESCE(CAST(CHNG_SIM_CHNL AS VARCHAR(255)),'')
	,COALESCE(CAST(CHNG_SIM_LOCN AS VARCHAR(255)),'')
	,COALESCE(CAST(SWON_DT AS VARCHAR(255)),'')
	,COALESCE(CAST(CHNG_SIM_DT AS VARCHAR(255)),'')
	,COALESCE(CAST(SITE_4G AS VARCHAR(255)),'')
	,COALESCE(CAST(DVC_4G_2100_CAPABLE AS VARCHAR(255)),'')
	,COALESCE(CAST(DVC_GRP AS VARCHAR(255)),'')
	,COALESCE(CAST(DVC_BRAND AS VARCHAR(255)),'')
	,COALESCE(CAST(DVC_MODEL AS VARCHAR(255)),'')
FROM ${STGDB}.VOL_OB_DAIL_SIM_REPLACE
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


# ======================================================== #
# Purge Files -7 Days                                      #
# ======================================================== #

FileTemp="${OutboundLogPath}/SIMReplacement_GetDate_${BD_YEAR}${BD_MNTH}${BD_DAY}.tmp"
LogFileTemp="${OutboundLogPath}/SIMReplacement_GetDate_${BD_YEAR}${BD_MNTH}${BD_DAY}.log"


. ${MasterBteq} -db "${DB}" -md "command" -cm "SELECT TO_CHAR(DATE'${BD_YEAR}-${BD_MNTH}-${BD_DAY}' - 7,'YYYYMMDD') AS '';" -ef "${FileTemp}" -lf "${LogFileTemp}"

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Calculate date for purge file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

PurgeBD=`cat ${FileTemp} | awk '{print $1}'`

rm -f ${FileTemp}
rm -f ${LogFileTemp}



cd "${PathName}"
StartIdx=$(echo "SIMReplacement_" | wc -c)
ListDelFile=`ls -1 SIMReplacement_*.txt | awk '{print $1"|"substr($1, "'"${StartIdx}"'", 8) }'`

for line in ${ListDelFile}
do
 dFileName=`echo ${line} | cut -d'|' -f1`
 dFileBD=`echo ${line} | cut -d'|' -f2`
 
 if [ "${dFileBD}" -le "${PurgeBD}" ]
   then
     rm -f ${PathName}${dFileName}
     rc=$?
     if [ "${rc}" -eq "0" ]
       then
         iecho "INF: DELETE DATA  : "${PathName}${dFileName}
     fi
 fi
done


ACTIVITY_COUNT=${TOTAL_ROWS}


    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/LOG/         #
    #===========================================================#

     CP_LOG_PATH="/gfs_landing1/OUTPUT/OUTBOUND/SIM_Replacement/"
     CP_LOG_NAME=SIMReplacement_${BD_YEAR}${BD_MNTH}${BD_DAY}.log

      FILE_SIZE=`ls -l ${FullFileName}|awk '{print $5}'`

    # echo "$(date +'%Y%m%d%H%M%S') P_OB_SIM_REPC_MENT_D ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_PATH}/${CP_LOG_NAME}
     echo "$(date +'%Y%m%d%H%M%S') P_OB_SIM_REPC_MENT_D ==> ${FILE_SIZE:-0} bytes Unloaded ${TOTAL_ROWS:-0} Records" > ${CP_LOG_PATH}/${CP_LOG_NAME}

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_PATH}/${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775  ${CP_LOG_PATH}${CP_LOG_NAME}
    FileTempA=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_PATH}${CP_LOG_NAME} >> $FileTempA

mailsubj=""


#TO_EMAIL="SIM Replacement DTAC <c9049bc3.telenorgroup.com@emea.teams.ms>"
TO_EMAIL="SIM Replacement DTAC <96b085c8.true.th@apac.teams.ms>"

mutt -e "set content_type=text/html" -s "${mailsubj}" "${TO_EMAIL}" -a "${FullFileName}" -a "${CP_LOG_PATH}/${CP_LOG_NAME}" < /dev/null


rm -f ${FileTempA}

