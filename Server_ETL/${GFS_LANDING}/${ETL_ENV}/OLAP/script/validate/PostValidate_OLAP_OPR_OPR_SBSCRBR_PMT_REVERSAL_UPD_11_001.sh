#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_OPR_OPR_SBSCRBR_PMT_REVERSAL_UPD_11_001.sh
# Parameter      :
# Project        :
# Area           : OPR
# Summary period :
# Author         : Chusakulchat R.
# Date Created   : 2021-03-08
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_OPR_Configuration.ksh

EXEC_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

if [ $# -ne 2 ]
then
echo "usage: ksh ${EXEC_NAME} <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATE_DATE=$2

PREV_DATE_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

CheckFlag="Y"

echo "DATE_DATE : ${DATE_DATE}"
echo "CHECKING STATEMENT ==>"

# Validate 1/3
MSG="Failure 9999 : CHECK Cancel Payment (Postpaid) ?? Reject :: SRC is not equal to TGT"
VALID_QUERY_1=$(echo "
    SELECT 
        CASE WHEN COUNT(*) <> 0 THEN THROW_ERROR('${MSG}')
            ELSE 'OK'
        END
    FROM
    (
        SELECT *
        FROM (
            SELECT 'Cancel Payment (Postpaid) ?? Reject' AS SCENARIO
                    ,COMP_CODE
                    ,TO_CHAR(REQ_DATE, 'YYYY-MM-DD') REQ_DATE
                    ,SUM(RCPT_AMNT) AS RCPT_AMNT_EXC_VAT
                    ,SUM(RCPT_VAT) AS RCPT_VAT
                    ,SUM(RCPT_AMNT + RCPT_VAT) AS RCPT_AMNT
            FROM ${DB_OPR}.SBSCRBR_PMT_REVERSAL_UPD_11
            WHERE RCPT_STTS2 = 'J'
            AND REQ_DATE = DATE'${DATE_DATE}'
            GROUP BY 1,2,3
            ) AS TGT
        INNER JOIN (
            SELECT TO_CHAR(R.LAST_UPDATED_DATE, 'YYYY-MM-DD') AS ENTRY_DATE
                ,'Reject' AS DOCUMENT_TYPE
                ,R.COMP_CD AS COMP_CODE
                ,SUM(0) AS TRX_AMT
                ,SUM(0) AS TAX_AMT
                ,SUM(REQUEST_AMT / 10000.0000) * -1 AS TTL_AMT
            FROM ${DB_BASE}.DWR_CBS_AR_LOG_REQUEST AS R
            WHERE R.TRANS_TYPE IN ('PMR','PBP')
            AND R.LAST_UPDATED_DATE = DATE'${DATE_DATE}'
            AND STATUS = 'J'
            GROUP BY 1,2,3
            ) AS SRC 
        ON TGT.COMP_CODE = SRC.COMP_CODE
        AND TGT.REQ_DATE = SRC.ENTRY_DATE
        WHERE RCPT_AMNT <> TTL_AMT
    ) A
")

# Validate 2/3
MSG="Failure 9999 : CHECK Cancel Payment (Postpaid) ?? Request :: SRC is not equal to TGT"
VALID_QUERY_2=$(echo "
    SELECT 
        CASE WHEN COUNT(*) <> 0 THEN THROW_ERROR('${MSG}')
            ELSE 'OK'
        END
    FROM
    (
        SELECT *
        FROM (
            SELECT 'Cancel Payment (Postpaid) ?? Request' Scenario
                ,COMP_CODE
                ,TO_CHAR(REQ_DATE, 'YYYY-MM-DD') REQ_DATE
                ,SUM(RCPT_AMNT) RCPT_AMNT_EXC_VAT
                ,SUM(RCPT_VAT) RCPT_VAT
                ,SUM(RCPT_AMNT + RCPT_VAT) RCPT_AMNT
            FROM ${DB_OPR}.SBSCRBR_PMT_REVERSAL_UPD_32
            WHERE RCPT_STTS2 = 'O'
            AND REQ_DATE = DATE '${DATE_DATE}'
            GROUP BY 1,2,3
            ) AS TGT
        INNER JOIN (
            SELECT TO_CHAR(R.ENTRY_DATE, 'YYYY-MM-DD') ENTRY_DATE
                ,'Request' document_type
                ,R.COMP_CD AS COMP_CODE
                ,SUM(0) AS TRX_AMT
                ,SUM(0) AS TAX_AMT
                ,SUM(REQUEST_AMT / 10000.0000) AS TTL_AMT
            FROM ${DB_BASE}.DWR_CBS_AR_LOG_REQUEST AS R
            WHERE R.TRANS_TYPE IN ('PMR','PBP')
            AND R.ENTRY_DATE = DATE '${DATE_DATE}'
            GROUP BY 1,2,3
            ) AS SRC
        ON TGT.COMP_CODE = SRC.COMP_CODE
        AND TGT.REQ_DATE = SRC.ENTRY_DATE
        WHERE RCPT_AMNT <> TTL_AMT
    ) A
")

# Validate 3/3
MSG="Failure 9999 : CHECK Cancel Payment (Postpaid) ?? Approved Including Batch Void (Postpaid) : SRC is not equal to TGT"
VALID_QUERY_3=$(echo "
    SELECT 
        CASE WHEN COUNT(*) <> 0 THEN THROW_ERROR('${MSG}')
            ELSE 'OK'
        END
    FROM
    (
        SELECT *
        FROM (
            SELECT 'Cancel Payment (Postpaid) ?? Approved Including Batch Void (Postpaid)' AS SCENARIO
                    ,COMP_CODE
                    ,TO_CHAR(REQ_DATE,'YYYY-MM-DD') AS REQ_DATE
                    ,SUM(RCPT_AMNT) AS RCPT_AMNT_EXC_VAT
                    ,SUM(RCPT_VAT) AS RCPT_VAT
                    ,SUM(RCPT_AMNT + RCPT_VAT) AS RCPT_AMNT
            FROM ${DB_OPR}.SBSCRBR_PMT_REVERSAL_UPD_11
            WHERE RCPT_STTS = 'F'
            AND REQ_DATE= DATE'${DATE_DATE}'
            GROUP BY 1,2,3
            ) AS TGT
        INNER JOIN (
            SELECT TO_CHAR( R.LAST_UPDATED_DATE,'YYYY-MM-DD') AS ENTRY_DATE
                ,'Reject' AS DOCUMENT_TYPE
                ,R.COMP_CD AS COMP_CODE
                ,SUM(0) AS TRX_AMT
                ,SUM(0) AS TAX_AMT
                ,SUM(REQUEST_AMT/10000.0000 ) AS TTL_AMT
            FROM ${DB_BASE}.DWR_CBS_AR_LOG_REQUEST AS R
            WHERE R.TRANS_TYPE IN ('PMR', 'PBP')
            AND R.LAST_UPDATED_DATE = DATE '${DATE_DATE}'
            AND status = 'F'
            GROUP BY 1,2,3
            ) AS SRC
        ON TGT.REQ_DATE = SRC.ENTRY_DATE
        AND SRC.COMP_CODE = TGT.COMP_CODE
        WHERE SRC.TTL_AMT <> TGT.RCPT_AMNT
    ) A
")

## declare an array variable
set -A arr_QUERY "${VALID_QUERY_1}" "${VALID_QUERY_2}" "${VALID_QUERY_3}"                      


## now loop through the above array
for EXEC_QUERY in "${arr_QUERY[@]}"
do
    echo "${EXEC_QUERY}"

    cmdSql=$(echo "${EXEC_QUERY}" | sed -z 's/\n/ /g')

    Result_Query=$(vsql -At -c "${cmdSql}" 2>&1 )

    RETURN_CODE=$?

    echo "Result_Query = [${Result_Query}]"

    sleep 1

    if [ ${RETURN_CODE} -ne 0 ]
    then
        echo "ERR: PreValidate is False"
        echo "ERR: $MSG"
        exit 1
        
    else
        echo "INF: PreValidate is Success"
    fi    
    echo "-------------------------------------------------------------"

done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
#ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#CheckFlag="N"
#fi

if [ ${CheckFlag} = "N" ]
then
    exit 1
fi

