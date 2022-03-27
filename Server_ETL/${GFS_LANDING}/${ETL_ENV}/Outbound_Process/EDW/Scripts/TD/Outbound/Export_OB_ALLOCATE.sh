#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : EXPORT_OB_ALLOCATE.sh
# AUTHOR        : Naruebej H.
# CREATED DATE  : 2018-08-29
# USAGE         : EXPORT_OB_ALLOCATE.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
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

FUSR=`grep ^${HostName} ${TDENV}/EDW/CONF/TD/File_Transfer_Configuration.cfg | awk -F"|" '{print $3}`
FPSS=`grep ^${HostName} ${TDENV}/EDW/CONF/TD/File_Transfer_Configuration.cfg | awk -F"|" '{print $4}`


LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"



NFBUSINESSDATE=`echo "${BUSINESSDATE}" | tr -d '-'`
OUTBOUND_DATE=`Func_ShiftDate ${NFBUSINESSDATE} 1 YYYYMMDD`

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOG_FILE_EXPORT}
iecho "Change Date of Outbound file from ${NFBUSINESSDATE} To ${OUTBOUND_DATE}" | tee -a ${LOG_FILE_EXPORT}

FullFileName=`echo "${EXPORT_FILE}" | sed s/${NFBUSINESSDATE}/${OUTBOUND_DATE}/g`
EXPORT_FILE=${FullFileName}

Output_Dir=$(dirname "${FullFileName}")
Output_File=$(basename "${FullFileName}")

SCRIPT="SELECT A
      FROM (
      SELECT
              COALESCE(CAST(trim(a.card_numb) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(trim(case when b.actn_type is null then 'U' else b.actn_type end) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(trim(b.from_deal) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(trim(b.to_deal) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(case when b.crtd_dttm is null then a.last_chng_dttm else b.crtd_dttm end AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(trim(a.spcl_type) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric', a.telp_numb) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(trim(a.area_code) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(trim(a.deal_numb) AS VARCHAR(255)),'') AS A
              ,RANK() OVER (PARTITION BY A.CARD_NUMB ORDER BY B.CRTD_DTTM DESC) AS RANK_NUMB
      FROM ${DB_BASE}.DWR_CCB_RD_TELP AS A
      LEFT OUTER JOIN ${DB_ODS}.DIM_CCB_RD_TELP_ALTX AS B
      ON A.BLPD_CODE = B.BLPD_CODE
      AND A.TELP_NUMB = B.TELP_NUMB
      AND B.FILE_DATE = '${BUSINESSDATE}'
      -- LEFT OUTER JOIN (SELECT VLUE_CHAR FROM ${IMGVRDB}.IM_CCB_CS_DFPM
      LEFT OUTER JOIN (SELECT VLUE_CHAR FROM ${DB_AGG}.IM_CCB_CS_DFPM
                       WHERE DFPM_CODE IN ('AMPS_PMPT_DMDL','PCN_PMPT_DMDL') GROUP BY 1) AS C
      ON A.DEAL_NUMB = C.VLUE_CHAR
      WHERE A.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
      AND A.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
      AND (( B.CRTD_DTTM >= '${BUSINESSDATE} 00:00:00' AND B.CRTD_DTTM < '${BUSINESSDATE} 23:59:59') OR B.CRTD_DTTM IS NULL)
      AND TELP_TYPE='TEL'
      AND SPCL_TYPE = 'O5'
      AND ALLC_TYPE IN ('A','N')
      AND CARD_NUMB IS NOT NULL
      AND (CASE WHEN A.DEAL_NUMB IS NULL THEN '-1' ELSE COALESCE(B.TO_DEAL,A.DEAL_NUMB) END) = COALESCE(A.DEAL_NUMB,'-1')
      AND (CASE WHEN B.ACTN_TYPE IS NULL THEN 'U' ELSE B.ACTN_TYPE END <> 'U' OR C.VLUE_CHAR IS NULL)
      -- QUALIFY RANK() OVER (PARTITION BY A.CARD_NUMB ORDER BY B.CRTD_DTTM DESC) = 1
      ) T
      WHERE T.RANK_NUMB = 1

      UNION

      SELECT A
      FROM (
      SELECT
            COALESCE(CAST(TRIM(A.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(CASE WHEN B.ACTN_TYPE IS NULL THEN 'U' ELSE B.ACTN_TYPE END) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(B.FROM_DEAL) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(B.TO_DEAL) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(CASE WHEN B.CRTD_DTTM IS NULL THEN A.LAST_CHNG_DTTM ELSE B.CRTD_DTTM END AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(A.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.TELP_NUMB) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(A.AREA_CODE) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            ,RANK() OVER (PARTITION BY A.CARD_NUMB ORDER BY B.CRTD_DTTM DESC) AS RANK_NUMB
      FROM ${DB_BASE}.DWR_CCB_RD_TELP AS A
      LEFT OUTER JOIN ${DB_ODS}.DIM_CCB_RD_TELP_ALTX AS B
      ON A.BLPD_CODE = B.BLPD_CODE
      AND A.TELP_NUMB = B.TELP_NUMB
      AND B.FILE_DATE = '${BUSINESSDATE}'
      -- LEFT OUTER JOIN (SELECT VLUE_CHAR FROM ${IMGVRDB}.IM_CCB_CS_DFPM
      LEFT OUTER JOIN (SELECT VLUE_CHAR FROM ${DB_AGG}.IM_CCB_CS_DFPM
                       WHERE DFPM_CODE IN ('AMPS_PMPT_DMDL','PCN_PMPT_DMDL') GROUP BY 1) C
      ON A.DEAL_NUMB = C.VLUE_CHAR
      WHERE A.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
      AND A.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
      AND (( B.CRTD_DTTM >= '${BUSINESSDATE} 00:00:00' AND B.CRTD_DTTM < '${BUSINESSDATE} 23:59:59') OR B.CRTD_DTTM IS NULL)
      AND ALLC_TYPE IN ('A','N')
      AND CARD_NUMB IS NOT NULL
      AND (CASE WHEN A.DEAL_NUMB IS NULL THEN '-1' ELSE COALESCE(B.TO_DEAL,A.DEAL_NUMB) END) = COALESCE(A.DEAL_NUMB,'-1')
      AND (CASE WHEN B.ACTN_TYPE IS NULL THEN 'U' ELSE B.ACTN_TYPE END <> 'U' OR C.VLUE_CHAR IS NULL)
--      QUALIFY RANK() OVER (PARTITION BY A.CARD_NUMB ORDER BY B.CRTD_DTTM DESC) = 1
      ) T
      WHERE T.RANK_NUMB = 1

      -- For testing by G-Able
      UNION

      SELECT A
      FROM (
      SELECT
            COALESCE(CAST(TRIM(A.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(CASE WHEN B.ACTN_TYPE IS NULL THEN 'U' ELSE B.ACTN_TYPE END) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(B.FROM_DEAL) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(B.TO_DEAL) AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(CASE WHEN B.CRTD_DTTM IS NULL THEN A.LAST_CHNG_DTTM ELSE B.CRTD_DTTM END AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
            COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            ,RANK() OVER (PARTITION BY A.CARD_NUMB ORDER BY B.CRTD_DTTM DESC) AS RANK_NUMB
      -- FROM ${IMGVRDB}.IM_CCB_RD_CARD AS A
      FROM ${DB_BASE}.DWR_CCB_RD_CARD AS A
      -- LEFT OUTER JOIN ${IMGVRDB}.IM_CCB_RD_CARD_ALTX AS B
      LEFT OUTER JOIN (
					      SELECT
								ALTX.*,
								TELP.CARD_NUMB
							FROM
								${DB_ODS}.DIM_CCB_RD_TELP_ALTX ALTX
							JOIN ${DB_BASE}.DWR_CCB_RD_TELP TELP
							ON
								ALTX.TELP_NUMB = TELP.TELP_NUMB
							WHERE ALTX.FILE_DATE = '${BUSINESSDATE}') AS B
      ON A.CARD_NUMB = B.CARD_NUMB
      LEFT OUTER JOIN (SELECT VLUE_CHAR FROM ${IMGVRDB}.IM_CCB_CS_DFPM
                       WHERE DFPM_CODE IN ('AMPS_PMPT_DMDL','PCN_PMPT_DMDL') GROUP BY 1) AS C
      ON A.DEAL_NUMB = C.VLUE_CHAR
      WHERE ALLC_TYPE IN ('A','N')
      AND A.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
      AND A.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
      AND (( B.CRTD_DTTM >= '${BUSINESSDATE} 00:00:00' AND B.CRTD_DTTM < '${BUSINESSDATE} 23:59:59') OR B.CRTD_DTTM IS NULL)      
      AND (CASE WHEN A.DEAL_NUMB IS NULL THEN '-1' ELSE COALESCE(B.TO_DEAL,A.DEAL_NUMB) END) = COALESCE(A.DEAL_NUMB,'-1')
      AND (CASE WHEN B.ACTN_TYPE IS NULL THEN 'U' ELSE B.ACTN_TYPE END <> 'U' OR C.VLUE_CHAR IS NULL)
--      QUALIFY RANK() OVER (PARTITION BY A.CARD_NUMB ORDER BY B.CRTD_DTTM DESC) = 1
      AND A.CARD_NUMB NOT IN (SELECT A.CARD_NUMB
                              FROM ${DB_BASE}.DWR_CCB_RD_TELP AS A
                              LEFT OUTER JOIN ${DB_ODS}.DIM_CCB_RD_TELP_ALTX AS B
                              ON A.BLPD_CODE = B.BLPD_CODE
                              AND A.TELP_NUMB = B.TELP_NUMB
                              AND B.FILE_DATE = '${BUSINESSDATE}'
                              WHERE A.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                              AND A.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
                              AND ((B.CRTD_DTTM >= '${BUSINESSDATE} 00:00:00' AND B.CRTD_DTTM < '${BUSINESSDATE} 23:59:59') OR B.CRTD_DTTM IS NULL)
                              AND TELP_TYPE='TEL'
                              AND SPCL_TYPE = 'O5'
                              AND ALLC_TYPE IN ('A','N')
                              AND CARD_NUMB IS NOT NULL
                              AND (CASE WHEN A.DEAL_NUMB IS NULL THEN '-1' ELSE COALESCE(B.TO_DEAL,A.DEAL_NUMB) END) = COALESCE(A.DEAL_NUMB,'-1')

                              UNION

                              SELECT A.CARD_NUMB
                              FROM ${DB_BASE}.DWR_CCB_RD_TELP AS A
                              LEFT OUTER JOIN ${DB_ODS}.DIM_CCB_RD_TELP_ALTX AS B
                              ON A.BLPD_CODE = B.BLPD_CODE
                              AND A.TELP_NUMB = B.TELP_NUMB
                              AND B.FILE_DATE = '${BUSINESSDATE}'
                              WHERE A.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                              AND A.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
                              AND ((B.CRTD_DTTM >= '${BUSINESSDATE} 00:00:00' AND B.CRTD_DTTM < '${BUSINESSDATE} 23:59:59') OR B.CRTD_DTTM IS NULL)
                              AND ALLC_TYPE IN ('A','N')
                              AND CARD_NUMB IS NOT NULL
                              AND (CASE WHEN A.DEAL_NUMB IS NULL THEN '-1' ELSE COALESCE(B.TO_DEAL,A.DEAL_NUMB) END) = COALESCE(A.DEAL_NUMB,'-1')
                              )
      ) T
      WHERE T.RANK_NUMB = 1

UNION ALL

      SELECT *
      FROM (
            SELECT COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST(TRIM(A.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.TELP_NUMB) AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST(TRIM(A.AREA_CODE) AS VARCHAR(255)),'') || '|' ||
                   COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
            ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE (( CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                     AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                      OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND A.TELP_TYPE = 'TEL'
            AND A.SPCL_TYPE = 'O5'
            AND A.ALLC_TYPE IN ('A','N')
                        AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

            UNION

            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.TELP_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.AREA_CODE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
            ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE (( CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                     AND  CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59' )
                     OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND A.ALLC_TYPE IN ('A','N')
            AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

            UNION

            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_CARD AS A
            ON CSSB.CARD_NUMB = A.CARD_NUMB
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE A.ALLC_TYPE IN ('A','N')
            AND (( CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                   AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59' )
                   OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )
            AND CSSB.CARD_NUMB NOT IN (SELECT CSSB.CARD_NUMB
                                       FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS CSSB
                                       LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
                                       ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
                                       -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
                                       LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
                                                            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
                                       WHERE (( CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                                                AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59' )
                                                OR CSSB.LAST_CHNG_DTTM IS NULL )
                                       AND  A.TELP_TYPE='TEL'
                                       AND A.SPCL_TYPE = 'O5'
                                       AND A.ALLC_TYPE IN ('A','N')
                                       AND CSSB.CARD_NUMB IS NOT NULL
                                       AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

                                       UNION

                                       SELECT CSSB.CARD_NUMB
                                       FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS CSSB
                                       LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
                                       ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
                                       -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
                                       LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
                                       ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
                                       WHERE (( CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                                                AND  CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59' )
                                                OR CSSB.LAST_CHNG_DTTM IS NULL )
                                       AND A.ALLC_TYPE IN ('A','N')
                                       AND CSSB.CARD_NUMB IS NOT NULL
                                       AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )
                                      )
            ) AS TMP_ALLOCATE_PCN

UNION ALL

      SELECT *
      FROM (
            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.TELP_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.AREA_CODE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_SNGL AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
            ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE (( CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                     AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                     OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND A.TELP_TYPE='TEL'
            AND A.SPCL_TYPE = 'O5'
            AND A.ALLC_TYPE IN ('A','N')
            AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

            UNION

            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.TELP_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.AREA_CODE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_SNGL AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
            ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE (( CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                     AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                     OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND A.ALLC_TYPE IN ('A','N')
            AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

            UNION

            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_SNGL AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_CARD AS A
            ON CSSB.CARD_NUMB = A.CARD_NUMB
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM            
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE A.ALLC_TYPE IN ('A','N')
            AND ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                  AND  CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59' )
                  OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL')
            AND CSSB.CARD_NUMB NOT IN (SELECT CSSB.CARD_NUMB
                                       FROM ${TGTVDB}.ODS_CCB_CS_SUBR_SNGL AS CSSB
                                       LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP A
                                       ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
                                       -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
                                       LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM                                       
                                       ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
                                       WHERE ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                                               AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                                               OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND  A.TELP_TYPE='TEL'
            AND A.SPCL_TYPE = 'O5'
            AND A.ALLC_TYPE IN ('A','N')
            AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

            UNION

            SELECT CSSB.CARD_NUMB
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_SNGL CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP A
            ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                    AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                    OR CSSB.LAST_CHNG_DTTM IS NULL)
            AND A.ALLC_TYPE IN ('A','N')
            AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL'))
            ) AS TMP_ALLOCATE_SNGL

UNION ALL

      SELECT *
      FROM (
            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.TELP_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.AREA_CODE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_IEC CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP A
            ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                    AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                    OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND A.TELP_TYPE='TEL'
            AND A.SPCL_TYPE = 'O5'
            AND A.ALLC_TYPE IN ('A','N')
            AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

            UNION

            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.TELP_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.AREA_CODE) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_IEC AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
            ON (CSSB.SUBR_NUMB = A.TELP_NUMB
            AND CSSB.BLPD_CODE = A.BLPD_CODE)
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                    AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                    OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND A.ALLC_TYPE IN ('A','N')
            AND CSSB.CARD_NUMB IS NOT NULL
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )

            UNION

            SELECT
                  COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('A' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(CSSB.DEAL_NUMB) AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(CSSB.LAST_CHNG_DTTM AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                  COALESCE(CAST(TRIM(A.DEAL_NUMB) AS VARCHAR(255)),'') AS A
            FROM ${TGTVDB}.ODS_CCB_CS_SUBR_IEC AS CSSB
            LEFT JOIN ${DB_BASE}.DWR_CCB_RD_CARD AS A
            ON CSSB.CARD_NUMB = A.CARD_NUMB
            -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
            LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
            ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
            WHERE A.ALLC_TYPE IN ('A','N')
            AND ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                  AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59' )
                  OR CSSB.LAST_CHNG_DTTM IS NULL )
            AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' )
            AND CSSB.CARD_NUMB NOT IN (SELECT CSSB.CARD_NUMB
                                       FROM ${TGTVDB}.ODS_CCB_CS_SUBR_IEC AS CSSB
                                       LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
                                       ON (CSSB.SUBR_NUMB = A.TELP_NUMB
                                       AND CSSB.BLPD_CODE = A.BLPD_CODE)
                                       -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
                                       LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
                                       ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
                                       WHERE ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                                               AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59' )
                                               OR CSSB.LAST_CHNG_DTTM IS NULL )
                                       AND  A.TELP_TYPE='TEL'
                                       AND A.SPCL_TYPE = 'O5'
                                       AND A.ALLC_TYPE IN ('A','N')
                                       AND CSSB.CARD_NUMB IS NOT NULL
                                       AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL')

                                       UNION

                                       SELECT CSSB.CARD_NUMB
                                       FROM ${TGTVDB}.ODS_CCB_CS_SUBR_IEC AS CSSB
                                       LEFT JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS A
                                       ON (CSSB.SUBR_NUMB = A.TELP_NUMB AND CSSB.BLPD_CODE = A.BLPD_CODE)
                                       -- LEFT JOIN ${IMGVRDB}.IM_CCB_CS_DFPM AS DFPM
                                       LEFT JOIN ${DB_AGG}.IM_CCB_CS_DFPM AS DFPM
                                       ON CSSB.DEAL_NUMB = DFPM.VLUE_CHAR
                                       WHERE ((CSSB.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
                                               AND CSSB.LAST_CHNG_DTTM <= '${BUSINESSDATE} 23:59:59')
                                               OR CSSB.LAST_CHNG_DTTM IS NULL )
                                       AND A.ALLC_TYPE IN ('A','N')
                                       AND CSSB.CARD_NUMB IS NOT NULL
                                       AND DFPM.DFPM_CODE IN ('AMPS_PMPT_DMDL' , 'PCN_PMPT_DMDL' ))
            ) AS TMP_ALLOCATE_IEC
; "

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
   if [ ${RETURN_CODE} -ne 0 ]
   then
		iecho "ERR: Export file Fail" | tee -a ${LOG_FILE_EXPORT}
		iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOG_FILE_EXPORT}
		return 9
   else

		TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )
		ACTIVITY_COUNT=${TOTAL_ROWS}

		# Generate LOG file of Iport format
		# LOG_
		# [2018-08-23][15:29:47]

		IPORT_LOGFILE=`echo "LOG_${Output_File}" | tr '[:lower:]' '[:upper:]'`
		IPORT_LOGFILE="${Output_Dir}/${IPORT_LOGFILE}"
        #IPORT_LOGFILE="${Output_Dir}/LOG_${Output_File}"
		CUR_DTTM=`date +[%Y-%m-%d][%H:%M:%S]`

		iecho "Generate Iport Log file format " | tee -a ${LOG_FILE_EXPORT}
		iecho "       1 : ${IPORT_LOGFILE} " | tee -a ${LOG_FILE_EXPORT}

		echo "START${CUR_DTTM}" | tee -a ${LOG_FILE_EXPORT} > ${IPORT_LOGFILE}
		echo "===================================================" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
		echo "TEXT_NAME                              TOTAL_RECORD" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
		echo "===================================================" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
		printf "%-30s %+20s\n" ${Output_File} ${TOTAL_ROWS}        | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
		echo "===================================================" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
		echo "FINISH">> ${IPORT_LOGFILE}

		iecho "Generate Iport Log file successful " | tee -a ${LOG_FILE_EXPORT}
		iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOG_FILE_EXPORT}

		#CMDSQL=`echo "EXEC ${CTLMCDB}.CTLFW_REGISTER_EXTRACT('${CTL_ID}',${FILE_ID},'$(basename ${IPORT_LOGFILE})','',DATE'${BUSINESS_DATE}',DATE'$(date +%Y-%m-%d)',$(date +%M%H%S),$(date +%H%M%S),1,7);" `
        #
		#. ${MasterBteq} -db "${DB}" -md "command" -cm "${CMDSQL}" -lf "${LOG_FILE_EXPORT}"
        #
		#RETURN_CODE=$?
        #
		#if [ ${RETURN_CODE} -eq 0 ]
		#then
		#	iecho "INF: Register Extract Iport log File (${IPORT_LOGFILE}) Successful.                            " | tee -a ${LOG_FILE_EXPORT}
		#else
		#	iecho "ERR: Register Extract Iport log File (${TABLE_NAME}) Failed.                                " | tee -a ${LOG_FILE_EXPORT}
		#	iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOG_FILE_EXPORT}
		#	Func_ErrorExit 3007
		#fi
		FullFileName="${FullFileName} ${IPORT_LOGFILE}"
		return $?

 fi
