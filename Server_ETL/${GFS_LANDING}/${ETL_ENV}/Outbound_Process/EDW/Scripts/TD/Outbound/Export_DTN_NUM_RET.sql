/*------------------------------------------------------------------------------
-- Script Name    : Export_DTN_NUM_RET.sql
-- Description    : export file to landing zone for XXX
-- Script Author  :
-- Created Date   : 
-- 2024-01-31     Watcharin Ko.   SR165137 change switch off > 91 to 51 days 
-- 2024-02-13     Watcharin Ko.   SR169734 remove conditon SBSCRPN_STAT_RSN_ANLS_GRP_NM = 'CHURN'
--                                         add conditon DTAC_FLAG = '1' and LIVE_FLAG = 'N'
------------------------------------------------------------------------------*/

SELECT public.VoltageSecureAccess(B.SUBR_NUMB USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ) AS SUBR_NUMB
FROM (
      SELECT A.SUBR_NUMB,ROW_NUMBER() OVER(ORDER BY A.OPERATOR_FLAG DESC, A.XRANK ASC) AS ROW_NUMB
      FROM (
            SELECT
                 A.SUBR_NUMB
                ,A.SWOF_DTTM
                ,A.SWOF_RESN_CODE
                ,CASE WHEN A.MNPI_STTS IS NULL AND B.DTAC_FLAG = 'Y' THEN 'Y' /*Dtac*/ ELSE 'N' /*Other*/ END AS  OPERATOR_FLAG
                ,ROW_NUMBER() OVER(PARTITION BY CASE WHEN A.MNPI_STTS IS NULL AND B.DTAC_FLAG = 'Y' THEN 'Y' /*Dtac*/ ELSE 'N' /*Other*/ END ORDER BY A.SWOF_DTTM ASC) AS XRANK
            FROM ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AS A
            INNER JOIN ${DB_BASE}.DWR_CCB_RD_TELP AS B
            ON  A.SUBR_NUMB = B.TELP_NUMB
            AND A.BLPD_CODE = B.BLPD_CODE
            AND CAST(A.SWOF_DTTM AS DATE) = CAST(B.SWOF_DATE AS DATE)
            INNER JOIN ( 
                        SELECT SBSCRPN_STAT_RSN_SRC_CD
                        FROM  ${DB_AGG}.MAST_SBSCRPN_STAT_RSN
                        WHERE SBSCRPN_STAT_RSN_CLASS_NM = 'Switch Off'
                        -- AND   SBSCRPN_STAT_RSN_ANLS_GRP_NM = 'CHURN'
                        AND   NOT(SBSCRPN_STAT_RSN_SRC_CD BETWEEN '5000' AND '5099') /* Exclude Port-out */
                        GROUP BY 1
                       ) AS C
            ON A.SWOF_RESN_CODE = C.SBSCRPN_STAT_RSN_SRC_CD
            WHERE CAST(A.SWOF_DTTM AS DATE) < CAST(DATE '${BUSINESSDATE}' - INTERVAL '51' DAY AS DATE)
            AND   CAST(B.SWOF_DATE AS DATE) < CAST(DATE '${BUSINESSDATE}' - INTERVAL '51' DAY AS DATE)
            AND   B.RETN_FLAG = 'Y'
            AND   B.ALLW_RUSE = 'N'
            AND   B.LIVE_FLAG = 'N'
            AND   B.COMP_CODE = '20' /* DTN */
            AND ( A.MNPI_STTS IS NOT NULL
            OR    B.ASGN_RESN_CODE = '01' /* Rocky Project */
            OR    B.DTAC_FLAG IN ('Y','1') /* Y:Dtac, 1:DTN, N:Other */
                )
           ) AS A
          WHERE ( (A.OPERATOR_FLAG = 'Y' AND XRANK <= CAST((SELECT CRITERIA_VALUE FROM ${DB_BASE}.DEF_MAST_CRITERIA WHERE CRITERIA_GROUP = 'DTN Number Return(Cap Max)' ) * (SELECT CRITERIA_VALUE FROM DTPVTB.DEF_MAST_CRITERIA WHERE CRITERIA_GROUP = 'DTN Number Return(%From DTAC)') AS INT))
          OR      (A.OPERATOR_FLAG = 'N') )
     ) AS B
WHERE B.ROW_NUMB <= (SELECT CRITERIA_VALUE FROM ${DB_BASE}.DEF_MAST_CRITERIA WHERE CRITERIA_GROUP = 'DTN Number Return(Cap Max)') 
GROUP BY 1;

