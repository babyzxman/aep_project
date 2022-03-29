#!/bin/bash

RUN_DATE=$1
RUN_HOUR=`date +%H`
DATE_DATE=`echo ${RUN_DATE}|awk '{print substr($1,1,4)"-"substr($1,5,2)"-"substr($1,7,2)}'` 

##################################################################################################
# LOAD Config file
##################################################################################################
umask 000 # same like chmod 777
set -o pipefail #capture fail status from previous command during use '|'

HOME_SCRIPT=""
if [ -z ${PATH_ENGINE} ];then # PATH_ENGINE derived from OLAP
    HOME_SCRIPT=$(dirname $0)
else
    HOME_SCRIPT=${PATH_ENGINE}
fi
cd ${HOME_SCRIPT}
. /gfs_landing1/dtac/OLAP/engine/aep_reconcile.conf
##################################################################################################
# DESCRIPTION  : COMMON FUNCTION USE IN SCRIPTS
##################################################################################################
#region
vsql_cmd()
{
    sql_input="${1}"
    echo "${sql_input}" >> ${log_detail} 2>&1
    vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -w ${VERTICA_DBPASS} -At --set "AUTOCOMMIT=on" -c "${sql_input}"
}


iecho()
{
  echo "$(date +'[%Y-%m-%d][%T]'): $@"
}

##MAIN

iecho "INF: Begin hourly flow [${RUN_DATE}]"

##iecho "INF: run process [FIN_DIM_SUBR_FRST_USG_CELL_SITE] ..."
##ksh  /gfs_landing1/dtac/OLAP/script/control/FIN_DIM_SUBR_FRST_USG_CELL_SITE.sh ${RUN_DATE} -hour 0
##if [ $? -ne 0 ]
##then
##  iecho "ERR: run process fail"
##  exit 1
##fi
##
##iecho "INF: initial data source ..."
##SQL_INIT_DATA="
##TRUNCATE TABLE DTPVTT.stream_switch_on_off;
##INSERT INTO DTPVTT.stream_switch_on_off
##SELECT 'MOCKUP' AS MESSAGE_ID 
##      ,SUBR.LAST_CHNG_BY 
##      ,SUBR.LAST_CHNG_DTTM
##      ,'Switch On' AS EVENT_TYPE 
##      ,SUBR.CUST_NUMB
##      ,SUBR.SUBR_NUMB
##      ,SUBR.TELP_TYPE
##      ,SUBR.SUBR_TYPE
##      ,SUBR.SWON_DTTM
##      ,SUBR.SWON_RESN_CODE
##      ,SUBR.SWON_BY
##      ,SUBR.SWOF_DTTM
##      ,SUBR.SWOF_RESN_CODE
##      ,SUBR.SWOF_BY 
##      ,SUBR.DEAL_NUMB
##      ,SUBR.SLMN_CODE 
##      ,SPKD.PACK_CODE AS MAIN_PACK_CODE 
##      ,SPKD.PKGP_CODE AS MAIN_PKGP_CODE 
##      ,SPKD.PACK_STRT_DTTM  AS MAIN_PACK_STRT_DTTM 
##      ,SPKD.PACK_END_DTTM AS MAIN_PACK_END_DTTM 
##      ,CUST.GRUP_CODE AS GROUP_CODE 
##      ,RDTP.SPCL_TYPE AS SIM_SPCL_TYPE_CD
##      ,SUBR.SWON_AREA_CODE
##      ,SUBR.LOAD_DATE 
##      ,SUBR.LOAD_DATE 
##      ,SUBR.EXECUTION_ID 
##FROM DTPVTB.DWR_CCB_CS_SUBR_PCN AS SUBR
##INNER JOIN  DTPVTB.DWR_CCB_CS_CUST AS CUST
##ON   SUBR.CUST_NUMB = CUST.CUST_NUMB
##INNER JOIN DTPVTB.DWR_CCB_CS_SPKD_PCN AS SPKD
##ON    SPKD.SBSCRPN_ID = SUBR.SBSCRPN_ID
##AND   CAST(SPKD.PACK_STRT_DTTM AS DATE) <= CAST(SUBR.SWON_DTTM AS DATE)
##AND   CAST(CASE WHEN SPKD.PACK_END_DTTM IS NULL
##                THEN CASE WHEN SPKD.SWOF_DTTM IS NOT NULL THEN SPKD.SWOF_DTTM
##                          ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
##                     END
##                ELSE CASE WHEN SPKD.SWOF_DTTM IS NULL THEN SPKD.PACK_END_DTTM
##                          WHEN SPKD.SWOF_DTTM IS NOT NULL AND SPKD.EXPR_FLAG = 1 THEN SPKD.SWOF_DTTM
##                          ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
##                     END
##           END AS DATE) >= CAST(SUBR.SWON_DTTM AS DATE)
##AND  SPKD.PACK_TYPE = '10' -- Main Package
##AND   CASE WHEN SPKD.PACK_END_DTTM IS NULL
##           THEN CASE WHEN SPKD.SWOF_DTTM IS NOT NULL THEN SPKD.SWOF_DTTM
##                     ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
##                END
##           ELSE CASE WHEN SPKD.SWOF_DTTM IS NULL THEN SPKD.PACK_END_DTTM
##                     WHEN SPKD.SWOF_DTTM IS NOT NULL AND SPKD.EXPR_FLAG = 1 THEN SPKD.SWOF_DTTM
##                     ELSE CAST('9999-12-31 23:59:59' AS TIMESTAMP(0))
##                END
##      END >= SPKD.PACK_STRT_DTTM
##
##LEFT JOIN  DTPVTO.DWO_CCB_RD_TELP AS RDTP
##ON  SUBR.SUBR_NUMB = TRIM(RDTP.TELP_NUMB)
##AND RDTP.FILE_DATE = DATE '${DATE_DATE}'
##AND RDTP.BLPD_CODE = '02' AND RDTP.LIVE_FLAG <> 'X'
##WHERE SUBR.SWON_DTTM::DATE = DATE '${DATE_DATE}'
##AND   SUBR.SWON_DTTM <= ('${DATE_DATE}'||' '||TO_CHAR(CURRENT_TIMESTAMP,'HH24:MI:SS'))::TIMESTAMP
##
##LIMIT 1 OVER(PARTITION BY SUBR.SBSCRPN_ID ORDER BY SPKD.PACK_STRT_DTTM  ASC,SPKD.CRTD_DTTM ASC);
##
##TRUNCATE TABLE DTPVTT.stream_customer_info;
##INSERT INTO DTPVTT.stream_customer_info
##SELECT  DISTINCT 
##       'MOCKUP' AS MESSAGE_ID 
##      ,CUST.LAST_CHNG_BY 
##      ,CUST.LAST_CHNG_DTTM
##      ,'Customer Info' AS EVENT_TYPE 
##      ,'xxxx' AS EVENT_NAME
##      ,CUST.CUST_NUMB 
##      ,CUST.GRUP_CODE 
##      ,CUST.CRTD_DTTM 
##      ,CUST.LAST_CHNG_DTTM 
##      ,CUST.LAST_CHNG_DTTM
##      ,CUST.LAST_CHNG_DTTM 
##      ,CUST.EXECUTION_ID 
##FROM DTPVTB.DWR_CCB_CS_SUBR_PCN AS SUBR
##INNER JOIN  DTPVTB.DWR_CCB_CS_CUST AS CUST
##ON   SUBR.CUST_NUMB = CUST.CUST_NUMB
##WHERE SUBR.SWON_DTTM::DATE = DATE '${DATE_DATE}'
##AND   SUBR.SWON_DTTM <= ('${DATE_DATE}'||' '||TO_CHAR(CURRENT_TIMESTAMP,'HH24:MI:SS'))::TIMESTAMP
##AND   CUST.GRUP_CODE > 0 ;
##
##TRUNCATE TABLE DTPVTT.DWO_DMS_SIM_INVENTORY;
##INSERT INTO  DTPVTT.DWO_DMS_SIM_INVENTORY
##SELECT 
## 1 AS FILE_ID,
## FILE_NAME,
## FILE_NAME AS ORIGINAL_FILENAME,
## ITEM_NO,
## INVENTORY_SL_NO,
## PARTNER_ID,
## SOLD_TO_ID,
## STOCK_TRF_ID,
## PRODUCT_CODE,
## MSISDN,
## INVOICE_NO,
## INV_STATUS,
## ACTIVATED_BY,
## ACTIVATED_DATE,
## WARRANTY_PERIOD,
## EXPIRY_DATE,
## CREATED_DATE,
## CREATED_BY,
## MODIFIED_DATE,
## MODIFIED_BY,
## SYNC_HDD,
## NULL AS COL2,
## NULL AS COL3,
## ACTIVATED_DATE AS SELL_OUT_DATE,
## FILE_DATE,
## 1 AS EXECUTION_ID,
## COALESCE(MODIFIED_DATE,CREATED_DATE) AS LOAD_DATE,
## 'DUMMY' AS LOAD_USER,
## PROCESS_NAME
##FROM DTPVTB.DWR_DMS_INVENTORY  
##WHERE INV_STATUS = 'ACTIVTD'
##AND   ACTIVATED_DATE = DATE '${DATE_DATE}';
##
##SELECT MAX(SWON_DTTM) AS RUN_TIME FROM  DTPVTT.stream_switch_on_off;
##"
###echo "${SQL_INIT_DATA}"
##VMSG=`vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -w ${VERTICA_DBPASS} -At --set "AUTOCOMMIT=on" -c "${SQL_INIT_DATA}" 2>&1`
##if [ $? -ne 0 ]
##then
##  iecho "ERR: Initial data source fail"
##  echo "${VMSG}"
##  exit 1
##fi
##
##MAX_SWON=`echo "${VMSG}"|tail -1`
##iecho "INF: data as of ${MAX_SWON}"


iecho "INF: Run process [SUB_HOUR_NET_ADD] ..."
ksh  /gfs_landing1/dtac/OLAP/script/control/SUB_HOUR_NET_ADD.sh ${RUN_DATE}
if [ $? -ne 0 ]
then 
  iecho "ERR: run process fail"
  exit 1
fi

VMSG=`vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -w ${VERTICA_DBPASS} -At --set "AUTOCOMMIT=on" -c "SELECT MAX(SWTCH_ON_DT) FROM DTPVTT.HOUR_NET_ADD_SUBR;" 2>&1`
if [ $? -ne 0 ]
then
  iecho "ERR: get data dttm fail"
  echo "${VMSG}"
  exit 1
fi

MAX_SWON=`echo "${VMSG}"|tail -1`
iecho "INF: Data as of ${MAX_SWON}"

iecho "INF: Run process [FIN_HOUR_SALE_PROSERM] ..."
ksh /gfs_landing1/dtac/OLAP/script/control/FIN_HOUR_SALE_PROSERM.sh ${RUN_DATE}
if [ $? -ne 0 ]
then
  iecho "ERR: run process fail"
  exit 1
fi

if [ ${RUN_HOUR} -eq 10 ]||[ ${RUN_HOUR} -eq 12 ]||[ ${RUN_HOUR} -eq 15 ]||[ ${RUN_HOUR} -eq 18 ]||[ ${RUN_HOUR} -eq 20 ]
then
iecho "INF: Run process [SUB_OB_HOUR_SALE_KPI_RPT] ..."
ksh  /gfs_landing1/dtac/OLAP/script/control/SUB_OB_HOUR_SALE_KPI_RPT.sh ${RUN_DATE}
if [ $? -ne 0 ]
then
  iecho "ERR: run process fail"
  exit 1
fi
fi

##if [ ${RUN_HOUR} -eq 10 ]||[ ${RUN_HOUR} -eq 12 ]||[ ${RUN_HOUR} -eq 15 ]||[ ${RUN_HOUR} -eq 18 ]||[ ${RUN_HOUR} -eq 20 ]
##then
##  iecho "INF: Run process [P_OB_HOUR_SALE_KPI_RPT_D] ..."
##  ksh /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Master_Export_Outbound.sh -pn P_OB_HOUR_SALE_KPI_RPT_D -bd ${RUN_DATE}
##  if [ $? -ne 0 ]
##  then
##    iecho "ERR: run process fail"
##    exit 1
##  fi
##fi

