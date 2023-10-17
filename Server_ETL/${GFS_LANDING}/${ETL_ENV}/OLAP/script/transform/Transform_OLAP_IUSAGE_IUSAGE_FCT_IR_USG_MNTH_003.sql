/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_FCT_IR_USG_MNTH_003.sql
#  Project              :  DTAC - AEP
#  Process name         :  FCT_IR_USG_MNTH
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  IUSAGE_FCT_IR_USG_MNTH
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPHTA.FCT_IR_USG_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Thanyalak S.            2020-11-10              Initial Version
#  2.0     Gun T.                  2021-02-17              Part data from FCT_IR_USG, Calendar month.
#  3.0     Nattawut K.             2023-10-09              Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/

-- VOL_FCT_IR_USG_MNTH 433
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_FCT_IR_USG_MNTH_CDR;

CREATE TABLE ${DB_STAGE}.IUSAGE_FCT_IR_USG_MNTH_CDR
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS
(SELECT CAST('${MONTH_LDATE}' AS VARCHAR(10)) AS DT 
      ,SUBR_ID
      ,SUBR_TYPE
      ,RMNG_OPTR_ID
      ,RMNG_CNTRY_CD
      ,RMNG_CNTRY_NM
      ,CAST(INCMNG_OUTGNG_IND AS VARCHAR(8)) AS INCMNG_OUTGNG_IND
      ,VAS_APPL_CD
      ,AIRTM_TYPE_CD
      ,USG_SRVC_PROD_ID
      ,CONTNT_ITEM_PROD_ID 
      ,APN_ID_VAL 
      ,OFFER_ID
      ,PROD_ID
      ,CAST('N/A' AS VARCHAR(3))   AS CYCL
      ,CAST('CDR' AS VARCHAR(6))   AS SRC
      ,CONTNT_APP_CD
      ,COMP_CD
      ,COMP_SHRT_NM
	  ,IMSI_NUM
      ,CAST(SUM(NO_OF_EVENTS) AS BIGINT)           AS NO_OF_EVENTS
      ,CAST(SUM(SUM_OF_CHRG_DUR) AS DECIMAL(38,4)) AS SUM_OF_CHRG_DUR
      ,CAST(SUM(SUM_OF_ACTL_DUR) AS DECIMAL(38,4)) AS SUM_OF_ACTL_DUR
      ,CAST(SUM(SUM_OF_MOU) AS BIGINT)             AS SUM_OF_MOU
      ,CAST(SUM(SUM_OF_CHRG_VOL) AS BIGINT)        AS SUM_OF_CHRG_VOL
      ,CAST(SUM(SUM_OF_ACTL_VOL) AS BIGINT)        AS SUM_OF_ACTL_VOL
      ,CAST(SUM(USG_REV) AS DECIMAL(38,4))         AS USG_REV
FROM  DTPHTA.FCT_IR_USG 
WHERE dt >= '${MONTH_FDATE}'
  AND dt <= '${MONTH_LDATE}'
  AND business_date >= '${MONTH_FDATE}'
  AND business_date <= '${NEXT_DATE_DATE[9]}' -- EOM + 9 Days.
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
);

