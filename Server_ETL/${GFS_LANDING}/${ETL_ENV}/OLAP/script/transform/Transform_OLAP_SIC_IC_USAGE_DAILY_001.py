#######################################################################
#  Script               :  Transform_IC_USAGE_DAILY_001.py
#  Project              :  DTAC - AEP
#  Process name         :  IC_USAGE_DAILY
#  Team                 :  BI
#  Developer            :  Owat  
#  SA                   :  Ugrite Hita
#  Description          :  IC USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_COMMON}.USG_A_DATA_USAGE_DAILY_POS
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
#  1.0     Gun T.            2020-11-04         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

#-- --------------------------------------------------
#-- 1 : Prepare transaction DTA.
#-- --------------------------------------------------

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
select  a_number, effective_date, expiry_date, replace_numb
from DTPHTB.dim_intc_icfixedline
inner join ( select max(file_Date) as file_Date  from  DTPHTB.dim_intc_icfixedline ) as last_fixedline
on  dim_intc_icfixedline.file_date = last_fixedline.file_date
''').registerTempTable('dim_intc_icfixedline')

#spark.sql('CACHE TABLE dim_intc_icfixedline')

spark.sql('''
select  popr_id, pacc_id, popr_code ,POPR_NAME
from  DTPHTB.dim_intc_operator
inner join  ( select max(file_Date) as file_Date from  DTPHTB.dim_intc_operator ) as  last_oper
on last_oper.file_date =  dim_intc_operator.file_date
''').registerTempTable('dim_intc_operator')

#spark.sql('CACHE TABLE dim_intc_operator')

spark.sql('''
select sub_id ,
msisdn_encr,
skey_sub_id ,
start_date  - interval 7 hours  as start_date,
end_date   - interval 7 hours as end_date 
from dtphtb.dwl_primary_msisdn_lkp
''').registerTempTable('dwl_primary_msisdn_lkp')

#spark.sql('CACHE TABLE dwl_primary_msisdn_lkp')

spark.sql('''
select pelc_name  , pelc_id
from DTPHTB.DIM_INTC_EVENT_LEG_CODE
inner join ( select max(file_Date)  as file_Date from DTPHTB.DIM_INTC_EVENT_LEG_CODE  ) last_file
on last_file.file_Date = DIM_INTC_EVENT_LEG_CODE.file_date
''').registerTempTable('DIM_INTC_EVENT_LEG_CODE')

#spark.sql('CACHE TABLE DIM_INTC_EVENT_LEG_CODE')

spark.sql('''
select eav_object_pk, eav_value , ead_id
from dtphtb.dim_intc_extra_args_inst
inner join (select max(file_Date) as file_date from  dtphtb.dim_intc_extra_args_inst  ) as last_load
on dim_intc_extra_args_inst.file_Date = last_load.file_date
''').registerTempTable('dim_intc_extra_args_inst')


spark.sql('''
select  pacc_id ,   pbip_id  ,eav_value
from dtphtb.dim_intc_bill_profile bill_prof
inner join ( select max(file_date) as file_date  from dtphtb.dim_intc_bill_profile ) last_load
on bill_prof.file_date  = last_load.file_date
left join dim_intc_extra_args_inst agmt
on pacc_id = agmt.eav_object_pk and agmt.ead_id = 7
''').registerTempTable('SUB2')


spark.sql(''' 
select DIM_INTC_SERVICE.PSVC_ID, DIM_INTC_SERVICE.PSVC_FROM_DTTM, DIM_INTC_SERVICE.PSVC_TO_DTTM,TT.TRA_ID, TT.TRA_CODE 
from DTPHTB.DIM_INTC_SERVICE 
INNER JOIN 
(  
SELECT MAX( FILE_DATE)  AS FILE_DATE
FROM  DTPHTB.DIM_INTC_SERVICE 
 ) AS LAST_INTC_SERVIC
 ON  DIM_INTC_SERVICE.FILE_DATE = LAST_INTC_SERVIC.FILE_DATE
  inner join 
 (   
 select  TT.TRA_ID, TT.TRA_CODE 
from DTPHTB.DIM_INTC_TRAFFIC_TYPE TT
INNER JOIN 
(  
SELECT MAX( FILE_DATE)  AS FILE_DATE
FROM  DTPHTB.DIM_INTC_TRAFFIC_TYPE 
 ) AS LAST_TT
 ON TT.FILE_DATE = LAST_TT.FILE_DATE
 ) TT
 ON TT.TRA_ID = DIM_INTC_SERVICE.TRA_ID
''').registerTempTable('SUB1')

#spark.sql('CACHE TABLE SUB1')

spark.sql('''
SELECT  TARIFF.TFF_ID, DIM_INTC_TARIFF_METRIC_TYPE.TFM_USAGE_DIVISOR
from DTPHTB.DIM_INTC_TARIFF as TARIFF
inner join 
(
select max(file_date) as file_date 
from DTPHTB.DIM_INTC_TARIFF 
) last_tariff
on TARIFF.file_date = last_tariff.file_date
inner join (
SELECT TARIFF_CLASS.*
from DTPHTB.DIM_INTC_TARIFF_CLASS as TARIFF_CLASS
inner join 
(
select max(file_date) as file_date 
from DTPHTB.DIM_INTC_TARIFF_CLASS 
) last_tariff_class
on TARIFF_CLASS.file_date = last_tariff_class.file_date  ) AS TARIFF_CLASS
ON TARIFF_CLASS.TCS_ID = TARIFF.TCS_ID
inner join 
( 
select TARIFF_METRIC.*
from DTPHTB.DIM_INTC_TARIFF_METRIC_TYPE as TARIFF_METRIC
inner join 
(
select max(file_date) as file_date 
from DTPHTB.DIM_INTC_TARIFF_METRIC_TYPE 
) last_TARIFF_METRIC
on TARIFF_METRIC.file_date = last_TARIFF_METRIC.file_date
) AS DIM_INTC_TARIFF_METRIC_TYPE
ON DIM_INTC_TARIFF_METRIC_TYPE.TFM_ID = TARIFF_CLASS.TFM_ID
''').registerTempTable('SUB')

#spark.sql('CACHE TABLE SUB')

if spark.sql(''' select 1 from  DTPHTO.dwo_intc_voice  WHERE file_date_p = '${DATE_DATE}' and version_id > 1 ''').count() > 0 :
    spark.sql('''
    select prev.*
    from
    (
        select UNIQUE_ID , service_id ,  vesion_id 
        from DTPHTO.dwo_intc_voice 
        WHERE file_date_p = '${DATE_DATE}'
        and vesion_id > 1
    ) rerate
    inner join
    (
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_,
        -durn  as durn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.dwo_intc_voice 
        WHERE file_date_p >= '${DATE_DATE}' - interval 40 days
    ) prev
    on rerate.UNIQUE_ID = prev.UNIQUE_ID
    and rerate.service_id = prev.service_id
    and (rerate.version_id - 1) = prev.version_id
    ''').registerTempTable('prev_dwo_intc_voice')
else:
    spark.sql('''
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_dttm,
        -durn  as durn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.dwo_intc_voice 
        WHERE false
    ''').registerTempTable('prev_dwo_intc_voice')



spark.sql('''
SELECT /*+ BROADCAST(DIM_INTC_EVENT_LEG_CODE) */
 START_CALL_DTTM  AS NTWK_ACTY_START_DTTM
,to_Date(START_CALL_DTTM ) AS NTWK_ACTY_START_DT
,0 AS srvc_type_cd
,iiv.service_type AS AIRTM_TYPE_CD
,CASE 
     WHEN iiv.DIRECTION_ID = 4 THEN CAST(ALIAS1.SKEY_SUB_ID AS STRING)
     WHEN iiv.DIRECTION_ID = 3 THEN CAST(ALIAS2.SKEY_SUB_ID AS STRING)
     ELSE NULL
END        AS SBSCRPTN_ID
,CASE 
     WHEN iiv.DIRECTION_ID = 4 THEN ALIAS1.SUB_ID
     WHEN iiv.DIRECTION_ID = 3 THEN ALIAS2.SUB_ID 
     ELSE NULL
END  AS ACCT_ID
,'Offnet' AS onnet_offnet_ind
,CONCAT('ICOP',CAST(iiv.POI_OPER_ID  AS STRING)) AS trnst_intrconn_ntwk_cd 
,iiv.POI_AREA_CODE  AS trnst_geog_area_id
,CASE WHEN iiv.direction_id = 4 THEN 0
        WHEN iiv.direction_id = 3 THEN 1
 END AS NTWK_ACTY_DIRCTN_CD
,pelc_name AS INCMNG_OUTGNG_IND
,CASE WHEN HOUR(START_CALL_DTTM ) <= 8  THEN 'Off-Peak'
            WHEN HOUR(START_CALL_DTTM ) <= 11 THEN 'Peak1'
            WHEN HOUR(START_CALL_DTTM ) <= 14 THEN 'Peak2'
            WHEN HOUR(START_CALL_DTTM ) <= 17 THEN 'Peak3'
            WHEN HOUR(START_CALL_DTTM ) <= 20 THEN 'Peak4'
            WHEN HOUR(START_CALL_DTTM ) <= 23 THEN 'Peak5'
            ELSE 'N/A'
 END as PEAK_OFF_PEAK_PERIOD
,CASE 
     WHEN DIRECTION.PELC_NAME = 'Outgoing' THEN  iiv.A_NUMB_FIXEDLINE
     ELSE iiv.A_NUMBER
END  AS  ORIGNG_SRVC_NUM_VAL
,CONCAT('ICOP',CAST(iiv.ORIG_OPER_ID AS STRING)) AS origng_ntwk_cd
,CONCAT('ICOP',CAST(iiv.ORIG_OPER_ID AS STRING)) AS origng_optr_id
,CASE 
     WHEN DIRECTION.PELC_NAME = 'Incoming' THEN  iiv.B_NUMB_FIXEDLINE
     ELSE iiv.B_NUMBER
END  AS TRMNTNG_NMBR
,CONCAT('ICOP',CAST(iiv.TERM_OPER_ID AS STRING))  AS trmng_optr_id
,NULL AS TRMNG_VMSC_NTWK_CD
,CASE WHEN DIRECTION.PELC_NAME = 'Outgoing' THEN NULL ELSE CONCAT('ICOP',CAST(iiv.POI_OPER_ID  AS STRING)) END   AS POI_OPTR_ID
,20 AS CO_PARTY_ID
,CONCAT('ICOP',CAST(iiv.POI_OPER_ID  AS STRING))   AS intrconn_party_id
,TRA_ID    AS NET_ACTY_PATH_TYPE_CD
,CASE 
     WHEN iiv.DIRECTION_ID = 4 
     THEN (CASE 
            WHEN ((iiv.POI_OPER_CODE = iiv.TERM_OPER_CODE AND SUBSTR(iiv.ORIG_OPER_NAME,1,3)='DTN' )
                  OR (iiv.POI_OPER_CODE = '0005'
                  AND iiv.TERM_OPER_CODE IN('0056','0057')
                  AND SUBSTR(iiv.ORIG_OPER_NAME,1,3)='DTN' )
               OR (iiv.POI_OPER_CODE = '0011'
               AND iiv.TERM_OPER_CODE IN ('0052','0053','0054','0055')
               AND SUBSTR(iiv.ORIG_OPER_NAME,1,3)='DTN' )) THEN 0
            WHEN ((iiv.POI_OPER_CODE <> iiv.TERM_OPER_CODE AND SUBSTR(iiv.ORIG_OPER_NAME,1,3)='DTN' )
               OR (iiv.POI_OPER_CODE = '0005' AND iiv.TERM_OPER_CODE NOT IN('0056','0057') AND SUBSTR(iiv.ORIG_OPER_NAME,1,3)='DTN' )
               OR (iiv.POI_OPER_CODE = '0011' AND iiv.TERM_OPER_CODE NOT IN ('0052','0053','0054','0055') AND SUBSTR(iiv.ORIG_OPER_NAME,1,3)='DTN' )) THEN 1
            WHEN (SUBSTR(iiv.ORIG_OPER_NAME,1,3)<>'DTN' ) THEN 2 
            END)
     WHEN iiv.DIRECTION_ID = 3
     THEN (CASE 
              WHEN (iiv.POI_OPER_CODE = ORIG_OPER_CODE) AND SUBSTR(iiv.TERM_OPER_NAME,1,3)='DTN' THEN 0
              WHEN (iiv.POI_OPER_CODE <> ORIG_OPER_CODE) AND SUBSTR(iiv.TERM_OPER_NAME,1,3)='DTN' THEN 1
              WHEN SUBSTR(iiv.TERM_OPER_NAME,1,3) <> 'DTN' THEN 2 
     END)
     ELSE NULL
END AS NTWK_ACTY_INTRCONN_TYPE_CD
,NULL AS NTWK_ACTY_CMPLTN_CLASS_CD
,iiv.ORIG_AREA_CODE  AS CALLD_FROM_GEOG_AREA_ID
,iiv.TERM_AREA_CODE  AS CALLD_TO_GEOG_AREA_ID
,SUM(NO_OF_EVENTS) as NO_OF_EVENTS
,sum(COALESCE(iiv.DURN,0))   AS NET_ACTY_DUR_TM
,SUM(COALESCE(iiv.DURN,0)/60)  as SUM_OF_ACTL_DUR
,SUM(CEIL(COALESCE(iiv.DURN,0)/60)) as SUM_OF_MOU
,0   AS NTWK_ACTY_RAW_QTY
,SUM(NTWK_ACTY_ACTL_AMT ) AS NTWK_ACTY_ACTL_AMT
FROM 
(
select /*+ BROADCAST(icfixedline_a,icfixedline_b,poi_optr,a_optr,b_optr,SUB2,SUB1,SUB,a_optr_type,b_optr_type) */
	 iiv.service_type as service_type
	,iiv.a_number as a_number
	,iiv.b_number as b_number
	,iiv.start_call_dttm as start_call_dttm
	,iiv.durn as durn
	,iiv.orig_oper_id as orig_oper_id
	,iiv.orig_area_code as orig_area_code
	,iiv.term_oper_id as term_oper_id
	,iiv.term_area_code as term_area_code
	,iiv.poi_oper_id as poi_oper_id
	,iiv.poi_area_code as poi_area_code
	,iiv.direction_id as direction_id
	,iiv.unique_id as unique_id
	,iiv.version_id as version_id
	,SUB1.TRA_ID    
	,case when a_optr_type.eav_value in ('3','4') then 'Y' else 'N' end as orig_oper_intr_flag
	,case when b_optr_type.eav_value in ('3','4') then 'Y' else 'N' end as term_oper_intr_flag
       	,case when SUB2.eav_value = '1' then 'Y'  
      	      when SUB2.eav_value = '2' then 'N'
              else 'N'
         end as invc_oper_type	
	,a_optr.pacc_id as orig_pacc_id
	,a_optr.popr_code as orig_oper_code
	,a_optr.popr_name as orig_oper_name
	,b_optr.pacc_id as term_pacc_id
	,b_optr.popr_code as term_oper_code
	,b_optr.popr_name as term_oper_name
	,poi_optr.pacc_id as poi_pacc_id
	,poi_optr.popr_code as poi_oper_code
	,cast(coalesce(icfixedline_a.replace_numb, iiv.a_number) as varchar(1020)) as a_numb_fixedline
	,cast(coalesce(icfixedline_b.replace_numb, iiv.b_number) as varchar(1020)) as b_numb_fixedline
	,case when icfixedline_a.a_number is not null then 1 else 0 end as a_numb_fixedline_flag
	,case when icfixedline_b.a_number is not null then 1 else 0 end as b_numb_fixedline_flag
        ,sum( case when coalesce(SUB.TFM_USAGE_DIVISOR,0) = 0 THEN 0 else  durn*iiv.IC_RATE/SUB.TFM_USAGE_DIVISOR end) as NTWK_ACTY_ACTL_AMT
	,max(no_of_events) as no_of_events
from
(
    select  1 as no_of_events,
    service_type ,
    a_number ,
    b_number ,
    cgr_number ,
    start_call_dttm,
    durn  as durn,
    transaction_id ,
    create_dttm ,
    orig_oper_id ,
    orig_area_code ,
    orig_area_group ,
    term_oper_id ,
    term_area_code ,
    term_area_group,
    poi_oper_id ,
    poi_area_code ,
    poi_area_group ,
    invoice_oper_id ,
    tariff_id ,
    service_id ,
    direction_id ,
    tariff_rate_name_id ,
    unique_id ,
    version_id ,
    ic_rate
    from DTPHTO.dwo_intc_voice 
    WHERE file_date_p = '${DATE_DATE}'
    union all
    select *
    from prev_dwo_intc_voice
) iiv
left outer join dim_intc_icfixedline icfixedline_a 
on iiv.a_number = icfixedline_a.a_number 
and iiv.start_call_dttm between icfixedline_a.effective_date and icfixedline_a.expiry_date 
left outer join dim_intc_icfixedline icfixedline_b 
on iiv.b_number = icfixedline_b.a_number 
and iiv.start_call_dttm between icfixedline_b.effective_date and icfixedline_b.expiry_date 
left outer join dim_intc_operator poi_optr on iiv.poi_oper_id = poi_optr.popr_id
left outer join dim_intc_operator a_optr on iiv.orig_oper_id = a_optr.popr_id
left outer join dim_intc_operator b_optr on iiv.term_oper_id = b_optr.popr_id
left join dim_intc_extra_args_inst b_optr_type on iiv.term_oper_id = b_optr_type.eav_object_pk and b_optr_type.ead_id = 5
left join dim_intc_extra_args_inst a_optr_type on iiv.orig_oper_id = a_optr_type.eav_object_pk and a_optr_type.ead_id = 5 
left join SUB2 on iiv.invoice_oper_id = SUB2.pbip_id
LEFT JOIN SUB ON iiv.TARIFF_ID = SUB.TFF_ID 
LEFT JOIN SUB1 ON iiv.SERVICE_ID = SUB1.PSVC_ID AND iiv.START_CALL_DTTM BETWEEN SUB1.PSVC_FROM_DTTM AND SUB1.PSVC_TO_DTTM 
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30
) as iiv
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS1 
ON iiv.A_NUMB_FIXEDLINE = ALIAS1.MSISDN_ENCR AND iiv.START_CALL_DTTM BETWEEN ALIAS1.START_DATE AND ALIAS1.END_DATE
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS2 
ON iiv.B_NUMB_FIXEDLINE = ALIAS2.MSISDN_ENCR AND iiv.START_CALL_DTTM BETWEEN ALIAS2.START_DATE AND ALIAS2.END_DATE
inner join DIM_INTC_EVENT_LEG_CODE DIRECTION 
ON iiv.DIRECTION_ID = DIRECTION.PELC_ID 
WHERE 
((DIRECTION.PELC_NAME = 'Outgoing' AND NOT(iiv.POI_PACC_ID <> iiv.TERM_PACC_ID AND iiv.TERM_OPER_INTR_FLAG = 'N' AND iiv.INVC_OPER_TYPE = 'N')) OR
(DIRECTION.PELC_NAME = 'Incoming' AND NOT(iiv.POI_PACC_ID <> iiv.ORIG_PACC_ID AND iiv.ORIG_OPER_INTR_FLAG = 'N' AND iiv.INVC_OPER_TYPE = 'N')))
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26
''').registerTempTable('IC_VOICE')


if spark.sql(''' select 1 from DTPHTO.DWO_INTC_MMS   WHERE file_date_p = '${DATE_DATE}' and version_id > 1 ''').count() > 0 :
    spark.sql('''
    select prev.*
    from
    (
        select UNIQUE_ID , service_id ,  vesion_id 
        from DTPHTO.DWO_INTC_MMS 
        WHERE file_date_p = '${DATE_DATE}'
        and vesion_id > 1
    ) rerate
    inner join
    (
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_,
        -1  as durn,
	volumn,
	mms_event_rate,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.DWO_INTC_MMS 
        WHERE file_date_p >= '${DATE_DATE}' - interval 40 days
    ) prev
    on rerate.UNIQUE_ID = prev.UNIQUE_ID
    and rerate.service_id = prev.service_id
    and (rerate.version_id - 1) = prev.version_id
    ''').registerTempTable('PREV_DWO_INTC_MMS')
else:
    spark.sql('''
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_dttm,
        -1  as durn,
	volumn,
	mms_event_rate,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.DWO_INTC_MMS 
        WHERE false
    ''').registerTempTable('PREV_DWO_INTC_MMS')



spark.sql('''
SELECT  /*+ BROADCAST(OPERATOR_ORIG,OPERATOR_TERM,OPERATOR_POI,DIRECTION,SUB1,SUB) */
 START_CALL_DTTM  AS NTWK_ACTY_START_DTTM
,to_Date(START_CALL_DTTM ) AS NTWK_ACTY_START_DT
,5 AS srvc_type_cd
,IMMS.service_type AS AIRTM_TYPE_CD
,CASE 
     WHEN IMMS.DIRECTION_ID = 4 THEN CAST(ALIAS1.SKEY_SUB_ID AS STRING)
     WHEN IMMS.DIRECTION_ID = 3 THEN CAST(ALIAS2.SKEY_SUB_ID AS STRING)
     ELSE NULL
END        AS SBSCRPTN_ID
,CASE 
     WHEN IMMS.DIRECTION_ID = 4 THEN ALIAS1.SUB_ID
     WHEN IMMS.DIRECTION_ID = 3 THEN ALIAS2.SUB_ID 
     ELSE NULL
END  AS ACCT_ID
,'Offnet' AS onnet_offnet_ind
,CONCAT('ICOP',CAST(IMMS.POI_OPER_ID  AS STRING)) AS trnst_intrconn_ntwk_cd 
,IMMS.POI_AREA_CODE  AS trnst_geog_area_id
,CASE WHEN IMMS.direction_id = 4 THEN 0
        WHEN IMMS.direction_id = 3 THEN 1
 END AS NTWK_ACTY_DIRCTN_CD
,pelc_name AS INCMNG_OUTGNG_IND
,CASE WHEN HOUR(START_CALL_DTTM ) <= 8  THEN 'Off-Peak'
            WHEN HOUR(START_CALL_DTTM ) <= 11 THEN 'Peak1'
            WHEN HOUR(START_CALL_DTTM ) <= 14 THEN 'Peak2'
            WHEN HOUR(START_CALL_DTTM ) <= 17 THEN 'Peak3'
            WHEN HOUR(START_CALL_DTTM ) <= 20 THEN 'Peak4'
            WHEN HOUR(START_CALL_DTTM ) <= 23 THEN 'Peak5'
            ELSE 'N/A'
 END as PEAK_OFF_PEAK_PERIOD
,IMMS.A_NUMBER   AS  ORIGNG_SRVC_NUM_VAL
,CONCAT('ICOP',CAST(IMMS.ORIG_OPER_ID AS STRING)) AS origng_ntwk_cd
,CONCAT('ICOP',CAST(IMMS.ORIG_OPER_ID AS STRING)) AS origng_optr_id
,IMMS.B_NUMBER  AS TRMNTNG_NMBR
,CONCAT('ICOP',CAST(IMMS.TERM_OPER_ID AS STRING))  AS trmng_optr_id
,NULL AS TRMNG_VMSC_NTWK_CD
,CONCAT('ICOP',CAST(IMMS.POI_OPER_ID  AS STRING)) AS POI_OPTR_ID
,20 AS CO_PARTY_ID
,CONCAT('ICOP',CAST(IMMS.POI_OPER_ID  AS STRING))   AS intrconn_party_id
,SUB1.TRA_ID    AS NET_ACTY_PATH_TYPE_CD
,CASE 
     WHEN IMMS.DIRECTION_ID = 4 
     THEN (CASE 
          WHEN ((OPERATOR_POI.POPR_CODE = OPERATOR_TERM.POPR_CODE AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0005'
               AND OPERATOR_TERM.POPR_CODE IN('0056','0057')
               AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0011'
               AND OPERATOR_TERM.POPR_CODE IN ('0052','0053','0054','0055')
               AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )) THEN 0
          WHEN ((OPERATOR_POI.POPR_CODE <> OPERATOR_TERM.POPR_CODE AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0005' AND OPERATOR_TERM.POPR_CODE NOT IN('0056','0057') AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0011' AND OPERATOR_TERM.POPR_CODE NOT IN ('0052','0053','0054','0055') AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )) THEN 1
          WHEN (SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)<>'DTN' ) THEN 2 
          END)
     WHEN IMMS.DIRECTION_ID = 3 
     THEN (CASE 
             WHEN (OPERATOR_POI.POPR_CODE = OPERATOR_ORIG.POPR_CODE) AND SUBSTR(OPERATOR_TERM.POPR_NAME,1,3)='DTN' THEN 0
             WHEN (OPERATOR_POI.POPR_CODE <> OPERATOR_ORIG.POPR_CODE) AND SUBSTR(OPERATOR_TERM.POPR_NAME,1,3)='DTN' THEN 1
             WHEN SUBSTR(OPERATOR_TERM.POPR_NAME,1,3) <> 'DTN' THEN 2 END)
     ELSE NULL
END AS NTWK_ACTY_INTRCONN_TYPE_CD
,NULL AS NTWK_ACTY_CMPLTN_CLASS_CD
,IMMS.ORIG_AREA_CODE  AS CALLD_FROM_GEOG_AREA_ID
,IMMS.TERM_AREA_CODE  AS CALLD_TO_GEOG_AREA_ID
,SUM(NO_OF_EVENTS) as NO_OF_EVENTS
,sum(60*durn)  AS NET_ACTY_DUR_TM
,SUM(durn)  as SUM_OF_ACTL_DUR
,SUM(durn) as SUM_OF_MOU
,sum(IMMS.VOLUMN)   AS NTWK_ACTY_RAW_QTY
,sum ( CASE 
     WHEN coalesce(SUB.TFM_USAGE_DIVISOR,0) = 0 THEN cast((0 + IMMS.MMS_EVENT_RATE) as decimal(30,4))
     ELSE CAST((((CAST(IMMS.VOLUMN AS DECIMAL(30,4)) / SUB.TFM_USAGE_DIVISOR) * IMMS.IC_RATE)+ IMMS.MMS_EVENT_RATE)  AS DECIMAL(30,4)) 
END   )   AS NTWK_ACTY_ACTL_AMT
FROM 
(
	select 
        1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_dttm,
        1  as durn,
	volumn,
	mms_event_rate,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
	from DTPHTO.DWO_INTC_MMS 
	WHERE file_date_p = '${DATE_DATE}'
    UNION ALL
    SELECT *
    FROM PREV_DWO_INTC_MMS
) IMMS
LEFT OUTER JOIN dim_intc_operator OPERATOR_ORIG ON IMMS.ORIG_OPER_ID = OPERATOR_ORIG.POPR_ID 
LEFT OUTER JOIN dim_intc_operator OPERATOR_TERM ON IMMS.TERM_OPER_ID = OPERATOR_TERM.POPR_ID 
LEFT OUTER JOIN dim_intc_operator OPERATOR_POI ON IMMS.POI_OPER_ID = OPERATOR_POI.POPR_ID
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS1 
ON IMMS.A_NUMBER = ALIAS1.MSISDN_ENCR AND IMMS.START_CALL_DTTM BETWEEN ALIAS1.START_DATE AND ALIAS1.END_DATE
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS2 
ON IMMS.B_NUMBER = ALIAS2.MSISDN_ENCR AND IMMS.START_CALL_DTTM BETWEEN ALIAS2.START_DATE AND ALIAS2.END_DATE
inner join DIM_INTC_EVENT_LEG_CODE DIRECTION
ON IMMS.DIRECTION_ID = DIRECTION.PELC_ID 
LEFT JOIN SUB1
ON IMMS.SERVICE_ID = SUB1.PSVC_ID 
AND IMMS.START_CALL_DTTM BETWEEN SUB1.PSVC_FROM_DTTM AND SUB1.PSVC_TO_DTTM 
LEFT JOIN SUB ON IMMS.TARIFF_ID = SUB.TFF_ID 
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26
''').registerTempTable('IC_MMS')


if spark.sql(''' select 1 from DTPHTO.DWO_INTC_VDO   WHERE file_date_p = '${DATE_DATE}' and version_id > 1 ''').count() > 0 :
    spark.sql('''
    select prev.*
    from
    (
        select UNIQUE_ID , service_id ,  vesion_id 
        from DTPHTO.DWO_INTC_VDO 
        WHERE file_date_p = '${DATE_DATE}'
        and vesion_id > 1
    ) rerate
    inner join
    (
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_,
        -durn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.DWO_INTC_VDO 
        WHERE file_date_p >= '${DATE_DATE}' - interval 40 days
    ) prev
    on rerate.UNIQUE_ID = prev.UNIQUE_ID
    and rerate.service_id = prev.service_id
    and (rerate.version_id - 1) = prev.version_id
    ''').registerTempTable('PREV_DWO_INTC_VDO')
else:
    spark.sql('''
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_dttm,
        -durn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.DWO_INTC_VDO 
        WHERE false
    ''').registerTempTable('PREV_DWO_INTC_VDO')


spark.sql('''
SELECT 
 START_CALL_DTTM  AS NTWK_ACTY_START_DTTM
,to_Date(START_CALL_DTTM ) AS NTWK_ACTY_START_DT
,0 AS srvc_type_cd
,1251 AS AIRTM_TYPE_CD
,CASE 
     WHEN IVDO.DIRECTION_ID = 4 THEN CAST(ALIAS1.SKEY_SUB_ID AS STRING)
     WHEN IVDO.DIRECTION_ID = 3 THEN CAST(ALIAS2.SKEY_SUB_ID AS STRING)
     ELSE NULL
END        AS SBSCRPTN_ID
,CASE 
     WHEN IVDO.DIRECTION_ID = 4 THEN ALIAS1.SUB_ID
     WHEN IVDO.DIRECTION_ID = 3 THEN ALIAS2.SUB_ID 
     ELSE NULL
END  AS ACCT_ID
,'Offnet' AS onnet_offnet_ind
,CONCAT('ICOP',CAST(IVDO.POI_OPER_ID  AS STRING)) AS trnst_intrconn_ntwk_cd 
,IVDO.POI_AREA_CODE  AS trnst_geog_area_id
,CASE WHEN IVDO.direction_id = 4 THEN 0
        WHEN IVDO.direction_id = 3 THEN 1
 END AS NTWK_ACTY_DIRCTN_CD
,pelc_name AS INCMNG_OUTGNG_IND
,CASE WHEN HOUR(START_CALL_DTTM ) <= 8  THEN 'Off-Peak'
            WHEN HOUR(START_CALL_DTTM ) <= 11 THEN 'Peak1'
            WHEN HOUR(START_CALL_DTTM ) <= 14 THEN 'Peak2'
            WHEN HOUR(START_CALL_DTTM ) <= 17 THEN 'Peak3'
            WHEN HOUR(START_CALL_DTTM ) <= 20 THEN 'Peak4'
            WHEN HOUR(START_CALL_DTTM ) <= 23 THEN 'Peak5'
            ELSE 'N/A'
 END as PEAK_OFF_PEAK_PERIOD
,IVDO.A_NUMBER   AS  ORIGNG_SRVC_NUM_VAL
,CONCAT('ICOP',CAST(IVDO.ORIG_OPER_ID AS STRING)) AS origng_ntwk_cd
,CONCAT('ICOP',CAST(IVDO.ORIG_OPER_ID AS STRING)) AS origng_optr_id
,IVDO.B_NUMBER  AS TRMNTNG_NMBR
,CONCAT('ICOP',CAST(IVDO.TERM_OPER_ID AS STRING))  AS trmng_optr_id
,NULL AS TRMNG_VMSC_NTWK_CD
,CASE WHEN DIRECTION.PELC_NAME = 'Outgoing' THEN NULL ELSE CONCAT('ICOP',CAST(IVDO.POI_OPER_ID  AS STRING)) END   AS POI_OPTR_ID
,20 AS CO_PARTY_ID
,CONCAT('ICOP',CAST(IVDO.POI_OPER_ID  AS STRING))   AS intrconn_party_id
,SUB1.TRA_ID    AS NET_ACTY_PATH_TYPE_CD
,CASE 
     WHEN IVDO.DIRECTION_ID = 4 
     THEN (CASE 
          WHEN ((OPERATOR_POI.POPR_CODE = OPERATOR_TERM.POPR_CODE AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0005'
               AND OPERATOR_TERM.POPR_CODE IN('0056','0057')
               AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0011'
               AND OPERATOR_TERM.POPR_CODE IN ('0052','0053','0054','0055')
               AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )) THEN 0
          WHEN ((OPERATOR_POI.POPR_CODE <> OPERATOR_TERM.POPR_CODE AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0005' AND OPERATOR_TERM.POPR_CODE NOT IN('0056','0057') AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )
               OR (OPERATOR_POI.POPR_CODE = '0011' AND OPERATOR_TERM.POPR_CODE NOT IN ('0052','0053','0054','0055') AND SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)='DTN' )) THEN 1
          WHEN (SUBSTR(OPERATOR_ORIG.POPR_NAME,1,3)<>'DTN' ) THEN 2 
          END)
     WHEN IVDO.DIRECTION_ID = 3 
     THEN (CASE 
             WHEN (OPERATOR_POI.POPR_CODE = OPERATOR_ORIG.POPR_CODE) AND SUBSTR(OPERATOR_TERM.POPR_NAME,1,3)='DTN' THEN 0
             WHEN (OPERATOR_POI.POPR_CODE <> OPERATOR_ORIG.POPR_CODE) AND SUBSTR(OPERATOR_TERM.POPR_NAME,1,3)='DTN' THEN 1
             WHEN SUBSTR(OPERATOR_TERM.POPR_NAME,1,3) <> 'DTN' THEN 2 END)
     ELSE NULL
END AS NTWK_ACTY_INTRCONN_TYPE_CD
,NULL AS NTWK_ACTY_CMPLTN_CLASS_CD
,IVDO.ORIG_AREA_CODE  AS CALLD_FROM_GEOG_AREA_ID
,IVDO.TERM_AREA_CODE  AS CALLD_TO_GEOG_AREA_ID
,SUM(NO_OF_EVENTS) as NO_OF_EVENTS
,sum(COALESCE(IVDO.DURN,0))   AS NET_ACTY_DUR_TM
,SUM(COALESCE(IVDO.DURN,0)/60)  as SUM_OF_ACTL_DUR
,SUM(CEIL(COALESCE(IVDO.DURN,0)/60)) as SUM_OF_MOU
,0   AS NTWK_ACTY_RAW_QTY
,sum (CASE 
     WHEN coalesce(SUB.TFM_USAGE_DIVISOR,0) = 0 THEN 0
     ELSE CAST(((CAST(IVDO.DURN AS DECIMAL(30,4)) / SUB.TFM_USAGE_DIVISOR) * IVDO.IC_RATE) AS DECIMAL(30,4))
END    )   AS NTWK_ACTY_ACTL_AMT
FROM 
(
	select 
        1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_dttm,
        durn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
	from DTPHTO.DWO_INTC_VDO 
	WHERE file_date_p = '${DATE_DATE}'
    UNION ALL
    SELECT *
    FROM PREV_DWO_INTC_VDO
) IVDO
LEFT OUTER JOIN dim_intc_operator OPERATOR_ORIG ON IVDO.ORIG_OPER_ID = OPERATOR_ORIG.POPR_ID 
LEFT OUTER JOIN dim_intc_operator OPERATOR_TERM ON IVDO.TERM_OPER_ID = OPERATOR_TERM.POPR_ID 
LEFT OUTER JOIN dim_intc_operator OPERATOR_POI ON IVDO.POI_OPER_ID = OPERATOR_POI.POPR_ID
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS1 
ON IVDO.A_NUMBER = ALIAS1.MSISDN_ENCR AND IVDO.START_CALL_DTTM BETWEEN ALIAS1.START_DATE AND ALIAS1.END_DATE
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS2 
ON IVDO.B_NUMBER = ALIAS2.MSISDN_ENCR AND IVDO.START_CALL_DTTM BETWEEN ALIAS2.START_DATE AND ALIAS2.END_DATE
inner join DIM_INTC_EVENT_LEG_CODE DIRECTION
ON IVDO.DIRECTION_ID = DIRECTION.PELC_ID 
LEFT JOIN SUB1
ON IVDO.SERVICE_ID = SUB1.PSVC_ID 
AND IVDO.START_CALL_DTTM BETWEEN SUB1.PSVC_FROM_DTTM AND SUB1.PSVC_TO_DTTM 
LEFT JOIN SUB ON IVDO.TARIFF_ID = SUB.TFF_ID 
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26
''').registerTempTable('IC_VDO')



if spark.sql(''' select 1 from DTPHTO.DWO_INTC_SMS   WHERE file_date_p = '${DATE_DATE}' and version_id > 1 ''').count() > 0 :
    spark.sql('''
    select prev.*
    from
    (
        select UNIQUE_ID , service_id ,  vesion_id 
        from DTPHTO.DWO_INTC_SMS 
        WHERE file_date_p = '${DATE_DATE}'
        and vesion_id > 1
    ) rerate
    inner join
    (
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_,
        -1  as durn,
	volumn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.DWO_INTC_SMS 
        WHERE file_date_p >= '${DATE_DATE}' - interval 40 days
    ) prev
    on rerate.UNIQUE_ID = prev.UNIQUE_ID
    and rerate.service_id = prev.service_id
    and (rerate.version_id - 1) = prev.version_id
    ''').registerTempTable('PREV_DWO_INTC_SMS')
else:
    spark.sql('''
        select 
        -1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_dttm,
        -1  as durn,
	volumn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
        from DTPHTO.DWO_INTC_MMS 
        WHERE false
    ''').registerTempTable('PREV_DWO_INTC_SMS')



spark.sql('''
SELECT 
 START_CALL_DTTM  AS NTWK_ACTY_START_DTTM
,to_Date(START_CALL_DTTM ) AS NTWK_ACTY_START_DT
,1 AS srvc_type_cd

,ISMS.service_type AS AIRTM_TYPE_CD
,CASE 
     WHEN ISMS.DIRECTION_ID = 4 THEN CAST(ALIAS1.SKEY_SUB_ID AS STRING)
     WHEN ISMS.DIRECTION_ID = 3 THEN CAST(ALIAS2.SKEY_SUB_ID AS STRING)
     ELSE NULL
END        AS SBSCRPTN_ID
,CASE 
     WHEN ISMS.DIRECTION_ID = 4 THEN ALIAS1.SUB_ID
     WHEN ISMS.DIRECTION_ID = 3 THEN ALIAS2.SUB_ID 
     ELSE NULL
END  AS ACCT_ID
,'Offnet' AS onnet_offnet_ind
,CONCAT('ICOP',CAST(ISMS.POI_OPER_ID  AS STRING)) AS trnst_intrconn_ntwk_cd 
,ISMS.POI_AREA_CODE  AS trnst_geog_area_id
,CASE WHEN ISMS.direction_id = 4 THEN 0
        WHEN ISMS.direction_id = 3 THEN 1
 END AS NTWK_ACTY_DIRCTN_CD
,pelc_name AS INCMNG_OUTGNG_IND
,CASE WHEN HOUR(START_CALL_DTTM ) <= 8  THEN 'Off-Peak'
            WHEN HOUR(START_CALL_DTTM ) <= 11 THEN 'Peak1'
            WHEN HOUR(START_CALL_DTTM ) <= 14 THEN 'Peak2'
            WHEN HOUR(START_CALL_DTTM ) <= 17 THEN 'Peak3'
            WHEN HOUR(START_CALL_DTTM ) <= 20 THEN 'Peak4'
            WHEN HOUR(START_CALL_DTTM ) <= 23 THEN 'Peak5'
            ELSE 'N/A'
 END as PEAK_OFF_PEAK_PERIOD
,ISMS.A_NUMBER   AS  ORIGNG_SRVC_NUM_VAL
,CONCAT('ICOP',CAST(ISMS.ORIG_OPER_ID AS STRING)) AS origng_ntwk_cd
,CONCAT('ICOP',CAST(ISMS.ORIG_OPER_ID AS STRING)) AS origng_optr_id
,ISMS.B_NUMBER  AS TRMNTNG_NMBR
,CONCAT('ICOP',CAST(ISMS.TERM_OPER_ID AS STRING))  AS trmng_optr_id
,CONCAT('ICOP',CAST(ISMS.POI_OPER_ID AS STRING)) AS TRMNG_VMSC_NTWK_CD
,CONCAT('ICOP',CAST(ISMS.POI_OPER_ID AS STRING)) AS POI_OPTR_ID
,20 AS CO_PARTY_ID
,CONCAT('ICOP',CAST(ISMS.POI_OPER_ID  AS STRING))   AS intrconn_party_id

,SUB1.TRA_ID    AS NET_ACTY_PATH_TYPE_CD
,NULL AS NTWK_ACTY_INTRCONN_TYPE_CD
,NULL AS NTWK_ACTY_CMPLTN_CLASS_CD
,ISMS.ORIG_AREA_CODE  AS CALLD_FROM_GEOG_AREA_ID
,ISMS.TERM_AREA_CODE  AS CALLD_TO_GEOG_AREA_ID
,SUM(NO_OF_EVENTS) as NO_OF_EVENTS
,sum(60*durn)   AS NET_ACTY_DUR_TM
,SUM(durn)  as SUM_OF_ACTL_DUR
,SUM(durn) as SUM_OF_MOU
,sum(ISMS.VOLUMN)    AS NTWK_ACTY_RAW_QTY
,sum ( CASE 
     WHEN  coalesce(SUB.TFM_USAGE_DIVISOR,0) = 0 THEN 0
     ELSE  CAST((( 1 / SUB.TFM_USAGE_DIVISOR) * ISMS.IC_RATE) AS DECIMAL(30,4))
END   )   AS NTWK_ACTY_ACTL_AMT
FROM 
( 
	select 
        1 as no_of_events,
        service_type ,
        a_number ,
        b_number ,
        cgr_number ,
        start_call_dttm,
        1  as durn,
	volumn,
        transaction_id ,
        create_dttm ,
        orig_oper_id ,
        orig_area_code ,
        orig_area_group ,
        term_oper_id ,
        term_area_code ,
        term_area_group,
        poi_oper_id ,
        poi_area_code ,
        poi_area_group ,
        invoice_oper_id ,
        tariff_id ,
        service_id ,
        direction_id ,
        tariff_rate_name_id ,
        unique_id ,
        version_id ,
        ic_rate
	from DTPHTO.DWO_INTC_SMS 
	WHERE file_date_p = '${DATE_DATE}'
    UNION ALL
    SELECT *
    FROM PREV_DWO_INTC_SMS
) ISMS
LEFT OUTER JOIN dim_intc_operator OPERATOR_ORIG ON ISMS.ORIG_OPER_ID = OPERATOR_ORIG.POPR_ID 
LEFT OUTER JOIN dim_intc_operator OPERATOR_TERM ON ISMS.TERM_OPER_ID = OPERATOR_TERM.POPR_ID 
LEFT OUTER JOIN dim_intc_operator OPERATOR_POI ON ISMS.POI_OPER_ID = OPERATOR_POI.POPR_ID
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS1 
ON ISMS.A_NUMBER = ALIAS1.MSISDN_ENCR AND ISMS.START_CALL_DTTM BETWEEN ALIAS1.START_DATE AND ALIAS1.END_DATE
LEFT OUTER JOIN DWL_PRIMARY_MSISDN_LKP ALIAS2 
ON ISMS.B_NUMBER = ALIAS2.MSISDN_ENCR AND ISMS.START_CALL_DTTM BETWEEN ALIAS2.START_DATE AND ALIAS2.END_DATE
inner join DIM_INTC_EVENT_LEG_CODE DIRECTION
ON ISMS.DIRECTION_ID = DIRECTION.PELC_ID 
LEFT JOIN SUB1
ON ISMS.SERVICE_ID = SUB1.PSVC_ID 
AND ISMS.START_CALL_DTTM BETWEEN SUB1.PSVC_FROM_DTTM AND SUB1.PSVC_TO_DTTM 
LEFT JOIN SUB ON ISMS.TARIFF_ID = SUB.TFF_ID 
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26
''').registerTempTable('IC_SMS')


spark.sql('''
INSERT OVERWRITE TABLE DTPHTC.IC_USAGE_DAILY PARTITION (data_date='${DATE_DATE}')
SELECT *
FROM IC_SMS
UNION ALL
SELECT *
FROM IC_VOICE
UNION ALL
SELECT *
FROM IC_VDO
UNION ALL
SELECT *
FROM IC_MMS
''')








