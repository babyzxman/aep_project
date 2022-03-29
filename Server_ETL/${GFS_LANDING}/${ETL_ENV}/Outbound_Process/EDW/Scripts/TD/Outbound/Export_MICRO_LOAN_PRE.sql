------------------------------------------------------------------------------
-- Script Name    : Export_MICRO_LOAN_PRE.sql
-- Description    : To develop the system and service integrated with partner for customer identification and provide credit scoring to support micro loan service.
-- Script Author  : Khachornpop
-- Created Date   : 2019-03-20
------------------------------------------------------------------------------
/*PDUVRMN.MN_FIN_SCOR
COLUMN:
SCORE_GROUP (VARCHAR)  == > to keep Tier score
SCOR_VAR1 (DECIMAL) == > to keep AVG. Domestic Revenue 3 months*/


SELECT CUST_NUMB
    ,DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB)
    ,SCORE_GROUP
FROM (
    /*THIS SQL USE FOR EXPORT DATA*/
    SELECT MN_FIN_SCOR.CUST_NUMB::VARCHAR(50) CUST_NUMB
        ,TRIM(MN_FIN_SCOR.SUBR_NUMB) SUBR_NUMB
        ,TRIM(MN_FIN_SCOR.SCORE_GROUP) SCORE_GROUP
    FROM ${MN_TGTVDB}.MN_FIN_SCOR MN_FIN_SCOR /*DEUVRMN*/
    LEFT JOIN ${TGTVDB}.ODS_CCB_CS_CUST CS_CUST /*DEUVREDW*/
        ON MN_FIN_SCOR.CUST_NUMB = CS_CUST.CUST_NUMB
    LEFT JOIN ${DB_AGG}.ODS_CCB_CS_BLCS BLCS /*DEOVREDW*/
        ON CS_CUST.ID_NUMB = BLCS.BLCK_ID_NUMB
        AND CAST(Current_Date AS TIMESTAMP(0)) BETWEEN  BLCS.BLLS_DTTM AND COALESCE(UBKL_DTTM - INTERVAL '1' SECOND,TIMESTAMP'9999-12-31 23:59:59')
    WHERE MN_FIN_SCOR.PREDICTED_FLAG = 'G'
    AND MN_FIN_SCOR.KEY_MNTH = ${G_MNTH}
    AND MN_FIN_SCOR.ACCT_TYPE_NM = 'Prepaid'
    AND MN_FIN_SCOR.MODEL_TYPE = 'MICRO LOAN'
    AND MN_FIN_SCOR.SCORE_GROUP >= 0
    AND BLCS.BLCK_ID_NUMB  IS NULL

    UNION ALL

    /*THIS SQL USE FOR CHECK RECORDs, IF NO DATA SQL WILL ERROR 'division by zero'*/
    SELECT CASE WHEN 1/(CASE WHEN Sum(A.KEY_MNTH/${G_MNTH}) IS NULL THEN 0 ELSE 1 END ) = 1 THEN NULL ELSE 'a' end CUST_NUMB
    ,'dummy','dummy'
    FROM (SELECT KEY_MNTH
        FRoM ${MN_TGTVDB}.MN_FIN_SCOR
        WHERE KEY_MNTH = ${G_MNTH}) A
    WHERE KEY_MNTH = ${G_MNTH}
    )AAA
WHERE AAA.CUST_NUMB IS NOT NULL;
