#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Check_ODS_Source.ksh                                            #
# Description    : Check existence of status file                                        #
# Parameter      : 1. TABLE_NAME                                                         #
#                  2. DATA_DATE                                                          #
# Create Date    : 31-AUG-2020                                                           #
# Author         : Puvadee I.                                                            #
# Usage          : Ebiz_OLAP_Check_ODS_Source.ksh <TABLE_NAME> <DATA_DATE>                    #
##########################################################################################

TABLE_NAME="${1}"
DATA_DATE="${2}"

###### Checking argument: TABLE_NAME ######
if [ -z "${TABLE_NAME}" ] ;then
    echo "Please check your argument TABLE_NAME:  Example use Ebiz_OLAP_Check_ODS_Source.ksh <TABLE_NAME> <DATA_DATE>"
    exit 8
fi
###### Checking argument: DATA_DATE ######
if [ -z "${DATA_DATE}" ] ;then
    echo "Please check your argument DATA_DATE:: Example use Ebiz_OLAP_Check_ODS_Source.ksh <TABLE_NAME> <DATA_DATE>"
    exit 8
fi

CHECK_DATE=$(date -d "${DATA_DATE}-1days" +'%Y%m%d')
echo "Search for ODS as of: ${CHECK_DATE}"

RUN_FLAG=$(mysql aepprod -h 10.94.166.92 -u aepprod -e "select
    (
        case
            when b.source_cnts = b.processed_cnts
            and b.rejected_cnts = 0 then 'Y'
            else 'N'
        end
    ) as completed_flag
from
    audit_tbl a
    inner join log_tbl b on a.execution_id = b.execution_id
    and a.file_name = b.filename
    inner join (
        select
            ctxval table_name,
            ctxjob feed_name
        from
            aep_context_t
        where
            ctxkey = 'odstable' 
    ) tbl on a.data_type = tbl.feed_name
where
    tbl.table_name = lower('${TABLE_NAME}')
    and b.jobname = 'VERTICA_MOVEMENT'
    and data_date = '${CHECK_DATE}'
order by
    a.process_start_date,
    b.start_dt" -B --skip-column-names
)

echo "####### DEBUG: RUN_FLAG: ${RUN_FLAG} #######"

if [ "${RUN_FLAG}" == "N" ] ;then
    echo "####### ERROR: Please complete run the previous date of ODS job first #######"
    exit 8
else
    echo "####### INFO: The previous job already completed ####### "
fi

