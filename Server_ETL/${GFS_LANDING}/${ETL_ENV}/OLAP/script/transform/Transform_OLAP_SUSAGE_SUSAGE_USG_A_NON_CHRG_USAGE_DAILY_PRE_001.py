#######################################################################
#  Script               :  Transform_OLAP_SUSAGE_SUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE_001.py
#  Project              :  DTAC - AEP
#  Process name     	:  IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE.sql 
#  Team                 :  BI
#  Developer        	:  Owat
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_NON_CHRG_USAGE_DAILY_PRE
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
#  1.0     Owat                   2021-08-17         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

from pyspark.context import SparkContext
from pyspark.sql.types import DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *
spark = SparkSession.builder.getOrCreate()
sc = spark.sparkContext
sc.setLogLevel('ERROR')
spark.conf.set('hive.exec.dynamic.partition', 'true')
spark.conf.set('hive.exec.dynamic.partition.mode', 'nonstrict')
spark.conf.set('spark.sql.autoBroadcastJoinThreshold', 100000000)


spark.sql('''
select 
 hr_key,dy_key,year_key,ntwrk_actvty_id,SBSCRPTN_ID,chrgd_msisdn,actvty_tmstmp,actvty_drtn,actvty_drtn_uom_cd,chrg_drtn,chrg_dur_uom_cd,actvty_typ_cd
,actvty_typ_dsc,usg_typ_cd,orgntng_nm,chrgd_subs_typ,orgntng_cellid,orgntng_imsi_nm,orgntng_imei_nm,orgntng_hme_ntwrk_oprtr_cd,spplmntry_offr_id,apn_id_val
,gprs_chrg_id,contnt_app_cd,ggsn_ip_addr,artm_typ,rtng_grp,usg_srvc_typ_cd,src_systm_cd,durn,RT_TYP_CD,RT_TYP_DSC,
process_name,fle_id,fle_dt 
from( 
select
ROW_NUMBER() OVER(PARTITION BY EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num  
	,cast(substr(cast(mud.call_strt_time as string),1,2) as int)	 as hr_key
	,cast(substr(mud.call_strt_date,9,2) as int)	 as dy_key
	,cast(substr(mud.call_strt_date,1,4) as int) 	 as year_key 
	,concat(coalesce(trim(mud.el_file_prefix),''),'_',coalesce(trim(cast(mud.subr_numb as string)),''),'_',coalesce(trim(mud.dial_digt),''),'_',
	 coalesce(trim(mud.call_strt_date),''),'_',coalesce(trim(cast(mud.call_strt_time as string)),''))  as ntwrk_actvty_id
	,lkp.skey_sub_id as SBSCRPTN_ID
	,mud.subr_numb as chrgd_msisdn 
	,concat(substr(mud.call_strt_date,1,4),substr(mud.call_strt_date,6,2),substr(mud.call_strt_date,9,2),cast(mud.call_strt_time as string))  
	   as actvty_tmstmp  
	,mud.md_durn	 as actvty_drtn
	,'Second'  as actvty_drtn_uom_cd
	,0	 as chrg_drtn
	,'Byte'	 as chrg_dur_uom_cd
	,2	 as actvty_typ_cd
	,'Non-Rated Usage'	 as actvty_typ_dsc 
	,'DATA'	 as usg_typ_cd 
	,mud.subr_numb as orgntng_nm
	,case when mud.el_file_prefix in ('134','139') then 'Prepaid' 
	 else 'Postpaid' 
	 end   as chrgd_subs_typ
	,case when substr((mud.orgt_swid),1,5) in ('52018','52005','52047') then orgt_swid  
		end  as orgntng_cellid    
	,mud.imsi_numb   as orgntng_imsi_nm
	,mud.imei_numb	 as orgntng_imei_nm 
	,1009	 as orgntng_hme_ntwrk_oprtr_cd  
	,NULL   as spplmntry_offr_id                                           
	,case when  mud.artm_type in (18790,20038) then 'www.dtac.co.th'
		when mud.artm_type in (18792,20040) then 'wap.djuice.co.th' end   as apn_id_val 
	,substr(mud.dial_digt,13,23)	  as gprs_chrg_id
	,case when mud.artm_type in  (18790,18792) then 7
		when mud.artm_type in (20038,20040) then 95  end  as contnt_app_cd 
	,substr(mud.dial_digt,1,12)	  as ggsn_ip_addr
	,mud.artm_type	 as artm_typ
	,mud.rating_group	 as rtng_grp 
	,case when mud.artm_type in (18790,18792) then 9921 
		when mud.artm_type in  (20038,20040) then 9923 
		when mud.artm_type in  (16789,19302) then 9920
		when mud.artm_type = 0 and mud.rating_group = '7' then 9921  
		when mud.artm_type = 0 and mud.rating_group = '95' then 9923 end    as usg_srvc_typ_cd   
	,'20' as src_systm_cd
	,mud.durn 
	,mud.rattype as RT_TYP_CD
	,case when mud.rattype=2 then '2G traffic'
		when mud.rattype in (1,3,4,5) then '3G traffic'
		when mud.rattype=6 then '4G traffic'
		else 'UNKNOWN'
	 end as RT_TYP_DSC	
	,mud.process_name    as process_name
	,mud.file_id	     as fle_id
	,mud.file_date	     as fle_dt
 from   
(select * from ${DB_ODS}.dwo_md_usage_data 
	where file_date_p='${DATE_DATE}'
	and RATING_GROUP <> '2' AND (ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (ARTM_TYPE = 0 AND RATING_GROUP IN ('7','95')))) mud 
left join (select msisdn_encr, start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date , skey_sub_id from ${DB_BASE}.dwl_primary_msisdn_lkp)  lkp 
on lkp.msisdn_encr = mud.subr_numb
and concat(replace(mud.call_strt_date,'-',''),replace(cast(mud.call_strt_time as varchar(30)),':','')) between 
replace(replace(replace(cast(lkp.start_date as varchar(30)),'-',''),':',''),' ','') and
replace(replace(replace(cast(lkp.end_date as varchar(30)),'-',''),':',''),' ','')
where mud.RATING_GROUP <> '2'
AND (mud.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (mud.ARTM_TYPE = 0 AND mud.RATING_GROUP IN ('7','95')))
)sub
where sub.row_num=1
''').registerTempTable('dwo_md_usage_data')



spark.sql('''
select  USG_SRVC_PROD_ID,
	CALL_NATION,
        DATA_CONNECTIVITY,
	USG_SRVC_PROD_NM,
	CALL_TYPE_CAT,
	CALL_TYPE_GRP,
	CALL_TYPE_SUB_GRP,
	DATA_CHRG_METH
From ${DB_BASE}.DWR_DIM_USG_SVC_TYPE
Where rcrd_end_dt='9999-12-31 23:59:59'
''').registerTempTable('DWR_DIM_USG_SVC_TYPE_NCHRG_PRE')

spark.sql('''
SELECT 
    to_timestamp(actvty_tmstmp,'yyyyMMddHHmmss') as NTWK_ACTY_START_DTTM,
    SBSCRPTN_ID AS CHRGD_SBSCRPN_ID,
    CHRGD_MSISDN AS CHRGD_ACCS_METH_ID,
    CHRGD_SUBS_TYP AS PRE_PST_NOW_PMT_CD,
    ORGNTNG_NM AS ORIGNG_SRVC_NUM_VAL,
    ORGNTNG_CELLID AS ORIGNG_CELL_SITE_ID,
    ORGNTNG_IMSI_NM AS ORIGNG_IMSI_NUM,
    ORGNTNG_IMEI_NM AS ORIGNG_IMEI_NUM,
    ORGNTNG_HME_NTWRK_OPRTR_CD AS ORIGNG_HM_NTWK_OPR_ID,
    GPRS_CHRG_ID AS GPRS_CHRG_ID,
    GGSN_IP_ADDR AS GGSN_IP_ADDR,
    1 AS CALL_TYPE_CD,
    Upper(USG_TYP_CD) AS SRVC_TYPE_CD,
    Case When COALESCE(B.CALL_NATION,'N/A') = 'International' Then 'IDD'
         When COALESCE(B.CALL_NATION,'N/A') = 'Roaming' Then 'IR'
            Else 'Domestic'
    End AS CALL_SRVC_TYPE_CD,
    B.USG_SRVC_PROD_NM AS USG_SRVC_PROD_NM,
    B.CALL_TYPE_CAT AS CALL_TYPE_CAT,
    B.CALL_TYPE_GRP AS CALL_TYPE_GRP,
    B.CALL_TYPE_SUB_GRP AS CALL_TYPE_SUB_GRP,
    B.DATA_CHRG_METH AS DATA_CHRG_METH,
    ARTM_TYP AS ARTM_TYPE,
    APN_ID_VAL AS APN_ID_VAL,
    CONTNT_APP_CD AS CONTNT_APP_CD,
    RT_TYP_CD AS RAT_TYPE_CD,
    1 AS NCALL,
    COALESCE(ACTVTY_DRTN,0) AS DUR_MEAS,
    ACTVTY_DRTN_UOM_CD AS DUR_UOM_CD,
    COALESCE(CHRG_DRTN,0) AS CHRG_DUR_MEAS,
    CHRG_DUR_UOM_CD AS CHRG_DUR_UOM_CD,
    COALESCE(DURN,0)  AS TTL_DATA_VOL_NUM,
    USG_SRVC_TYP_CD AS USG_SRVC_PROD_ID,
    SRC_SYSTM_CD AS COMP_CD,
    FLE_DT AS FILE_DT,
    PROCESS_NAME,
    ${EXECUTION_ID} AS EXECUTION_ID,
    NULL AS TRMNTNG_NM,
    CAST(A.NTWRK_ACTVTY_ID AS VARCHAR(100)),
    CAST(NULL AS STRING) AS TRMNG_ACCS_METH_ID,
    NULL AS TRMNG_SBSCRPN_ID,
    HR_KEY AS HR,
    B.CALL_NATION,
    B.DATA_CONNECTIVITY
FROM dwo_md_usage_data    AS A
LEFT JOIN DWR_DIM_USG_SVC_TYPE_NCHRG_PRE AS B
    ON A.USG_SRVC_TYP_CD = B.USG_SRVC_PROD_ID
''').registerTempTable('USG_A_NON_CHRG_USAGE_DAILY_DTA_PRE')


spark.sql('''
select 
hr_key,dy_key,year_key,ntwrk_actvty_id,sbscrptn_id,chrgd_msisdn,actvty_tmstmp,actvty_drtn,actvty_drtn_uom_cd,chrg_drtn
,chrg_dur_uom_cd,actvty_typ_cd,actvty_typ_dsc,usg_typ_cd,call_drctn_typ_cd,call_drctn_typ_dsc,orgntng_nm,chrgd_subs_typ
,trmntng_nm,orgntng_cellid,orgntng_imsi_nm,orgntng_imei_nm,call_drtn_bnd_cd,dialld_nm,orgntng_hme_ntwrk_oprtr_cd,trmntng_hme_ntwrk_oprtr_cd
,artm_typ,usg_srvc_typ_cd,src_systm_cd,process_name,fle_id ,fle_dt   
	from (
select
ROW_NUMBER() OVER(PARTITION BY EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGIT, CALL_STRT_DATE, CALL_STRT_TIME 
ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_SWID, TERM_CELL_ID, MD_DURN, 
DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CALL_FRWD_RESN, CDR_CLSE_RESN, TERM_OPER, TERM_AREA, CDR_STTS, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num,
cast(substr(cast(muf.call_strt_time as string),1,2)	as int)   as hr_key
	,cast(substr(muf.call_strt_date,9,2) as int)	 as dy_key
	,cast(substr(muf.call_strt_date,1,4) as int) 	 as year_key
	, concat(coalesce(trim(muf.el_file_prefix),''),'_',coalesce(trim(cast(muf.subr_numb as string)),''),'_',coalesce(trim(muf.dial_digit),''),'_',
	  coalesce(trim(cast(muf.call_strt_date  as string)) ,''),'_',coalesce(trim(cast(muf.call_strt_time as string)),''))     as ntwrk_actvty_id  
	  ,lkp.skey_sub_id as SBSCRPTN_ID
	,cast(muf.subr_numb as string )      as chrgd_msisdn
	/*,date_format(muf.call_strt_date,'yyyymmdd') + substr(muf.call_strt_time,1,2)   as actvty_tmstmp*/
	,concat(substr(muf.call_strt_date,1,4),substr(muf.call_strt_date,6,2),substr(muf.call_strt_date,9,2),cast(muf.call_strt_time as string))  as actvty_tmstmp 
	,case when muf.el_file_prefix in ('120','121','125','126') then 1 else muf.md_durn
	end     as actvty_drtn		
	,case when muf.el_file_prefix in ('120','121','125','126') then 'Items' else 'Second'
	end     as actvty_drtn_uom_cd
	,case when muf.el_file_prefix in ('120','121','125','126') then 1 else muf.md_durn 
	end    as chrg_drtn
	,case when muf.el_file_prefix in ('120','121','125','126') then 'Items' else 'Second'
	end    as chrg_dur_uom_cd 
	,2      as actvty_typ_cd
	,'Non-Rated Usage'      as actvty_typ_dsc
	,case when muf.el_file_prefix in ('120','121','125', '126') then 'SMS' else 'Voice'
	end     as usg_typ_cd
	,1      as call_drctn_typ_cd
	,'MO'     as call_drctn_typ_dsc
	,cast(muf.subr_numb as string)   as orgntng_nm
	,case when muf.el_file_prefix in ('120','121','125', '126', '991', '992', '035', '175', '176') then 'Prepaid' else 'Postpaid'  
	end     as chrgd_subs_typ
	,muf.dial_digit   as trmntng_nm
	,case when substr((muf.orgt_swid),1,5) in ('52018','52005','52047') then muf.orgt_swid 
	end     as orgntng_cellid
	,muf.imsi_numb     as orgntng_imsi_nm
	,muf.imei_numb     as orgntng_imei_nm
	,NULL      as call_drtn_bnd_cd
	,muf.dial_digit     as dialld_nm
	,1009    as orgntng_hme_ntwrk_oprtr_cd
	,1303     as trmntng_hme_ntwrk_oprtr_cd
	,muf.artm_type    as artm_typ
	,case when el_file_prefix in ('120','121','125','126') then '9930' else '1108'
	end     as usg_srvc_typ_cd
	,'20'    as src_systm_cd 
	,muf.process_name    as process_name
	,muf.file_id    as fle_id 
	,muf.file_date    as fle_dt

 from  
(select * from ${DB_ODS}.dwo_md_usage_free 
	where file_date_p='${DATE_DATE}'
    and cast(el_file_prefix as string) not in ('125','126','120','121')) muf 
left join (select msisdn_encr, start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date , skey_sub_id from ${DB_BASE}.dwl_primary_msisdn_lkp)  lkp 
on lkp.msisdn_encr = cast(muf.subr_numb as string) 
and concat(replace(muf.call_strt_date,'-',''),replace(cast(muf.call_strt_time as string),':','')) between 
replace(replace(replace(cast(lkp.start_date as string),'-',''),':',''),' ','') and
replace(replace(replace(cast(lkp.end_date as string),'-',''),':',''),' ','')
where cast(muf.el_file_prefix as string) not in ('125','126','120','121') 
 )sub
where sub.row_num=1 
''').registerTempTable('dwo_md_usage_free')

spark.sql('''
select 
hr_key,dy_key,year_key,ntwrk_actvty_id,sbscrptn_id,chrgd_msisdn,actvty_tmstmp,actvty_drtn,actvty_drtn_uom_cd,chrg_drtn,chrg_dur_uom_cd,actvty_typ_cd
,actvty_typ_dsc,usg_typ_cd,call_drctn_typ_cd,call_drctn_typ_dsc,orgntng_nm,chrgd_subs_typ,trmntng_nm,orgntng_cellid,orgntng_imsi_nm,orgntng_imei_nm
,call_drtn_bnd_cd,dialld_nm,orgntng_hme_ntwrk_oprtr_cd,trmntng_hme_ntwrk_oprtr_cd,artm_typ,usg_srvc_typ_cd,src_systm_cd,process_name
,fle_id,fle_dt
from
(
select 
ROW_NUMBER() OVER(PARTITION BY EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGIT, CALL_STRT_DATE, CALL_STRT_TIME  
ORDER BY RCRD_TYPE ,SUBR_NUMB,IMSI_NUMB ,IMEI_NUMB ,ARTM_TYPE ,APPL_ID ,ORGT_SWID ,ORGT_CELL_ID ,TERM_SWID ,TERM_CELL_ID ,DIAL_DIGIT 
,CALL_STRT_DATE,CALL_STRT_TIME ,IN_SRVC_ID ,IN_TRFF_ID ,SCP_NUMB ,MD_DURN ,ACTL_PRCE ,CURR_BLNC_AMNT ,BONS_BLNC_AMT ,ACCT_ID ,
CDR_SEQN_NUMB ,DCC_FLAG ,CDR_STTS ,EL_FILE_PREFIX,FILE_SEQUENCE ,FILE_RCRD_SEQN ASC) as row_num
,cast(substr(cast(ivr.call_strt_time as string),1,2)	as int)	   as hr_key 
,cast(substr(ivr.call_strt_date,9,2) as int)	 as dy_key
,cast(substr(ivr.call_strt_date,1,4) as int) 	 as year_key 
,concat(COALESCE(TRIM(ivr.EL_FILE_PREFIX),''),'_',COALESCE(TRIM(ivr.SUBR_NUMB),''),'_',COALESCE(TRIM(ivr.DIAL_DIGIT),''),'_',COALESCE(TRIM(ivr.CALL_STRT_DATE),''),'_',COALESCE(cast(ivr.CALL_STRT_TIME as string),'')) as ntwrk_actvty_id
,lkp.skey_sub_id as SBSCRPTN_ID
,ivr.subr_numb as CHRGD_MSISDN
,concat(substr(ivr.call_strt_date,1,4),substr(ivr.call_strt_date,6,2),substr(ivr.call_strt_date,9,2),cast(ivr.call_strt_time as string))  as actvty_tmstmp
,ivr.md_durn as actvty_drtn
,'Second' as actvty_drtn_uom_cd
,ivr.md_durn as CHRG_DRTN
,'Second' as CHRG_DUR_UOM_CD
,2 as ACTVTY_TYP_CD
,'Non-Rated Usage' as ACTVTY_TYP_DSC
,'Voice' as USG_TYP_CD
,1 as CALL_DRCTN_TYP_CD
,'MO' as CALL_DRCTN_TYP_DSC
,ivr.subr_numb as ORGNTNG_NM
,'Prepaid' as CHRGD_SUBS_TYP
,ivr.DIAL_DIGIT as TRMNTNG_NM
,case when SUBSTR(ORGT_SWID,1,5) IN ('52018','52005','52047') THEN ORGT_SWID
end as ORGNTNG_CELLID
,ivr.IMSI_NUMB as ORGNTNG_IMSI_NM
,ivr.IMEI_NUMB as ORGNTNG_IMEI_NM
,null as call_drtn_bnd_cd
,ivr.dial_digit as dialld_nm
,1009 as orgntng_hme_ntwrk_oprtr_cd
,1303 as trmntng_hme_ntwrk_oprtr_cd
,ivr.artm_type    as artm_typ
,'1108' as usg_srvc_typ_cd
,'20'    as src_systm_cd 
,ivr.process_name    as process_name
,ivr.file_id    as fle_id 
,ivr.file_date    as fle_dt
from 
(select * from ${DB_ODS}.DWO_MD_USAGE_IVR
	where file_date_p= '${DATE_DATE}'
    and EL_FILE_PREFIX IN ('080','081')
	and cast(el_file_prefix as string) not in ('125','126','120','121')) ivr
left join (select msisdn_encr, start_date - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date, skey_sub_id from ${DB_BASE}.dwl_primary_msisdn_lkp)  lkp 
on lkp.msisdn_encr = ivr.subr_numb
and concat(replace(ivr.call_strt_date,'-',''),replace(cast(ivr.call_strt_time as string),':','')) between 
replace(replace(replace(cast(lkp.start_date as string),'-',''),':',''),' ','') 
and
replace(replace(replace(cast(lkp.end_date as string),'-',''),':',''),' ','')
)sub
where sub.row_num=1
''').registerTempTable('dwo_md_usage_ivr')


spark.sql(
'''
SELECT
to_timestamp(actvty_tmstmp,'yyyyMMddHHmmss') AS NTWK_ACTY_START_DTTM,
SBSCRPTN_ID AS CHRGD_SBSCRPN_ID,
CHRGD_MSISDN AS CHRGD_ACCS_METH_ID,
CHRGD_SUBS_TYP AS PRE_PST_NOW_PMT_CD,
ORGNTNG_NM AS ORIGNG_SRVC_NUM_VAL,
ORGNTNG_CELLID AS ORIGNG_CELL_SITE_ID,
ORGNTNG_IMSI_NM AS ORIGNG_IMSI_NUM,
ORGNTNG_IMEI_NM AS ORIGNG_IMEI_NUM,
ORGNTNG_HME_NTWRK_OPRTR_CD AS ORIGNG_HM_NTWK_OPR_ID,
NULL AS GPRS_CHRG_ID,
NULL AS GGSN_IP_ADDR,
NULL AS CALL_TYPE_CD,
Upper(USG_TYP_CD) AS SRVC_TYPE_CD,
Case When COALESCE(B.CALL_NATION,'N/A') = 'International' Then 'IDD'
     When COALESCE(B.CALL_NATION,'N/A') = 'Roaming' Then 'IR'
     Else 'Domestic'
End AS CALL_SRVC_TYPE_CD,
B.USG_SRVC_PROD_NM AS USG_SRVC_PROD_NM,
B.CALL_TYPE_CAT AS CALL_TYPE_CAT,
B.CALL_TYPE_GRP AS CALL_TYPE_GRP,
B.CALL_TYPE_SUB_GRP AS CALL_TYPE_SUB_GRP,
B.DATA_CHRG_METH AS DATA_CHRG_METH,
ARTM_TYP AS ARTM_TYPE,
NULL AS APN_ID_VAL,
NULL AS CONTNT_APP_CD,
NULL AS RAT_TYPE_CD,
1 AS NCALL,
COALESCE(ACTVTY_DRTN,0) AS DUR_MEAS,
ACTVTY_DRTN_UOM_CD AS DUR_UOM_CD,
COALESCE(CHRG_DRTN,0) AS CHRG_DUR_MEAS,
CHRG_DUR_UOM_CD AS CHRG_DUR_UOM_CD,
0 AS TTL_DATA_VOL_NUM,
USG_SRVC_TYP_CD AS USG_SRVC_PROD_ID,
SRC_SYSTM_CD AS COMP_CD,
FLE_DT AS FILE_DT,
PROCESS_NAME ,
${EXECUTION_ID} AS EXECUTION_ID,
NULL AS TRMNTNG_NM,
CAST(A.NTWRK_ACTVTY_ID AS VARCHAR(100)),
CAST(TRMNTNG_NM AS VARCHAR(100)) AS TRMNG_ACCS_METH_ID,
G.SKEY_SUB_ID AS TRMNG_SBSCRPN_ID,
HR_KEY AS HR,
B.CALL_NATION,
B.DATA_CONNECTIVITY
From 
(
select * from dwo_md_usage_free
union all
select * from dwo_md_usage_ivr
 ) as A
Left Join DWR_DIM_USG_SVC_TYPE_NCHRG_PRE as B
   on A.USG_SRVC_TYP_CD = B.usg_srvc_prod_id
Left Join ${DB_BASE}.DWL_PRIMARY_MSISDN_LKP as G
   on A.TRMNTNG_NM = G.MSISDN_ENCR
  and A.ACTVTY_TMSTMP between G.START_DATE and G.END_DATE
  and A.TRMNTNG_NM IS NOT NULL
''').registerTempTable('USG_A_NON_CHRG_USAGE_DAILY_VCE_PRE')




spark.sql('''
select 
hr_key,dy_key,year_key,ntwrk_actvty_id,SBSCRPTN_ID,chrgd_msisdn,actvty_tmstmp,actvty_drtn,actvty_drtn_uom_cd,chrg_drtn,chrg_dur_uom_cd,actvty_typ_cd
,actvty_typ_dsc,usg_typ_cd,call_drctn_typ_cd,call_drctn_typ_dsc,usg_sb_typ_cd,orgntng_nm,chrgd_subs_typ,trmntng_nm,orgntng_cellid,orgntng_imsi_nm
,orgntng_imei_nm,call_drtn_bnd_cd,dialld_nm,orgntng_hme_ntwrk_oprtr_cd,trmntng_hme_ntwrk_oprtr_cd,artm_typ,usg_srvc_typ_cd,src_systm_cd,process_name
,fle_id,fle_dt 
from
(
select 
ROW_NUMBER() OVER(PARTITION BY EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGIT, CALL_STRT_DATE, CALL_STRT_TIME  ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_SWID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CALL_FRWD_RESN, CDR_CLSE_RESN, TERM_OPER, TERM_AREA, CDR_STTS, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
	,cast(substr(cast(muf.call_strt_time as string),1,2)	as int)			as hr_key 
	,cast(substr(muf.call_strt_date,9,2) as int)	as dy_key
	,cast(substr(muf.call_strt_date,1,4) as int) 	as year_key
	, concat(coalesce(trim(muf.el_file_prefix),''),'_',coalesce(trim(cast(muf.subr_numb as string)),''),'_',coalesce(trim(muf.dial_digit),''),'_',
		coalesce(trim(cast(muf.call_strt_date  as string)) ,''),'_',
		coalesce(trim(cast(muf.call_strt_time as string)),'')   )  	as  ntwrk_actvty_id  
	,lkp.skey_sub_id as SBSCRPTN_ID	
	,cast(muf.subr_numb as string)									as  chrgd_msisdn 	
	,concat(substr(muf.call_strt_date,1,4),substr(muf.call_strt_date,6,2),substr(muf.call_strt_date,9,2),cast(muf.call_strt_time as string)) as actvty_tmstmp 
	,case when muf.el_file_prefix in ('120','121','125','126') then 1 else muf.md_durn 
	end 												as actvty_drtn 
	,case when muf.el_file_prefix in ('120','121','125','126') then 'Items' else 'Second' 
	end 												as actvty_drtn_uom_cd 
	,case when muf.el_file_prefix in ('120','121','125','126') then 1 else muf.md_durn 
	end 												as chrg_drtn 
	,case when muf.el_file_prefix in ('120','121','125','126') then 'Items' else 'Second'
	end 												as  chrg_dur_uom_cd
	,2  												as  actvty_typ_cd
	,'Non-Rated Usage'  								as  actvty_typ_dsc
	,case when muf.el_file_prefix in ('120','121','125', '126') then 'SMS' else 'Voice'  
	end 												as usg_typ_cd 
	,1  												as  call_drctn_typ_cd
	,'MO'  												as  call_drctn_typ_dsc 
	,'Prepaid'  										as  usg_sb_typ_cd
	,cast(muf.subr_numb as string)			  		 	as  orgntng_nm
	,case when muf.el_file_prefix IN ('120','121','125', '126', '991', '992', '035', '175', '176')then 'Prepaid' else 'Postpaid' 
	end 																		as chrgd_subs_typ
	,muf.dial_digit  									as  trmntng_nm
	,case when substr((muf.orgt_swid),1,5) in ('52018','52005','52047') then muf.orgt_swid 
	end 											  	as orgntng_cellid
	,muf.imsi_numb  									as  orgntng_imsi_nm
	,muf.imei_numb 										as  orgntng_imei_nm
	,null  												as  call_drtn_bnd_cd
	,muf.dial_digit  									as  dialld_nm
	,1009  												as  orgntng_hme_ntwrk_oprtr_cd
	,1303  												as  trmntng_hme_ntwrk_oprtr_cd
	,muf.artm_type  									as  artm_typ 
	,case when muf.el_file_prefix in ('120','121','125','126') then '9930' else '1108' 
	end  																		as  usg_srvc_typ_cd
	,'20'  as  src_systm_cd 
	,muf.process_name    as process_name 
	,muf.file_id	   as fle_id 
	,muf.file_date	   as fle_dt 
  from  
(select * from ${DB_ODS}.dwo_md_usage_free 
	where file_date_p='${DATE_DATE}'
	 and  cast(el_file_prefix as string) in ('125','126','120','121')
	) muf 
left join (select msisdn_encr, start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date , skey_sub_id from ${DB_BASE}.dwl_primary_msisdn_lkp) lkp 
on lkp.msisdn_encr = cast(muf.subr_numb as string) 
and concat(replace(muf.call_strt_date,'-',''),replace(cast(muf.call_strt_time as varchar(30)),':','')) between 
replace(replace(replace(cast(lkp.start_date as varchar(30)),'-',''),':',''),' ','') and
replace(replace(replace(cast(lkp.end_date as varchar(30)),'-',''),':',''),' ','')
 )sub
 where sub.row_num =1
 ''').registerTempTable('dwo_md_usage_free_sms')
 



spark.sql('''
SELECT
to_timestamp(actvty_tmstmp,'yyyyMMddHHmmss') AS NTWK_ACTY_START_DTTM,
SBSCRPTN_ID AS CHRGD_SBSCRPN_ID,
CHRGD_MSISDN AS CHRGD_ACCS_METH_ID,
CHRGD_SUBS_TYP AS PRE_PST_NOW_PMT_CD,
ORGNTNG_NM AS ORIGNG_SRVC_NUM_VAL,
ORGNTNG_CELLID AS ORIGNG_CELL_SITE_ID,
ORGNTNG_IMSI_NM AS ORIGNG_IMSI_NUM,
ORGNTNG_IMEI_NM AS ORIGNG_IMEI_NUM,
ORGNTNG_HME_NTWRK_OPRTR_CD AS ORIGNG_HM_NTWK_OPR_ID,
NULL AS GPRS_CHRG_ID,
NULL AS GGSN_IP_ADDR,
NULL AS CALL_TYPE_CD,
Upper(USG_TYP_CD) AS SRVC_TYPE_CD,
Case When COALESCE(B.CALL_NATION,'N/A') = 'International' Then 'IDD'
     When COALESCE(B.CALL_NATION,'N/A') = 'Roaming' Then 'IR'
     Else 'Domestic'
End AS CALL_SRVC_TYPE_CD,
B.USG_SRVC_PROD_NM AS USG_SRVC_PROD_NM,
B.CALL_TYPE_CAT AS CALL_TYPE_CAT,
B.CALL_TYPE_GRP AS CALL_TYPE_GRP,
B.CALL_TYPE_SUB_GRP AS CALL_TYPE_SUB_GRP,
B.DATA_CHRG_METH AS DATA_CHRG_METH,
ARTM_TYP AS ARTM_TYPE,
NULL AS APN_ID_VAL,
NULL AS CONTNT_APP_CD,
NULL AS RAT_TYPE_CD,
1 AS NCALL,
COALESCE(ACTVTY_DRTN,0) AS DUR_MEAS,
ACTVTY_DRTN_UOM_CD AS DUR_UOM_CD,
COALESCE(CHRG_DRTN,0) AS CHRG_DUR_MEAS,
CHRG_DUR_UOM_CD AS CHRG_DUR_UOM_CD,
0 AS TTL_DATA_VOL_NUM,
USG_SRVC_TYP_CD AS USG_SRVC_PROD_ID,
SRC_SYSTM_CD AS COMP_CD,
FLE_DT AS FILE_DT,
PROCESS_NAME,
${EXECUTION_ID} AS EXECUTION_ID,
NULL AS TRMNTNG_NM,
CAST(A.NTWRK_ACTVTY_ID AS VARCHAR(100)),
CAST(TRMNTNG_NM AS VARCHAR(100))  AS TRMNG_ACCS_METH_ID,
G.SKEY_SUB_ID AS TRMNG_SBSCRPN_ID,
HR_KEY AS HR,
B.CALL_NATION,
B.DATA_CONNECTIVITY
From dwo_md_usage_free_sms as A
Left Join DWR_DIM_USG_SVC_TYPE_NCHRG_PRE as B
   on A.USG_SRVC_TYP_CD  = B.usg_srvc_prod_id
Left Join ${DB_BASE}.DWL_PRIMARY_MSISDN_LKP as G
   on A.TRMNTNG_NM = G.MSISDN_ENCR
  and A.ACTVTY_TMSTMP between G.START_DATE and G.END_DATE
  and A.TRMNTNG_NM IS NOT NULL
''').registerTempTable('USG_A_NON_CHRG_USAGE_DAILY_SMS_PRE')



spark.sql('''
INSERT OVERWRITE TABLE dtphtc.usg_a_non_chrg_usage_daily_pre PARTITION (DATA_DT='${DATE_DATE}')
select *
from USG_A_NON_CHRG_USAGE_DAILY_DTA_PRE
union all
select *
from USG_A_NON_CHRG_USAGE_DAILY_VCE_PRE
union all
select *
from USG_A_NON_CHRG_USAGE_DAILY_SMS_PRE
''')









