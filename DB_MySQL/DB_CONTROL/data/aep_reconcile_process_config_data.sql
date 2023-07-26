INSERT INTO ${DB_CONTROL}.aep_reconcile_process_config (process_name, source_connection, source_sql, target_connection, target_sql, target_threshold_value_min_warning, target_threshold_value_min, target_threshold_value_max, target_threshold_value_max_warning, target_percent_avg_diff, target_percent_avg_diff_warning, target_percent_avg_periods, scenario_name, schedule_type, schedule_day, active_flag, last_update_by, update_dttm, config_id, notification_flag, owner_email, error_handling_html) VALUES('CMPGN_OB_NPS_RPRT_AUTO', NULL, '', 'VERTICA', 'SELECT NPS_SCORE FROM DTPVTA.OB_NPS_RPRT_AUTO WHERE ZONE_ITEM BETWEEN 0 AND 10 AND ZONE_EN = ''Nationwide''AND DATA_LVL = ''D'';', NULL, -2, 3, NULL, NULL, NULL, NULL, 'NPS Report Auto - CMPGN', 'D', 'ALL', 'Y', 'Naruebej H.', '2022-08-01 15:30:30', 426, 'Y', 'tawisa.yuthayanon@dtac.co.th;KanjanaKa@dtac.co.th;Theerarush@dtac.co.th;PorntipS@dtac.co.th;JutamasWo@dtac.co.th;thanid.thampaisarn@dtac.co.th;dtac-BI@dtac.co.th;VDGable14@dtac.co.th;TechMDTACAEP@TechMahindra.com', NULL);
INSERT INTO ${DB_CONTROL}.aep_reconcile_process_config (process_name,source_connection,source_sql,target_connection,target_sql,target_threshold_value_min_warning,target_threshold_value_min,target_threshold_value_max,target_threshold_value_max_warning,target_percent_avg_diff,target_percent_avg_diff_warning,target_percent_avg_periods,scenario_name,schedule_type,schedule_day,active_flag,last_update_by,update_dttm,notification_flag,owner_email,error_handling_html) VALUES 
('FIN_DAIL_DIGITAL_PROD','VERTICA','SELECT SUM(NO_OF_TRNS) AS NO_OF_TRNS
FROM DTPVTC.FINANCE_T_GAMING_DIGITAL_PROD_DAILY
WHERE DAY_ID BETWEEN DATE ''${DATE_DATE}''-10 AND DATE ''${DATE_DATE}''
AND DIGITAL_SRVC_ID IS NOT NULL
AND DIGITAL_MWB_GRP IS NOT NULL
AND COALESCE(REC_DELETED_FLAG,0) = 0;','VERTICA','SELECT SUM(CHRG_TXN_CNT)+SUM(RFND_TXN_CNT) AS NO_OF_TRNS
FROM DTPVTA.DAIL_DIGITAL_PROD
WHERE DAY_ID BETWEEN DATE ''${DATE_DATE}''-10 AND DATE ''${DATE_DATE}''
AND DIGITAL_PROD = ''Gaming Nation''
AND DIGITAL_MWB_GRP IS NOT NULL;',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'No. of Gaming Transaction','D','ALL','Y','Sunisa N.','2022-08-31 14:29:27','Y','TechMDTACAEP@TechMahindra.com','
<br>&emsp;&emsp;<b>Step to check and rerun process : </b>
<br>&emsp;&emsp;1) Check first rerun date as below SQL
<br>
<br>SELECT MIN(DAY_ID)
<br>FROM (
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM(NO_OF_TRNS) AS NO_OF_TRNS
<br>FROM  DTPVTC.FINANCE_T_GAMING_DIGITAL_PROD_DAILY AS GN 
<br>WHERE GN.DAY_ID  >= CURRENT_DATE -11
<br>AND   GN.DIGITAL_SRVC_ID IS NOT NULL
<br>AND   GN.DIGITAL_MWB_GRP IS NOT NULL
<br>AND   COALESCE(GN.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1
<br>MINUS
<br>SELECT DAY_ID,SUM(CHRG_TXN_CNT)+SUM(RFND_TXN_CNT) AS NO_OF_TRNS
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''Gaming Nation''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>)GN
<br>UNION ALL
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM(NO_OF_TRNS)  AS NO_OF_TRNS
<br>FROM  DTPVTC.FINANCE_T_SDP_DIGITAL_PROD_DAILY AS SDP
<br>WHERE SDP.DAY_ID  >= CURRENT_DATE -11
<br>AND   SDP.DIGITAL_PROD IN (''DOB'')
<br>AND   SDP.TRNS_TYPE IN (''APP_PPU'')
<br>AND   SDP.SBSCRPN_ID IS NOT NULL
<br>AND   COALESCE(SDP.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1
<br>MINUS
<br>SELECT DAY_ID,SUM(ABS(CHRG_TXN_CNT))-SUM(RFND_TXN_CNT) AS NO_OF_TRNS
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''DOB''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>) DPDP
<br>UNION ALL
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM((CASE WHEN CDR.REQUEST_TYPE = ''Refund'' THEN ABS(CDR.CHARGE_IN_MAIN_AMNT_EXVAT + CDR.CHARGE_IN_BONUS_AMNT_EXVAT) ELSE 0 END) + CDR.CHARGE_IN_BONUS_AMNT_EXVAT) AS CDR_AMT
<br>FROM   DTPVTC.FINANCE_T_USAGE_DIGITAL_PROD_DAILY AS CDR
<br>WHERE  CDR.DAY_ID >= CURRENT_DATE -11
<br>AND    CDR.SRVC_TYPE = ''Content''
<br>AND    CDR.DIGITAL_PROD IN (''DOB'')
<br>AND    COALESCE(CDR.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1 
<br>MINUS
<br>SELECT DAY_ID,SUM(BONUS_AMT)+SUM(RFND_AMT) AS CDR_AMT
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''DOB''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>) CDR
<br>) SRC;
<br>
<br>&emsp;&emsp;2) Rerun below process in order with data date from step 1) to current data date.
<br>&emsp;&emsp;&emsp;2.1) P_OB_DIGITAL_PROD_MISSING_D
<br>&emsp;&emsp;&emsp;     **STOP rerun : If found missing list from outbound process.
<br>&emsp;&emsp;&emsp;2.2) FIN_SNP_DAIL_DIGITAL_PROD_ACTY
<br>&emsp;&emsp;&emsp;2.3) FIN_DAIL_DIGITAL_PROD
<br>&emsp;&emsp;&emsp;2.4) FIN_DAIL_DIGITAL_PROD_SUMM
<br>&emsp;&emsp;&emsp;2.5) FIN_DAIL_DIGITAL_PROD_USER
');
INSERT INTO ${DB_CONTROL}.aep_reconcile_process_config (process_name,source_connection,source_sql,target_connection,target_sql,target_threshold_value_min_warning,target_threshold_value_min,target_threshold_value_max,target_threshold_value_max_warning,target_percent_avg_diff,target_percent_avg_diff_warning,target_percent_avg_periods,scenario_name,schedule_type,schedule_day,active_flag,last_update_by,update_dttm,notification_flag,owner_email,error_handling_html) VALUES 
('FIN_DAIL_DIGITAL_PROD','VERTICA','SELECT SUM(NO_OF_TRNS) AS NO_OF_TRNS
FROM DTPVTC.FINANCE_T_SDP_DIGITAL_PROD_DAILY AS SDP
WHERE SDP.DAY_ID BETWEEN DATE ''${DATE_DATE}''-10 AND DATE ''${DATE_DATE}''
AND SDP.DIGITAL_PROD IN (''DOB'')
AND SDP.TRNS_TYPE IN (''APP_PPU'')
AND SDP.SBSCRPN_ID IS NOT NULL
AND COALESCE(SDP.REC_DELETED_FLAG,0) = 0;','VERTICA','SELECT SUM(ABS(CHRG_TXN_CNT))-SUM(RFND_TXN_CNT) AS NO_OF_TRNS
FROM DTPVTA.DAIL_DIGITAL_PROD
WHERE DAY_ID BETWEEN DATE ''${DATE_DATE}''-10 AND DATE ''${DATE_DATE}''
AND DIGITAL_PROD = ''DOB'';',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'No. of DOB Transaction','D','ALL','Y','Sunisa N.','2022-08-31 14:29:27','Y','TechMDTACAEP@TechMahindra.com','
<br>&emsp;&emsp;<b>Step to check and rerun process : </b>
<br>&emsp;&emsp;1) Check first rerun date as below SQL
<br>
<br>SELECT MIN(DAY_ID)
<br>FROM (
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM(NO_OF_TRNS) AS NO_OF_TRNS
<br>FROM  DTPVTC.FINANCE_T_GAMING_DIGITAL_PROD_DAILY AS GN 
<br>WHERE GN.DAY_ID  >= CURRENT_DATE -11
<br>AND   GN.DIGITAL_SRVC_ID IS NOT NULL
<br>AND   GN.DIGITAL_MWB_GRP IS NOT NULL
<br>AND   COALESCE(GN.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1
<br>MINUS
<br>SELECT DAY_ID,SUM(CHRG_TXN_CNT)+SUM(RFND_TXN_CNT) AS NO_OF_TRNS
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''Gaming Nation''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>)GN
<br>UNION ALL
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM(NO_OF_TRNS)  AS NO_OF_TRNS
<br>FROM  DTPVTC.FINANCE_T_SDP_DIGITAL_PROD_DAILY AS SDP
<br>WHERE SDP.DAY_ID  >= CURRENT_DATE -11
<br>AND   SDP.DIGITAL_PROD IN (''DOB'')
<br>AND   SDP.TRNS_TYPE IN (''APP_PPU'')
<br>AND   SDP.SBSCRPN_ID IS NOT NULL
<br>AND   COALESCE(SDP.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1
<br>MINUS
<br>SELECT DAY_ID,SUM(ABS(CHRG_TXN_CNT))-SUM(RFND_TXN_CNT) AS NO_OF_TRNS
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''DOB''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>) DPDP
<br>UNION ALL
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM((CASE WHEN CDR.REQUEST_TYPE = ''Refund'' THEN ABS(CDR.CHARGE_IN_MAIN_AMNT_EXVAT + CDR.CHARGE_IN_BONUS_AMNT_EXVAT) ELSE 0 END) + CDR.CHARGE_IN_BONUS_AMNT_EXVAT) AS CDR_AMT
<br>FROM   DTPVTC.FINANCE_T_USAGE_DIGITAL_PROD_DAILY AS CDR
<br>WHERE  CDR.DAY_ID >= CURRENT_DATE -11
<br>AND    CDR.SRVC_TYPE = ''Content''
<br>AND    CDR.DIGITAL_PROD IN (''DOB'')
<br>AND    COALESCE(CDR.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1 
<br>MINUS
<br>SELECT DAY_ID,SUM(BONUS_AMT)+SUM(RFND_AMT) AS CDR_AMT
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''DOB''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>) CDR
<br>) SRC;
<br>
<br>&emsp;&emsp;2) Rerun below process in order with data date from step 1) to current data date.
<br>&emsp;&emsp;&emsp;2.1) P_OB_DIGITAL_PROD_MISSING_D
<br>&emsp;&emsp;&emsp;     **STOP rerun : If found missing list from outbound process.
<br>&emsp;&emsp;&emsp;2.2) FIN_SNP_DAIL_DIGITAL_PROD_ACTY
<br>&emsp;&emsp;&emsp;2.3) FIN_DAIL_DIGITAL_PROD
<br>&emsp;&emsp;&emsp;2.4) FIN_DAIL_DIGITAL_PROD_SUMM
<br>&emsp;&emsp;&emsp;2.5) FIN_DAIL_DIGITAL_PROD_USER
');
INSERT INTO ${DB_CONTROL}.aep_reconcile_process_config (process_name,source_connection,source_sql,target_connection,target_sql,target_threshold_value_min_warning,target_threshold_value_min,target_threshold_value_max,target_threshold_value_max_warning,target_percent_avg_diff,target_percent_avg_diff_warning,target_percent_avg_periods,scenario_name,schedule_type,schedule_day,active_flag,last_update_by,update_dttm,notification_flag,owner_email,error_handling_html) VALUES 
('FIN_DAIL_DIGITAL_PROD','VERTICA','
SELECT SUM(CASE WHEN CDR.REQUEST_TYPE = ''Refund'' THEN ABS(CDR.CHARGE_IN_MAIN_AMNT_EXVAT + CDR.CHARGE_IN_BONUS_AMNT_EXVAT) ELSE 0 END) + SUM(CDR.CHARGE_IN_BONUS_AMNT_EXVAT)
FROM DTPVTC.FINANCE_T_USAGE_DIGITAL_PROD_DAILY AS CDR
WHERE CDR.DAY_ID BETWEEN DATE ''${DATE_DATE}''-10 AND DATE ''${DATE_DATE}''
AND CDR.SRVC_TYPE = ''Content''
AND CDR.DIGITAL_PROD IN (''DOB'')
AND COALESCE(CDR.REC_DELETED_FLAG,0) = 0;','VERTICA','SELECT SUM(BONUS_AMT)+SUM(RFND_AMT) AS NO_OF_TRNS
FROM DTPVTA.DAIL_DIGITAL_PROD
WHERE DAY_ID BETWEEN DATE ''${DATE_DATE}''-10 AND DATE ''${DATE_DATE}''
AND DIGITAL_PROD = ''DOB'';',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'CDR Amount','D','ALL','Y','Sunisa N.','2022-08-31 14:29:27','Y','TechMDTACAEP@TechMahindra.com','
<br>&emsp;&emsp;<b>Step to check and rerun process : </b>
<br>&emsp;&emsp;1) Check first rerun date as below SQL
<br>
<br>SELECT MIN(DAY_ID)
<br>FROM (
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM(NO_OF_TRNS) AS NO_OF_TRNS
<br>FROM  DTPVTC.FINANCE_T_GAMING_DIGITAL_PROD_DAILY AS GN 
<br>WHERE GN.DAY_ID  >= CURRENT_DATE -11
<br>AND   GN.DIGITAL_SRVC_ID IS NOT NULL
<br>AND   GN.DIGITAL_MWB_GRP IS NOT NULL
<br>AND   COALESCE(GN.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1
<br>MINUS
<br>SELECT DAY_ID,SUM(CHRG_TXN_CNT)+SUM(RFND_TXN_CNT) AS NO_OF_TRNS
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''Gaming Nation''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>)GN
<br>UNION ALL
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM(NO_OF_TRNS)  AS NO_OF_TRNS
<br>FROM  DTPVTC.FINANCE_T_SDP_DIGITAL_PROD_DAILY AS SDP
<br>WHERE SDP.DAY_ID  >= CURRENT_DATE -11
<br>AND   SDP.DIGITAL_PROD IN (''DOB'')
<br>AND   SDP.TRNS_TYPE IN (''APP_PPU'')
<br>AND   SDP.SBSCRPN_ID IS NOT NULL
<br>AND   COALESCE(SDP.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1
<br>MINUS
<br>SELECT DAY_ID,SUM(ABS(CHRG_TXN_CNT))-SUM(RFND_TXN_CNT) AS NO_OF_TRNS
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''DOB''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>) DPDP
<br>UNION ALL
<br>SELECT DAY_ID
<br>FROM 
<br>(
<br>SELECT DAY_ID,SUM((CASE WHEN CDR.REQUEST_TYPE = ''Refund'' THEN ABS(CDR.CHARGE_IN_MAIN_AMNT_EXVAT + CDR.CHARGE_IN_BONUS_AMNT_EXVAT) ELSE 0 END) + CDR.CHARGE_IN_BONUS_AMNT_EXVAT) AS CDR_AMT
<br>FROM   DTPVTC.FINANCE_T_USAGE_DIGITAL_PROD_DAILY AS CDR
<br>WHERE  CDR.DAY_ID >= CURRENT_DATE -11
<br>AND    CDR.SRVC_TYPE = ''Content''
<br>AND    CDR.DIGITAL_PROD IN (''DOB'')
<br>AND    COALESCE(CDR.REC_DELETED_FLAG,0) = 0
<br>GROUP BY 1 
<br>MINUS
<br>SELECT DAY_ID,SUM(BONUS_AMT)+SUM(RFND_AMT) AS CDR_AMT
<br>FROM   DTPVTA.DAIL_DIGITAL_PROD
<br>WHERE  DAY_ID  >= CURRENT_DATE -11
<br>AND    DIGITAL_PROD = ''DOB''
<br>AND    DIGITAL_MWB_GRP IS NOT NULL
<br>GROUP BY 1
<br>) CDR
<br>) SRC;
<br>
<br>&emsp;&emsp;2) Rerun below process in order with data date from step 1) to current data date.
<br>&emsp;&emsp;&emsp;2.1) P_OB_DIGITAL_PROD_MISSING_D
<br>&emsp;&emsp;&emsp;     **STOP rerun : If found missing list from outbound process.
<br>&emsp;&emsp;&emsp;2.2) FIN_SNP_DAIL_DIGITAL_PROD_ACTY
<br>&emsp;&emsp;&emsp;2.3) FIN_DAIL_DIGITAL_PROD
<br>&emsp;&emsp;&emsp;2.4) FIN_DAIL_DIGITAL_PROD_SUMM
<br>&emsp;&emsp;&emsp;2.5) FIN_DAIL_DIGITAL_PROD_USER
');
