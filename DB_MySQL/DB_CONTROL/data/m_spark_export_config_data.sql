INSERT INTO m_spark_export_config (process_name,file_name,file_name_extension,control_active,control_name,control_name_extension,output_path,process_query,sla_date,path_format,create_by,create_date,update_by,update_date) VALUES 
('P_OB_CDR_DATA_D','DATA_YYYYMMDD.dat','.dat','N','DATA_YYYYMMDD.log','.log','/NFS_POOL/nfsedw114/VBR/CDR/DATA/',
'SELECT    SL.SUBR_ID      
        ,replace(to_Date(USG.NTWK_ACTY_START_DTTM),''-'',''/'') AS ACTY_START_DATE  
        ,SUBSTRING(CAST(USG.NTWK_ACTY_START_DTTM AS CHAR(19)),12,8) AS ACTY_START_TIME            
        ,'''' AS A_NUMBER      
        ,CALL_NATION
        ,USG.ORIGNG_CELL_SITE_ID   AS ORIGNG_SITE_ID      
        ,UPPER(MC.PCN_CODE) /* MC.CELLNAME */ AS CELLNAME      
        ,CAST(CAST(CASE WHEN   USG.DUR_UOM_CD = ''Second'' THEN CAST(USG.DUR_MEAS AS DECIMAL(18, 4)) / 60.0000      
              WHEN   USG.DUR_UOM_CD = ''Items''  THEN USG.DUR_MEAS  
              ELSE 0 END AS DECIMAL(18, 4)) AS VARCHAR(22)) AS MOU  
        ,CAST(USG.TTL_DATA_VOL_NUM AS VARCHAR(42)) AS VOL      
    FROM DTPHTC.USG_A_USAGE_DAILY USG          
    INNER JOIN DTPHTC.SBSCRPN_LOGIC  SL            
    ON  USG.CHRGD_SBSCRPN_ID = SL.CURR_SBSCRPN_ID          
    LEFT JOIN           
      /*  (       
          SELECT LAC, CI, CELLNAME           
          FROM (          
               SELECT CAST( LAC AS INTEGER ) AS LAC        
               ,CAST( CI  AS INTEGER)  AS CI       
               ,UPPER(PCN_CODE) AS CELLNAME      
               ,ROW_NUMBER() OVER (PARTITION BY LAC ,CI ORDER BY FILE_DATE DESC) AS RANK_NO      
               FROM dtphtb.dwr_nw_mast_cell_site    -- Import from vertica to impala      
               WHERE LAC <> -1 AND CI IS NOT NULL      
               )  CELL      
          WHERE RANK_NO = 1  ) AS MC          
    ON  CAST(SUBSTR(USG.ORIGNG_CELL_SITE_ID, 6,5) AS INTEGER) = MC.LAC          
    AND CAST(SUBSTR(USG.ORIGNG_CELL_SITE_ID, 11,5) AS INTEGER)= MC.CI  */
          dtphta.mast_cell_site AS MC
      ON USG.ORIGNG_CELL_SITE_ID = MC.CELL_ID	
    WHERE USG.data_dt BETWEEN date_add(to_timestamp(''@FILE_DATE@'',''yyyy-MM-dd''), -1 )
	and date_add(to_timestamp(''@FILE_DATE@'',''yyyy-MM-dd''), 1 )
	AND USG.ntwk_acty_start_dttm BETWEEN  ''@FILE_DATE@ 00:00:00'' AND ''@FILE_DATE@ 23:59:59''          
    AND (USG.NTWRK_ACTY_RERATED_IND = 0 or USG.NTWRK_ACTY_RERATED_IND is null)
    AND USG.CALL_NATION IN (''Domestic'',''International'')          
    AND USG.CALL_TYPE_GRP  = ''DATA''',1,'month','Saratch','2021-03-23 13:48:02','Saratch','2021-03-23 13:48:07')
,('P_OB_VOICE_INC_D','VOICE_INC_YYYYMMDD.dat','.dat','N','VOICE_INC_YYYYMMDD.log','.log','/NFS_POOL/nfsedw114/VBR/CDR/VOICE/','SELECT SL.SUBR_ID AS SUBR_ID
    ,replace(to_Date(USG.STARTTIME),''-'',''/'') AS ACTY_START_DATE  
    ,SUBSTRING(CAST(USG.STARTTIME AS CHAR(19)),12,8) AS ACTY_START_TIME   
    ,''''  AS A_NUMBER
    ,'''' AS  B_NUMBER
    ,''Voice'' AS CALL_TYPE_NM
    ,''Voice'' AS CALL_TYPE_GRP
    ,''Incoming'' AS DIRCTN_DESC
    , ''Domestic''  AS CALL_NATION
    ,'''' AS ORIGNG_SITE_ID
    ,UPPER(MC.PCN_CODE) /* MC.CELLNAME */ AS CELLNAME
    ,CAST(CAST((CAST(USG.DURATION AS DECIMAL(18, 4)) / 60.0000) AS DECIMAL(18, 4)) AS VARCHAR(22)) AS MOU
    ,'''' AS CHRG_MOU
FROM DTPHTO.DWO_MD_MTCDR_VOICE AS USG
INNER JOIN DTPHTC.SBSCRPN_LOGIC AS SL
ON   USG.BNUMBER = SL.msisdn  
 LEFT JOIN   
  /*  (
      SELECT  LAC, CI, CELLNAME   
      FROM (  
           SELECT CAST( LAC AS INTEGER ) AS LAC
           ,CAST( CI  AS INTEGER)  AS CI
           ,UPPER(PCN_CODE) AS CELLNAME
           ,ROW_NUMBER() OVER (PARTITION BY LAC ,CI ORDER BY FILE_DATE DESC) AS RANK_NO
           FROM dtphtb.dwr_nw_mast_cell_site    -- Import from vertica to impala
           WHERE LAC <> -1 AND CI IS NOT NULL
           )  CELL
      WHERE RANK_NO = 1  ) AS MC    
ON  CAST(USG.LAC AS INTEGER) = MC.LAC
AND CAST(USG.CELLID AS INTEGER) = MC.CI */
   dtphta.mast_cell_site AS MC
 ON USG.ORIGNG_CELL_SITE_ID = MC.CELL_ID	
WHERE USG.file_date_p BETWEEN date_add(to_timestamp(''@FILE_DATE@'',''yyyy-MM-dd''),-1)
and date_add(to_timestamp(''@FILE_DATE@'',''yyyy-MM-dd''), 1)
	AND USG.STARTTIME BETWEEN ''@FILE_DATE@ 00:00:00'' AND ''@FILE_DATE@ 23:59:59''
    AND   USG.EVENTTYPE IN (''MT'',''MTC'')
    and  (USG.STARTTIME BETWEEN SL.sbscrpn_start_dt AND SL.sbscrpn_end_dt)',1,'month','Saratch','2021-03-23 13:48:02','Saratch','2021-03-23 13:48:07')
,('P_OB_VOICE_OUT_D','VOICE_OUT_YYYYMMDD.dat','.dat','N','VOICE_OUT_YYYYMMDD.log','.log','/NFS_POOL/nfsedw114/VBR/CDR/VOICE/','SELECT    SL.SUBR_ID  
    ,replace(to_Date(USG.NTWK_ACTY_START_DTTM),''-'',''/'') AS ACTY_START_DATE        
    ,SUBSTRING(CAST(USG.NTWK_ACTY_START_DTTM AS CHAR(19)),12,8) AS ACTY_START_TIME        
    ,'''' AS A_NUMBER  
    ,''''  AS B_NUMBER  
    ,CASE WHEN USG.CALL_TYPE_CAT = ''CPA applications'' THEN USG.USG_SRVC_PROD_NM ELSE USG.CALL_TYPE_GRP  END AS CALL_TYPE_NM  
    ,CASE WHEN USG.CALL_TYPE_CAT IN (''Voice'', ''Non-voice'', ''Other applications'' ) THEN USG.CALL_TYPE_GRP ELSE ''CPA'' END  AS CALL_TYPE_GRP  
    ,  ''Outgoing''   AS DIRCTN_DESC   
    ,USG.CALL_NATION  AS CALL_NATION  
    ,USG.ORIGNG_CELL_SITE_ID   AS ORIGNG_SITE_ID  
    ,UPPER(MC.PCN_CODE) /* MC.CELLNAME */ AS CELLNAME  
    ,CAST(CAST(CASE WHEN   USG.DUR_UOM_CD = ''Second'' THEN CAST(USG.DUR_MEAS AS DECIMAL(18, 4)) / 60.0000  
          WHEN   USG.DUR_UOM_CD = ''Items''  THEN USG.DUR_MEAS
          ELSE 0 END AS DECIMAL(18, 4)) AS VARCHAR(22)) AS MOU
    ,CAST(CASE WHEN USG.DUR_UOM_CD = ''Second'' THEN  ROUND(USG.DUR_MEAS/60,0)  
          WHEN USG.DUR_UOM_CD = ''Items'' THEN CAST(USG.DUR_MEAS AS INTEGER)
          ELSE 0 END AS VARCHAR(22)) AS CHRG_MOU
FROM DTPHTC.USG_A_USAGE_DAILY USG      
INNER JOIN DTPHTC.SBSCRPN_LOGIC SL        
ON  USG.CHRGD_SBSCRPN_ID = SL.CURR_SBSCRPN_ID      
LEFT JOIN /*      
    (   
            SELECT LAC, CI, CELLNAME
                           FROM (
           SELECT CAST( LAC AS INTEGER ) AS LAC
           ,CAST( CI  AS INTEGER)  AS CI
           ,UPPER(PCN_CODE) AS CELLNAME
           ,ROW_NUMBER() OVER (PARTITION BY LAC ,CI ORDER BY FILE_DATE DESC) AS RANK_NO
           FROM  dtphtb.dwr_nw_mast_cell_site    -- Import from vertica to impala or create external table
           WHERE LAC <> -1 AND CI IS NOT NULL
           )  CELL  
      WHERE RANK_NO = 1  ) AS MC      
ON  CAST(SUBSTR(USG.ORIGNG_CELL_SITE_ID, 6,5) AS INTEGER) = MC.LAC      
AND CAST(SUBSTR(USG.ORIGNG_CELL_SITE_ID, 11,5) AS INTEGER)= MC.CI  */
   dtphta.mast_cell_site AS MC 
 ON USG.ORIGNG_CELL_SITE_ID = MC.CELL_ID	  
WHERE USG.data_dt BETWEEN date_add(to_timestamp(''@FILE_DATE@'',''yyyy-MM-dd''), -1 )
	and date_add(to_timestamp(''@FILE_DATE@'',''yyyy-MM-dd''), 1 )
AND USG.ntwk_acty_start_dttm BETWEEN ''@FILE_DATE@ 00:00:00'' AND ''@FILE_DATE@ 23:59:59''
AND USG.CALL_NATION in (''Domestic'',''International'')      
AND USG.CALL_TYPE_GRP  <> ''DATA''
AND USG.NTWK_ACTY_DIRCTN_CD  <>  ''2''
AND (USG.NTWRK_ACTY_RERATED_IND = 0 or USG.NTWRK_ACTY_RERATED_IND is null)',1,'month','Saratch','2021-03-23 13:48:02','Saratch','2021-03-23 13:48:07')
,('Test','Test_20210316.txt','.txt','','Test_20210316.log','.log','/PROD/EDW/OUTPUT/OUTBOUND/VBR_TEMP/TEST/','select file_name ,original_filename ,imei_numb ,file_id  from dtphto.dwo_md_usage_5g  where @FILE_DATE@ = @FILE_DATE@ limit 100',2,'','Saratch','2021-03-16 13:38:12','Saratch','2021-03-16 13:38:17')
;
