#!/bin/ksh  
#----------------------------------------------------------------------------------------------------
#-- SCRIPT NAME : Export_OB_BI_REVSHARE.sql
#-- DESCRIPTION : 
#-- AUTHOR        :  Piyanat K.
#-- CREATED DATE: 2017-09-13
#-- USAGE    
#--           ${TGTVDB} : PDUVREDW
#--
#--OUTPUT 
#--           YYYYMMDDHHMISS_BI_REVSHARE.txt
#----------------------------------------------------------------------------------------------------
#-- CHANGED REVISION  : 
#--  
#----------------------------------------------------------------------------------------------------
#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TOTAL_ROWS=0

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc
 
# ======================================================================== #
# Query for get data from database							      				  			  #
# ======================================================================== #
CURR_DATE=$(date '+%Y%m%d%H%M%S')
CURR_TIME=$(date '+%H%M%S')

EXPORT_FILE_NAME=`echo  "${FullFileName}" |  sed s/235959/${CURR_TIME}/`
FullFileName=${EXPORT_FILE_NAME}

#--Header--
#--  Company Code, Business Date, Pay Type, Provider Code, CPA Service type, CPA Service ID, CP ID, CBS Offer ID, Dial Digit, Sum Number of CDR ,Sum of revenue before shared ,Sum of revenue after shared

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
ExpQry=`echo "  
SELECT
	    COALESCE(A.COMP_CD,'') ,
	    COALESCE(A.DAY_ID,'')  ,
	    A.PAY_TYPE             ,
     Coalesce(Trim(Cast(CASE WHEN A.PARTNERID1 IS NOT NULL THEN A.PARTNERID1 ELSE '' END||''||
		  CASE WHEN A.PARTNERID2 IS NOT NULL THEN ';'||A.PARTNERID2 ELSE '' END||''||
		  CASE WHEN A.PARTNERID3 IS NOT NULL THEN ';'||A.PARTNERID3 ELSE '' END||''||
		  CASE WHEN A.PARTNERID4 IS NOT NULL THEN ';'||A.PARTNERID4 ELSE '' END||''||
		  CASE WHEN A.PARTNERID5 IS NOT NULL THEN ';'||A.PARTNERID5 ELSE '' END||''||
		  CASE WHEN A.PARTNERID6 IS NOT NULL THEN ';'||A.PARTNERID6 ELSE '' END||''||
		  CASE WHEN A.PARTNERID7 IS NOT NULL THEN ';'||A.PARTNERID7 ELSE '' END||''||
		  CASE WHEN A.PARTNERID8 IS NOT NULL THEN ';'||A.PARTNERID8 ELSE '' END||''||
		  CASE WHEN A.PARTNERID9 IS NOT NULL THEN ';'||A.PARTNERID9 ELSE '' END||''||
		  CASE WHEN A.PARTNERID10 IS NOT NULL THEN ';'||A.PARTNERID10 ELSE '' END AS VARCHAR(255))),''),
	    A.SERVICETYPE          ,
	    A.SERVICEID            ,
	    A.CPID                 ,
	    A.CONTENTTYPE          ,
	    A.CONTENTID            ,
	    A.PRODUCTID            ,
	    A.CALLEDPARTYNUMBER    ,
     COALESCE(TO_CHAR(A.NCALL::DECIMAL(18,0)),''),
     COALESCE(TO_CHAR(A.ACTUALCHARGE::DECIMAL(18,2)),''), 
     Coalesce(Trim(Cast(CASE WHEN A.PARTNERID1 IS NOT NULL THEN  Cast(Cast(A.ACTUALSHAREVALUE1 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID2 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE2 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID3 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE3 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID4 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE4 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID5 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE5 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID6 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE6 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID7 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE7 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID8 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE8 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID9 IS NOT NULL THEN  ';'||Cast(Cast(A.ACTUALSHAREVALUE9 AS DEC(18,2)) AS VARCHAR) ELSE '' END
	    ||''||CASE WHEN A.PARTNERID10 IS NOT NULL THEN ';'||Cast(Cast(A.ACTUALSHAREVALUE10 AS DEC(18,2)) AS VARCHAR) ELSE '' END  AS VARCHAR(255))),'')
FROM
    (
        SELECT 
            A.COMP_CD                             AS COMP_CD
            ,TO_CHAR(A.FILE_DATE , 'YYYYMMDD')||'' AS DAY_ID
            ,Cast('PRE' AS VARCHAR(5))  PAY_TYPE
            ,A.PARTNERID1
            ,A.PARTNERID2
            ,A.PARTNERID3
            ,A.PARTNERID4
            ,A.PARTNERID5
            ,A.PARTNERID6
            ,A.PARTNERID7
            ,A.PARTNERID8
            ,A.PARTNERID9
            ,A.PARTNERID10
            ,Coalesce(A.SERVICETYPE,'') AS SERVICETYPE
            ,Coalesce(A.SERVICEID,'') AS SERVICEID
            ,Coalesce(A.CPID,'') AS CPID
            ,Coalesce(A.CONTENTTYPE,'') AS CONTENTTYPE
            ,Coalesce(A.CONTENTID,'') AS CONTENTID
            ,Coalesce(A.PRODUCTID,'') AS PRODUCTID
            ,Coalesce(A.CALLEDPARTYNUMBER,'')AS CALLEDPARTYNUMBER
            ,Count(*) AS NCALL
            ,Sum(A.ACTUALCHARGE) AS ACTUALCHARGE
            ,Sum(CASE WHEN A.PARTNERID1 IS NOT NULL THEN A.ACTUALSHAREVALUE1 ELSE 0.00 END) AS ACTUALSHAREVALUE1
            ,Sum(CASE WHEN A.PARTNERID2 IS NOT NULL THEN A.ACTUALSHAREVALUE2 ELSE 0.00 END) AS ACTUALSHAREVALUE2
            ,Sum(CASE WHEN A.PARTNERID3 IS NOT NULL THEN A.ACTUALSHAREVALUE3 ELSE 0.00 END) AS ACTUALSHAREVALUE3
            ,Sum(CASE WHEN A.PARTNERID4 IS NOT NULL THEN A.ACTUALSHAREVALUE4 ELSE 0.00 END) AS ACTUALSHAREVALUE4
            ,Sum(CASE WHEN A.PARTNERID5 IS NOT NULL THEN A.ACTUALSHAREVALUE5 ELSE 0.00 END) AS ACTUALSHAREVALUE5
            ,Sum(CASE WHEN A.PARTNERID6 IS NOT NULL THEN A.ACTUALSHAREVALUE6 ELSE 0.00 END) AS ACTUALSHAREVALUE6
            ,Sum(CASE WHEN A.PARTNERID7 IS NOT NULL THEN A.ACTUALSHAREVALUE7 ELSE 0.00 END) AS ACTUALSHAREVALUE7
            ,Sum(CASE WHEN A.PARTNERID8 IS NOT NULL THEN A.ACTUALSHAREVALUE8 ELSE 0.00 END) AS ACTUALSHAREVALUE8
            ,Sum(CASE WHEN A.PARTNERID9 IS NOT NULL THEN A.ACTUALSHAREVALUE9 ELSE 0.00 END) AS ACTUALSHAREVALUE9
            ,Sum(CASE WHEN A.PARTNERID10 IS NOT NULL THEN A.ACTUALSHAREVALUE10 ELSE 0.00 END) AS ACTUALSHAREVALUE10

        FROM  ${DB_ODS}.DWO_PRM_REV_SHARE A
        WHERE
            A.FILE_DATE = DATE'${BUSINESSDATE}'
        GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
        UNION ALL
        SELECT
             A.COMP_CD AS COMP_CD
            ,TO_CHAR(A.FILE_DATE , 'YYYYMMDD')||'' AS DAY_ID
            ,Cast('POST' AS VARCHAR(5))  PAY_TYPE
            ,A.PARTNERID1
            ,A.PARTNERID2
            ,A.PARTNERID3
            ,A.PARTNERID4
            ,A.PARTNERID5
            ,A.PARTNERID6
            ,A.PARTNERID7
            ,A.PARTNERID8
            ,A.PARTNERID9
            ,A.PARTNERID10
            ,Coalesce(A.SERVICETYPE,'') AS SERVICETYPE
            ,Coalesce(A.SERVICEID,'') AS SERVICEID
            ,Coalesce(A.CPID,'') AS CPID
            ,Coalesce(A.CONTENTTYPE,'') AS CONTENTTYPE
            ,Coalesce(A.CONTENTID,'') AS CONTENTID
            ,Coalesce(A.PRODUCTID,'') AS PRODUCTID
            ,Coalesce(A.CALLEDPARTYNUMBER,'')AS CALLEDPARTYNUMBER
            ,Count(*) AS NCALL
            ,Sum(A.ACTUALCHARGE) AS ACTUALCHARGE
            ,Sum(CASE WHEN A.PARTNERID1 IS NOT NULL THEN A.ACTUALSHAREVALUE1 ELSE 0.00 END) AS ACTUALSHAREVALUE1
            ,Sum(CASE WHEN A.PARTNERID2 IS NOT NULL THEN A.ACTUALSHAREVALUE2 ELSE 0.00 END) AS ACTUALSHAREVALUE2
            ,Sum(CASE WHEN A.PARTNERID3 IS NOT NULL THEN A.ACTUALSHAREVALUE3 ELSE 0.00 END) AS ACTUALSHAREVALUE3
            ,Sum(CASE WHEN A.PARTNERID4 IS NOT NULL THEN A.ACTUALSHAREVALUE4 ELSE 0.00 END) AS ACTUALSHAREVALUE4
            ,Sum(CASE WHEN A.PARTNERID5 IS NOT NULL THEN A.ACTUALSHAREVALUE5 ELSE 0.00 END) AS ACTUALSHAREVALUE5
            ,Sum(CASE WHEN A.PARTNERID6 IS NOT NULL THEN A.ACTUALSHAREVALUE6 ELSE 0.00 END) AS ACTUALSHAREVALUE6
            ,Sum(CASE WHEN A.PARTNERID7 IS NOT NULL THEN A.ACTUALSHAREVALUE7 ELSE 0.00 END) AS ACTUALSHAREVALUE7
            ,Sum(CASE WHEN A.PARTNERID8 IS NOT NULL THEN A.ACTUALSHAREVALUE8 ELSE 0.00 END) AS ACTUALSHAREVALUE8
            ,Sum(CASE WHEN A.PARTNERID9 IS NOT NULL THEN A.ACTUALSHAREVALUE9 ELSE 0.00 END) AS ACTUALSHAREVALUE9
            ,Sum(CASE WHEN A.PARTNERID10 IS NOT NULL THEN A.ACTUALSHAREVALUE10 ELSE 0.00 END) AS ACTUALSHAREVALUE10
        FROM
            ${DB_ODS}.DWO_PRM_REV_SHARE_POST A
        WHERE
            A.FILE_DATE = DATE '${BUSINESSDATE}'
        GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
    )
    AS A
;
"`

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 8
fi
