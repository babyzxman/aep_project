/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_POP_003.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_USG_INCM_POP
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  DAIL_USG_INCM_POP
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USG_INCM_POP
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
#  1.0     Ugrite H.            2020-11-04         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
  --  
  --  --#VOL_CDR_ONNET_CBS_SUMM
  --  DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS_SUMM;
  --  
  --  CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS_SUMM
  --  ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
  --  WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
  --  STORED AS PARQUET AS
  --  (
  --  SELECT  ONNET.CALL_START_DT,
  --          ONNET.ACCS_METH_ID,
  --          ONNET.ACCS_METH_VAL,
  --  -- Voice ALL ONNET(DTAC+TRINET)
  --          SUM(CASE WHEN DCT.CALL_NATION = 'Domestic'
  --  			   AND DCT.CALL_TYPE_CAT = 'Voice'  THEN
  --                        1  ELSE      0
  --              END )                                                  AS DTAC_VC_CNT,
  --  
  --          SUM(CASE WHEN DCT.CALL_NATION = 'Domestic'
  --  				 AND DCT.CALL_TYPE_CAT = 'Voice'  THEN
  --                        ONNET.MD_DUR_TM ELSE      0
  --              END )                                                  AS DTAC_VC_DURN,
  --  -- SMS ALL ONNET(DTAC+TRINET)
  --         SUM(CASE WHEN DCT.CALL_NATION  <> 'Roaming'
  --  				AND DCT.CALL_TYPE_GRP = 'SMS'  THEN
  --                        1 ELSE      0
  --              END )                                                  AS DTAC_SMS_CNT,
  --  
  --  -- MMS ALL ONNET(DTAC+TRINET)
  --         SUM(CASE WHEN DCT.CALL_NATION  <> 'Roaming'
  --  				AND DCT.CALL_TYPE_GRP = 'MMS'  THEN
  --                        1 ELSE      0
  --              END )                                                  AS DTAC_MMS_CNT,
  --         0 AS DTAC_MMS_NBYTE, /* GAP in ABACUS */
  --  --TRINET
  --  -- Voice
  --          SUM(CASE WHEN DCT.CALL_NATION = 'Domestic' AND CO.CO_TYPE_SRC_CD = '20'
  --  			   AND DCT.CALL_TYPE_CAT = 'Voice'  THEN
  --                        1  ELSE      0
  --              END )                                                  AS TRINET_VC_CNT,
  --          SUM(CASE WHEN DCT.CALL_NATION = 'Domestic' AND CO.CO_TYPE_SRC_CD = '20'
  --  				 AND DCT.CALL_TYPE_CAT = 'Voice'  THEN
  --                        ONNET.MD_DUR_TM ELSE      0
  --              END )                                                  AS TRINET_VC_DURN,
  --  -- SMS
  --         SUM(CASE WHEN DCT.CALL_NATION  <> 'Roaming' AND CO.CO_TYPE_SRC_CD = '20'
  --  				AND DCT.CALL_TYPE_GRP = 'SMS'  THEN
  --                        1 ELSE      0
  --              END )                                                  AS TRINET_SMS_CNT,
  --  -- MMS
  --         SUM(CASE WHEN DCT.CALL_NATION  <> 'Roaming' AND CO.CO_TYPE_SRC_CD = '20'
  --  				AND DCT.CALL_TYPE_GRP = 'MMS'  THEN
  --                        1 ELSE      0
  --              END )                                                  AS TRINET_MMS_CNT,
  --         0 AS TRINET_MMS_NBYTE  /* GAP in ABACUS */
  --  
  --  FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS AS ONNET
  --  INNER JOIN ${DB_AGG}.DIM_CALL_TYPE  AS DCT
  --  	ON CAST(ONNET.USG_SRVC_PROD_ID as STRING) = DCT.USG_SRVC_PROD_ID
  --  LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO
  --  	ON ONNET.CO_PARTY_ID = CO.CO_TYPE_CD
  --  GROUP BY 1,2,3
  --  );
  --  
  --  REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS_SUMM;
  --  
  --  --#VOL_CDR_ONNET_SUMM
  --  DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_SUMM;
  --  
  --  CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_SUMM
  --  ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
  --  WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
  --  STORED AS PARQUET AS
  --  (
  --  SELECT  CALL_START_DT,
  --       ACCS_METH_ID,
  --       ACCS_METH_VAL,
  --  -- Voice
  --          SUM(DTAC_VC_CNT)  AS DTAC_VC_CNT,
  --          SUM(DTAC_VC_DURN ) AS DTAC_VC_DURN,
  --  -- SMS
  --         SUM(DTAC_SMS_CNT) AS DTAC_SMS_CNT,
  --  -- MMS
  --         SUM(DTAC_MMS_CNT ) AS DTAC_MMS_CNT,
  --         SUM(DTAC_MMS_NBYTE) AS DTAC_MMS_NBYTE,
  --  -- TRINET --
  --  -- Voice
  --          SUM(TRINET_VC_CNT)  AS TRINET_VC_CNT,
  --          SUM(TRINET_VC_DURN ) AS TRINET_VC_DURN,
  --  -- SMS
  --         SUM(TRINET_SMS_CNT) AS TRINET_SMS_CNT,
  --  -- MMS
  --         SUM(TRINET_MMS_CNT ) AS TRINET_MMS_CNT,
  --         SUM(TRINET_MMS_NBYTE) AS TRINET_MMS_NBYTE
  --  FROM ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_CBS_SUMM
  --  GROUP BY 1,2,3
  --  );
  --  
  --  REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_ONNET_SUMM;


