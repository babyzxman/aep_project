/*------------------------------------------------------------------------------
-- Script Name    : Export_DTN_NUM_RET.sql
-- Description    : export file to landing zone for XXX
-- Script Author  :
-- Created Date   : 
------------------------------------------------------------------------------*/

SELECT DTPVTB.SECUREACCESS('AlphaNumeric',T.SUBR_NUMB) AS SUBR_NUMB
FROM (
      SELECT X.SUBR_NUMB
      ,ROW_NUMBER() OVER(ORDER BY OPERATOR_FLAG DESC, XRANK ASC) AS ROW_NUMB
      FROM (  
                  SELECT 
                        T.*,
                        ROW_NUMBER() OVER(PARTITION BY OPERATOR_FLAG ORDER BY T.SWOF_DTTM ASC) AS XRANK
                  FROM 
                  (
                        SELECT
                              A.SUBR_NUMB,
                              A.SWOF_DTTM,
                              CASE
                                    WHEN A.MNPI_STTS IS NULL
                                    AND B.DTAC_FLAG = 'Y' THEN 'Y' /*DTAC*/
                                    ELSE 'N' /*OTHER*/
                              END OPERATOR_FLAG 
                        
                        FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS A
                        JOIN ${TGTVDB}.ODS_CCB_RD_TELP AS B 
                              ON
                                    A.SUBR_NUMB = B.TELP_NUMB
                                    AND A.BLPD_CODE = B.BLPD_CODE
                                    AND CAST(A.SWOF_DTTM AS DATE) = B.SWOF_DATE
                        JOIN (
                              SELECT
                                    *
                              FROM
                                    (
                                          SELECT
                                                SBSCRPN_STAT_RSN_SRC_CD , ROW_NUMBER() OVER(PARTITION BY SBSCRPN_STAT_RSN_SRC_CD
                                          ORDER BY
                                                SBSCRPN_STAT_RSN_CD DESC) AS ROW_NUMB
                                          FROM
                                                ${TGTVDB}.MAST_SBSCRPN_STAT_RSN
                                          WHERE
                                                SBSCRPN_STAT_RSN_CLASS_NM = 'Switch Off'
                                                AND SBSCRPN_STAT_RSN_ANLS_GRP_NM = 'CHURN'
                                                AND NOT (SBSCRPN_STAT_RSN_SRC_CD BETWEEN '5000' AND '5099')
                                                ---- Exclude port-out
                                                --   QUALIFY ROW_NUMBER() OVER(PARTITION BY SBSCRPN_STAT_RSN_SRC_CD ORDER BY SBSCRPN_STAT_RSN_CD DESC) = 1
                                    ) T
                                    WHERE
                                          T.ROW_NUMB = 1 
                              ) AS C 
                                    ON
                                          A.SWOF_RESN_CODE = C.SBSCRPN_STAT_RSN_SRC_CD
                        WHERE
                              A.SWOF_DTTM < DATE '${BUSINESSDATE}' - INTERVAL '91' DAY
                              AND B.SWOF_DATE < DATE '${BUSINESSDATE}' - INTERVAL '91' DAY
                              AND B.RETN_FLAG = 'Y'
                              AND B.ALLW_RUSE = 'N'
                              AND ( A.MNPI_STTS IS NOT NULL
                                    OR B.ASGN_RESN_CODE = '01'
                                    ---- Rocky project
                                    OR B.DTAC_FLAG = 'Y'
                                    ---- Y:DTAC, 1:DTN, N:Other
                                  )
                              AND B.COMP_CODE = '20'
                              ---- DTN
                  ) T	
      ) AS X
WHERE ( (OPERATOR_FLAG = 'Y' AND XRANK <= ((SELECT CRITERIA_VALUE FROM ${TGTVDB}.IM_DEF_MAST_CRITERIA WHERE CRITERIA_GROUP = 'DTN Number Return(Cap Max)') 
                                            * (SELECT CRITERIA_VALUE FROM ${TGTVDB}.IM_DEF_MAST_CRITERIA WHERE CRITERIA_GROUP = 'DTN Number Return(%From DTAC)') 
                                        )
        )
        OR OPERATOR_FLAG = 'N'
      )
-- QUALIFY ROW_NUMBER() OVER(ORDER BY OPERATOR_FLAG DESC, XRANK ASC) <= (SELECT CRITERIA_VALUE FROM ${TGTVDB}.IM_DEF_MAST_CRITERIA WHERE CRITERIA_GROUP = 'DTN Number Return(Cap Max)') 
) T 
WHERE T.ROW_NUMB <= (SELECT CRITERIA_VALUE FROM ${TGTVDB}.IM_DEF_MAST_CRITERIA WHERE CRITERIA_GROUP = 'DTN Number Return(Cap Max)') 
;