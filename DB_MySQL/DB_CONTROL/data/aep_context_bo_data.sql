UPDATE ${DB_CONTROL}.aepprod.aep_context_bo
SET  ctxval='INSERT INTO ~SCHEMAVR~.USERRPT002_START_MNTH_DTAC_DTN_RPT
SELECT
  ~SCHEMAVA~.FCT_NET_ADD_SUM.DT                                                       as DT,
  NVL(~SCHEMAVA~.FCT_NET_ADD_SUM.ACCT_TYPE_NM,'''')                                   as Account_Type_Name,
  CASE NVL(~SCHEMAVA~.FCT_NET_ADD_SUM.ACCT_CLASS_CD,''I'') WHEN ''I'' THEN ''Individual'' WHEN ''C'' THEN ''Corporate'' WHEN ''S'' THEN ''SME'' END as Account_Class_Name,
  CASE NVL(~SCHEMAVA~.FCT_NET_ADD_SUM.CORP_M2M,''0'') WHEN ''1'' THEN ''M2M'' WHEN ''0'' THEN ''not M2M'' END as Customer_Service_Type,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACTVN AS VARCHAR),'''')                         as Activation,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.PORT_IN AS VARCHAR),'''')                       as Port_In,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.PO2PP AS VARCHAR),'''')                         as Post_to_Pre,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.CLSE_CHURN AS VARCHAR),'''')                    as Closing_Churn,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.FRC_CHURN AS VARCHAR),'''')                     as Force_Churn,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.PORT_OUT AS VARCHAR),'''')                      as Port_Out,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.PP2PO AS VARCHAR),'''')                         as Pre_to_Post,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.INACT_SUB_PRE AS VARCHAR),'''')                 as Inactive_Sub_Prepaid,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.TRINET_PORT_IN AS VARCHAR),'''')                as DTN_Migration,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACTV_TELENOR AS VARCHAR),'''')                  as Active_Subscribers_Telenor_Incl_Special_SIM,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACTV_DTAC AS VARCHAR),'''')                     as Active_Subscribers_DTAC_Incl_Special_SIM,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACCU_INACT_SUB AS VARCHAR),'''')                as Accumulate_Inactive_Sub,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACTV_TELENOR_EXCL_SPCL_SIM AS VARCHAR),'''')    as Active_Subscribers_Telenor_Excl_Special_SIM,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACTV_DTAC_EXCL_SPCL_SIM AS VARCHAR),'''')       as Active_Subscribers_DTAC_Excl_Special_SIM,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACTV_DTAC_NBTC AS VARCHAR),'''')                as Active_Subscribers_DTAC_NBTC_Version,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.VOICE_SUBR_30D AS VARCHAR),'''')                as Voice_Subscribers_30_Days,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.VOICE_SUBR_90D AS VARCHAR),'''')                as Voice_Subscribers_90_Days,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.REACT_PRE AS VARCHAR),'''')                     as Reactive_Prepaid,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.INACT_OUT_PRE AS VARCHAR),'''')                 as Inactive_Out_Prepaid,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.ACTV_EXCL_SPCL_SIM AS VARCHAR),'''')            as Activation_Excl_Special_SIM,
  NVL(CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.COMP_NM AS VARCHAR),'''')                       as Company_Name,
  CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.MONTH_ID AS INT)                                    as Start_Month_ID,
  CAST(~SCHEMAVA~.FCT_NET_ADD_SUM.MONTH_ID AS INT)                                    as End_Month_ID,
  ''Net Add - Total (DTAC + DTN)''                                                    as Report_Category,
  CAST(TO_CHAR(~SCHEMAVA~.FCT_NET_ADD_SUM.DT,''YYYYMM'') || '''' AS VARCHAR)          as Data_Date,
  CURRENT_DATE                                                                        as Load_Date
FROM ~SCHEMAVA~.FCT_NET_ADD_SUM
WHERE CAST(TO_CHAR(~SCHEMAVA~.FCT_NET_ADD_SUM.DT,''YYYYMM'') AS VARCHAR) = TO_CHAR(TO_DATE(~DATEINTERVAL~,''YYYY-MM''), ''YYYYMM'')
'
WHERE region='BKK' and ctxarea='Business_Object' and ctxjob='USERRPT002_START_MNTH_DTAC_DTN_RPT' and  ctxkey='stgqry1' and remarks='step 1';
