#!/bin/ksh
##################################################################################################
#
# DESCRIPTION	: Export_OB_MNP_PORT_IN_D.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
##################################################################################################

##################################################################################################
#SEQSummprepaid outbound 7 files
#       + pre_bill_<yyyymm>_<yymmdd>.txt
#       - pre_bill_all_<yyyymm>_<yymmdd>.txt
#       - pre_byte_<yyyymm>_<yymmdd>.txt
#       - pre_call_<yyyymm>_<yymmdd>.txt
#       - pre_mesg_<yyyymm>_<yymmdd>.txt
#       - pre_nmin_<yyyymm>_<yymmdd>.txt
#       - pre_revn_<yyyymm>_<yymmdd>.txt
##################################################################################################

###################################### Get Varible Parameter #####################################
. ~${LOGNAME}/EDW.cfg

TOTAL_ROWS=0

Usage()
{
        echo "usage: ${PROGNAME} [Process Name] [Database Name] [Table Name] [Export File] [Log File] [Business Date]"
}


if [ $# -eq 6 ];
then
	PROCESS_NAME=$1
	DB=$2
	TABLE_NAME=$3
	EXPORT_FILE=$4
	LOG_FILE_EXPORT=$5
	BUSINESSDATE=$6
else
	Usage
	return 9
fi

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`

 ###################################### Get Configuration file ####################################
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

. ${TDENV}/EDW/CONF/TD/Database_Component.inc

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/Temp_${PROCESS_NAME}.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"

 
SCRIPT=" --Header
		SELECT
    'CRM_ORDER_ID'      ,
    'PORT_ID'           ,
    'PORT_TYPE'         ,
    'MNP_SEND_DTTM'     ,
    'PORT_DTTM'         ,
    'MNP_ORDER_ID_STTS' ,
    'SUBR_NUMB'         ,
    'ORGN_OPTR_CODE'    ,
    'DONOR_OPTR_CODE'   ,
    'TELP_TYPE'         ,
    'SUBR_STTS'         ,
    'DTR_CHNL_NM'       ,
    'RTR_CHNL_NM'       ,
    'RTR_CD'            ,
    'RTR_NM'            ,
    'RTR_ZONE'          ,
    'RTR_PROVNC_ID'     ,
    'DEAL_NUMB'         ,
    'DEAL_NAME'         ,
    'AREA_CODE'         ,
    'CARD_IMSI_GROUP'   ,
    'HLR'               ,
    'CHNL_NM'           ,
    'LOCN_NM'           ,
    'CRTD_BY'           ,
    'TITL_NAME'         ,
    'DONR_NAME_1'       ,
    'DONR_NAME_2'       ,
    'DONR_ID_NUMB'      ,
    'DONR_ID_TYPE'      ,
    'BRTH_DATE'         ,
    'MAIL_ADDR_1'       ,
    'MAIL_ADDR_2'       ,
    'MAIL_PRVN_CODE'    ,
    'MAIL_PSCD_CODE'    ,
    'HOME_NUMB'         ,
    'HOME_FAX'          ,
    'OFFI_NUMB'         ,
    'OFFI_FAX'          ,
    'PKGP_GRUP'         ,
    'OFFER_NM'          ,
    'ADDI_PKGP_TYPE_CD' ,
    'ADDI_PKGP_CD'      ,
    'ADDI_PKGP_NM'      ,
    'CUST_TYPE'         ,
    'SIM_CARD_NUMB'     ,
    'IMSI'              ,
    'ACCT_POST_PAID'    ,
    'ACCT_PRE_PAID'     ,
    'RCPT_DATE'         ,
    'RCPT_NUMB'         ,
    'RCPT_VLUE'         ,
    'RECEIPT_USER'      ,
    'RCPT_WHTX'         ,
    'MNP_PY_STATUS'     ,
    'MNUL_FLAG'         ,
    'CMPT_MNUL_DTTM'    ,
    'CMPT_MNUL_BY'
;                  

--Data
	SELECT  CAST(CRM_ORDER_ID AS VARCHAR(255))      AS CRM_ORDER_ID                  
			,CAST(PORT_ID AS VARCHAR(255))           AS PORT_ID                       
			,CAST(PORT_TYPE AS VARCHAR(255))         AS PORT_TYPE                     
			,COALESCE(CAST(TO_CHAR(CAST(MNP_SEND_DTTM AS TIMESTAMP ), 'DD/MM/YYYY HH:MI:SS' ) AS VARCHAR(255)),'') AS MNP_SEND_DTTM                
			,COALESCE(CAST(TO_CHAR(CAST(PORT_DTTM AS TIMESTAMP ), 'DD/MM/YYYY HH:MI:SS' ) AS VARCHAR(255)),'')  AS PORT_DTTM               
			,CAST(MNP_ORDER_ID_STTS AS VARCHAR(255)) AS MNP_ORDER_ID_STTS             
			,CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255))         AS SUBR_NUMB                     
			,CAST(ORGN_OPTR_CODE AS VARCHAR(255))    AS ORGN_OPTR_CODE                
			,CAST(DONOR_OPTR_CODE AS VARCHAR(255))   AS DONOR_OPTR_CODE               
			,CAST(TELP_TYPE AS VARCHAR(255))         AS TELP_TYPE                     
			,CAST(SUBR_STTS AS VARCHAR(255))         AS SUBR_STTS                     
			,CAST(DTR_CHNL_NM AS VARCHAR(255))       AS DTR_CHNL_NM                   
			,CAST(RTR_CHNL_NM AS VARCHAR(255))       AS RTR_CHNL_NM                   
			,CAST(RTR_CD AS VARCHAR(255))            AS RTR_CD                        
			,CAST(RTR_NM AS VARCHAR(255))            AS RTR_NM                        
			,CAST(RTR_ZONE AS VARCHAR(255))          AS RTR_ZONE                      
			,CAST(RTR_PROVNC_ID AS VARCHAR(255))     AS RTR_PROVNC_ID                 
			,CAST(DEAL_NUMB AS VARCHAR(255))         AS DEAL_NUMB                     
			,CAST(DEAL_NAME AS VARCHAR(255))         AS DEAL_NAME                     
			,CAST(AREA_CODE AS VARCHAR(255))         AS AREA_CODE                     
			,CAST(CARD_IMSI_GROUP AS VARCHAR(255))   AS CARD_IMSI_GROUP               
			,CAST(HLR AS VARCHAR(255))               AS HLR                           
			,CAST(CHNL_NM AS VARCHAR(255))           AS CHNL_NM                       
			,CAST(LOCN_NM AS VARCHAR(255))           AS LOCN_NM                       
			,CAST(CRTD_BY AS VARCHAR(255))           AS CRTD_BY                       
			,CAST(TITL_NAME AS VARCHAR(255))         AS TITL_NAME                     
			,CAST(DTPVTB.SECUREACCESS('Unicode',DONR_NAME_1) AS VARCHAR(255))       AS DONR_NAME_1                   
			,CAST(DTPVTB.SECUREACCESS('Unicode',DONR_NAME_2) AS VARCHAR(255))       AS DONR_NAME_2                   
			,CAST(DTPVTB.SECUREACCESS('AlphaNumeric',DONR_ID_NUMB) AS VARCHAR(255))      AS DONR_ID_NUMB                  
			,CAST(DONR_ID_TYPE AS VARCHAR(255))      AS DONR_ID_TYPE                  
			,COALESCE(CAST(TO_CHAR(CAST(BRTH_DATE AS TIMESTAMP ), 'DD/MM/YYYY HH:MI:SS' ) AS VARCHAR(255)),'')  AS BRTH_DATE               
			,CAST(DTPVTB.SECUREACCESS('Unicode',MAIL_ADDR_1) AS VARCHAR(255))       AS MAIL_ADDR_1                   
			,CAST(DTPVTB.SECUREACCESS('Unicode',MAIL_ADDR_2) AS VARCHAR(255))       AS MAIL_ADDR_2                   
			,CAST(MAIL_PRVN_CODE AS VARCHAR(255))    AS MAIL_PRVN_CODE                
			,CAST(MAIL_PSCD_CODE AS VARCHAR(255))    AS MAIL_PSCD_CODE                
			,CAST(HOME_NUMB AS VARCHAR(255))         AS HOME_NUMB                     
			,CAST(HOME_FAX AS VARCHAR(255))          AS HOME_FAX                      
			,CAST(OFFI_NUMB AS VARCHAR(255))         AS OFFI_NUMB                     
			,CAST(OFFI_FAX AS VARCHAR(255))          AS OFFI_FAX                      
			,CAST(PKGP_GRUP AS VARCHAR(255))         AS PKGP_GRUP                     
			,CAST(OFFER_NM AS VARCHAR(255))          AS OFFER_NM                      
			,CAST(ADDI_PKGP_TYPE_CD AS VARCHAR(255)) AS ADDI_PKGP_TYPE_CD             
			,CAST(ADDI_PKGP_CD AS VARCHAR(255))      AS ADDI_PKGP_CD                  
			,CAST(ADDI_PKGP_NM AS VARCHAR(255))      AS ADDI_PKGP_NM                  
			,CAST(CUST_TYPE AS VARCHAR(255))         AS CUST_TYPE                     
			,CAST(SIM_CARD_NUMB AS VARCHAR(255))     AS SIM_CARD_NUMB                 
			,CAST(DTPVTB.SECUREACCESS('AlphaNumeric',IMSI) AS VARCHAR(255))              AS IMSI                          
			,CAST(ACCT_POST_PAID AS VARCHAR(255))    AS ACCT_POST_PAID                
			,CAST(ACCT_PRE_PAID AS VARCHAR(255))     AS ACCT_PRE_PAID                 
			,COALESCE(CAST(TO_CHAR(CAST(RCPT_DATE AS DATE ), 'DD/MM/YYYY' ) AS VARCHAR(255)),'')  AS RCPT_DATE                   
			,CAST(RCPT_NUMB AS VARCHAR(255))         AS RCPT_NUMB                     
			,COALESCE(TRIM(CAST(TO_CHAR(CAST(RCPT_VLUE AS DECIMAL(12,2) ), 'FM9999999999.99') AS VARCHAR(255))),'')     AS RCPT_VLUE                                         
			,CAST(RECEIPT_USER AS VARCHAR(255))      AS RECEIPT_USER                  
			,COALESCE(TRIM(CAST(TO_CHAR(CAST(RCPT_WHTX AS DECIMAL(12,2) ), 'FM9999999999.99') AS VARCHAR(255))),'')     AS RCPT_WHTX                     
			,CAST(MNP_PY_STATUS AS VARCHAR(255))     AS MNP_PY_STATUS                 
			,CAST(MNUL_FLAG AS VARCHAR(255))         AS MNUL_FLAG                     
			,COALESCE(CAST(TO_CHAR(CAST(CMPT_MNUL_DTTM AS TIMESTAMP ), 'DD/MM/YYYY HH:MI:SS' ) AS VARCHAR(255)),'')  AS CMPT_MNUL_DTTM 
			,CAST(CMPT_MNUL_BY AS VARCHAR(255))      AS CMPT_MNUL_BY                  

		FROM ${TGTVDB}.OB_MNP_PORT_IN_D
		WHERE TO_DATE(REC_START_DT::VARCHAR(30), 'YYYY-MM-DD')  = TO_DATE('${BUSINESSDATE}', 'YYYY-MM-DD')
	        ORDER BY SUBR_NUMB ASC;"

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FullFileName}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"


##change format type##
#unix2dos ${FullFileName} ${FullFileName} > /dev/null 2>&1

RETURN_CODE=$?
if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )
#ACTIVITY_COUNT=${TOTAL_ROWS}
EXPORT_FILE_COUNT=$(wc -l ${FullFileName} | nawk '{print $1}')
ACTIVITY_COUNT=${EXPORT_FILE_COUNT}

return 0



