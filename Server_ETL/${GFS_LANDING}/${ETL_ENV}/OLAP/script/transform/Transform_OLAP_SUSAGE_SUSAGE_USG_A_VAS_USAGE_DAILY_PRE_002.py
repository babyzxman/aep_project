#######################################################################
#  Script               :  Transform_OLAP_SUSAGE_SUSAGE_USG_A_VAS_USAGE_DAILY_PRE_002.py
#  Project              :  DTAC - AEP
#  Process name         :  SUSAGE_SUSAGE_USG_A_VAS_USAGE_DAILY
#  Team                 :  BI
#  Developer            :  Owat
#  SA                   :  Ugrite Hita
#  Description          :  VAS USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_COMMON}.USG_A_VAS_USAGE_DAILY_PRE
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
#  1.0       Owat                    2021-07-21              Initial Version
#  1.1       Varaporn L.             2025-05-14              Revised source table to be dwo_phx_cbs_cdr_com
#  1.2       Phonphailin N.          2025-08-13              Change INSERT OVERWRITE to INSERT INTO
#  ---------------------------------------------------------------------
########################################################################*/

#-- --------------------------------------------------
#-- 1 : Prepare transaction DTA.
#-- --------------------------------------------------


from pyspark.context import SparkContext
from pyspark.sql.functions import *
from pyspark.sql import *
from pyspark.sql.types import DoubleType,StructType,StructField, StringType, LongType


spark = SparkSession.builder.getOrCreate()
sc = spark.sparkContext
sc.setLogLevel('ERROR')

spark.conf.set('hive.exec.dynamic.partition', 'true')
spark.conf.set('hive.exec.dynamic.partition.mode', 'nonstrict')
spark.conf.set('spark.sql.autoBroadcastJoinThreshold', 100000000)


df_vas = spark.sql('''
select 
cast(null as bigint)            as seq_nbr
,BALANCE_TYPE_01                as new_accounttype
,CUR_BALANCE_01                 as new_currentacctamount
,1                            as new_feetype
,CHG_BALANCE_01                 as new_chargeamount
,CDR_ID                         as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as sourcesubsequence
,chargingpartynumber
,cast(CUST_LOCAL_START_DATE as string)          as chargingtime
,CAST(NULL AS string) as primaryoffercode
,CAST(MAINOFFERINGID   AS STRING) as primaryofferid
,USAGE_SERVICE_TYPE             as usageservicetype
,ACCOUNT_KEY                    as accountid
,sbscrpn_id
,paytype
,BILL_CYCLE_ID                  as billcycleid
,BALANCE_TYPE_01                as accounttype1
,BALANCE_TYPE_02                as accounttype2
,BALANCE_TYPE_03                as accounttype3
,BALANCE_TYPE_04                as accounttype4
,BALANCE_TYPE_05                as accounttype5
,BALANCE_TYPE_06                as accounttype6
,BALANCE_TYPE_07                as accounttype7
,BALANCE_TYPE_08                as accounttype8
,BALANCE_TYPE_09                as accounttype9
,BALANCE_TYPE_10                as accounttype10
,CUR_BALANCE_01                 as currentacctamount1
,CUR_BALANCE_02                 as currentacctamount2
,CUR_BALANCE_03                 as currentacctamount3
,CUR_BALANCE_04                 as currentacctamount4
,CUR_BALANCE_05                 as currentacctamount5
,CUR_BALANCE_06                 as currentacctamount6
,CUR_BALANCE_07                 as currentacctamount7
,CUR_BALANCE_08                 as currentacctamount8
,CUR_BALANCE_09                 as currentacctamount9
,CUR_BALANCE_10                 as currentacctamount10
,'1'                            as feetype1
,'1'                            as feetype2
,'1'                            as feetype3
,'1'                            as feetype4
,'1'                            as feetype5
,'1'                            as feetype6
,'1'                            as feetype7
,'1'                            as feetype8
,'1'                            as feetype9
,'1'                            as feetype10
,cast(CREATE_DATE as string)                    as timestampx
,process_name
,DEFAULT_ACCT_ID                as accountkey
,result_code                    as resultcode
,OnlineChargingFlag             as onlinetype
,0                              as discountamount
,CAST(MAINBALANCEINFO AS bigint)    as prepaidbalance
,cast(null as bigint)           as secondprepaidaccountbalance
,cast(null as string)           as secondchargingpartypaytype
,cast(null as string)           as secondchargingpartybillcycleid
,cast(null as string)           as secondaccountkey
,DEBIT_FROM_PREPAID             as chargefromprepaid
,DEBIT_FROM_POSTPAID            as chargefrompostpaid
,DEBIT_AMOUNT                   as chargeoffundaccounts
,cast(null as bigint)             as chargefromsecondprepaidaccount
,cast(null as bigint)           as chargeofdurationsecondaccounts
,cast(null as bigint)             as chargeoffundsecondaccounts
,CHG_BALANCE_01                 as chargeamount1
,CHG_BALANCE_02                 as chargeamount2
,CHG_BALANCE_03                 as chargeamount3
,CHG_BALANCE_04                 as chargeamount4
,CHG_BALANCE_05                 as chargeamount5
,CHG_BALANCE_06                 as chargeamount6
,CHG_BALANCE_07                 as chargeamount7
,CHG_BALANCE_08                 as chargeamount8
,CHG_BALANCE_09                 as chargeamount9
,CHG_BALANCE_10                 as chargeamount10
,comp_cd
,SERVICE_IDENTIFIER 			as serviceflow
,MAINOFFERINGID                 as offercode
,OBJ_ID                         as subscriberkey
,0                              as postpaidbalance
,cast(null as bigint)           as secondpostpaidaccountbalance
,cast(null as bigint)           as chargefromsecondpostpaidaccoun
,cast(null as bigint)           as chargeofitemssecondaccounts
,contenttype
,SERVICETYPE                    as contentservicetype
,cpid
,SESSION_ID                     as messageid
,TRANSACTIONID                  as transitionid
,contentid
,serviceid
,CAST(REGEXP_EXTRACT(ADDITIONALINFO, '^(?:[^;]*;)([^;]*)', 1) as bigint)    as owedfee
,file_id
,file_date
from ${DB_ODS}.DWO_PHX_CBS_CDR_COM
where file_date_p =  '${DATE_DATE}'
and PAYTYPE = '0'
and NOT(SUBSTR(TRANSACTIONID,1,3) = 'BML' AND SUBSTR(TRANSACTIONID,4,1) <> '1')
and result_code=0
''')


dfSchema = StructType([
StructField('seq_nbr', LongType() , True) ,
StructField('new_accounttype', LongType() , True) ,
StructField('new_currentacctamount', LongType() , True) ,
StructField('new_feetype', LongType() , True) ,
StructField('new_chargeamount', LongType() , True) ,
StructField('serialno', LongType() , True) ,
StructField('sourceserialno', LongType() , True) ,
StructField('sourcesubsequence', LongType() , True) ,
StructField('chargingpartynumber', StringType() , True) ,
StructField('chargingtime', StringType() , True) ,
StructField('primaryoffercode', StringType() , True) ,
StructField('primaryofferid', StringType() , True) ,
StructField('usageservicetype', StringType() , True) ,
StructField('accountid', StringType() , True) ,
StructField('sbscrpn_id', LongType() , True) ,
StructField('paytype', StringType() , True) ,
StructField('billcycleid', StringType() , True) ,
StructField('accounttype1', LongType() , True) ,
StructField('accounttype2', LongType() , True) ,
StructField('accounttype3', LongType() , True) ,
StructField('accounttype4', LongType() , True) ,
StructField('accounttype5', LongType() , True) ,
StructField('accounttype6', LongType() , True) ,
StructField('accounttype7', LongType() , True) ,
StructField('accounttype8', LongType() , True) ,
StructField('accounttype9', LongType() , True) ,
StructField('accounttype10', LongType() , True) ,
StructField('timestampx', StringType() , True) ,
StructField('process_name', StringType() , True) ,
StructField('accountkey', LongType() , True) ,
StructField('resultcode', LongType() , True) ,
StructField('onlinetype', LongType() , True) ,
StructField('discountamount', LongType() , True) ,
StructField('prepaidbalance', LongType() , True) ,
StructField('secondprepaidaccountbalance', LongType() , True) ,
StructField('secondchargingpartypaytype', StringType() , True) ,
StructField('secondchargingpartybillcycleid', StringType() , True) ,
StructField('secondaccountkey', StringType() , True) ,
StructField('chargefromprepaid', LongType() , True) ,
StructField('chargefrompostpaid', LongType() , True) ,
StructField('chargeoffundaccounts', LongType() , True) ,
StructField('chargefromsecondprepaidaccount', LongType() , True) ,
StructField('chargeoffundsecondaccounts', LongType() , True) ,
StructField('chargeamount1', LongType() , True) ,
StructField('chargeamount2', LongType() , True) ,
StructField('chargeamount3', LongType() , True) ,
StructField('chargeamount4', LongType() , True) ,
StructField('chargeamount5', LongType() , True) ,
StructField('chargeamount6', LongType() , True) ,
StructField('chargeamount7', LongType() , True) ,
StructField('chargeamount8', LongType() , True) ,
StructField('chargeamount9', LongType() , True) ,
StructField('chargeamount10', LongType() , True) ,
StructField('comp_cd', StringType() , True) ,
StructField('serviceflow', StringType() , True) ,
StructField('offercode', StringType() , True) ,
StructField('subscriberkey', LongType() , True) ,
StructField('postpaidbalance', LongType() , True) ,
StructField('secondpostpaidaccountbalance', LongType() , True) ,
StructField('chargefromsecondpostpaidaccoun', LongType() , True) ,
StructField('chargeofitemssecondaccounts', LongType() , True) ,
StructField('chargeofdurationsecondaccounts', LongType() , True) ,
StructField('contenttype', StringType() , True) ,
StructField('contentservicetype', StringType() , True) ,
StructField('cpid', StringType() , True) ,
StructField('messageid', StringType() , True) ,
StructField('transitionid', StringType() , True) ,
StructField('contentid', StringType() , True) ,
StructField('serviceid', StringType() , True) ,
StructField('owedfee', LongType() , True) ,
StructField('file_id', LongType() , True) ,
StructField('file_date', StringType() , True)
])



rdd_vas = df_vas.rdd.flatMap(lambda x: [(
x['seq_nbr'],
x['new_accounttype'],
x['new_currentacctamount'],
x['new_feetype'],
x['new_chargeamount'],
x['serialno'],
x['sourceserialno'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
x['primaryoffercode'],
x['primaryofferid'],
x['usageservicetype'],
x['accountid'],
x['sbscrpn_id'],
x['paytype'],
x['billcycleid'],
x['accounttype1'],
x['accounttype2'],
x['accounttype3'],
x['accounttype4'],
x['accounttype5'],
x['accounttype6'],
x['accounttype7'],
x['accounttype8'],
x['accounttype9'],
x['accounttype10'],
x['timestampx'],
x['process_name'],
x['accountkey'],
x['resultcode'],
x['onlinetype'],
x['discountamount'],
x['prepaidbalance'],
x['secondprepaidaccountbalance'],
str(x['secondchargingpartypaytype']),
str(x['secondchargingpartybillcycleid']),
x['secondaccountkey'],
x['chargefromprepaid'],
x['chargefrompostpaid'],
x['chargeoffundaccounts'],
x['chargefromsecondprepaidaccount'],
x['chargeoffundsecondaccounts'],
x['chargeamount1'],
x['chargeamount2'],
x['chargeamount3'],
x['chargeamount4'],
x['chargeamount5'],
x['chargeamount6'],
x['chargeamount7'],
x['chargeamount8'],
x['chargeamount9'],
x['chargeamount10'],
x['comp_cd'],
x['serviceflow'],
str(x['offercode']),
x['subscriberkey'],
x['postpaidbalance'],
x['secondpostpaidaccountbalance'],
x['chargefromsecondpostpaidaccoun'],
x['chargeofitemssecondaccounts'],
x['chargeofdurationsecondaccounts'],
str(x['contenttype']),
x['contentservicetype'],
x['cpid'],
x['messageid'],
str(x['transitionid']),
str(x['contentid']),
x['serviceid'],
x['owedfee'],
x['file_id'],
x['file_date']\
)])\

spark.createDataFrame(rdd_vas, schema = dfSchema).replace('None',None).registerTempTable('DWO_PHX_CBS_CDR_VAS')


spark.sql('''
select
  concat(  cast((51 * 1000000000000000000000000000000000000) + (ccr.serialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
                                                   as ntwrk_actvty_id,
  cast(hour(ccr.chargingtime) as int)        as hr_key,
  cast(day(ccr.chargingtime) as int)        as dy_key,
  cast(year(ccr.chargingtime) as int)        as year_key,
   case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end 				   							   as sbscrptn_id,
  ccr.chargingpartynumber                          as chrgd_msisdn,
  ccr.serialno                                     as ntwrk_acty_srl_ref_nm,
  0             as ntwrk_acty_rerated_ind,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyy-MM-dd HH:mm:ss'))
          as actvty_tmstmp,
  1             as actvty_typ_cd,
  'Rated Usage'          as actvty_typ_dsc,
  'Content'             as usg_typ_cd,
  ccr.serviceflow         as call_drctn_typ_cd,
  case  
    when  ccr.serviceflow = '1' then 'MO process'
    when  ccr.serviceflow = '2' then 'MT process'
    when  ccr.serviceflow = '3' then 'MF flow(reserved)'
    when  ccr.serviceflow = '4' then 'Read Reply'
    when  ccr.serviceflow = '5' then 'Delivery Report'
    else 'NA'
  end               as call_drctn_typ_dsc,
  ccr.resultcode          as call_cmpltn_typ_cd,
  ccr.chargingpartynumber               as orgntng_nm,
  ccr.paytype           as chrgd_subs_typ,
  from_unixtime(unix_timestamp(ccr.chargingtime,'yyyy-MM-dd HH:mm:ss'))
              as rated_tmstmp,
  case 
    when ccr.primaryoffercode is not null then ccr.primaryoffercode
    else
      concat('02',pcn.pack_code)
  end 
                                                  as prmry_offr_id,
  cast(null as string) as spplmntry_offr_id,
  ccr.accounttype1         as prmry_sub_acct_id,
  ccr.usageservicetype        as usg_srvc_typ_cd,
  ccr.onlinetype          as rtng_md_ind,
  cast(ccr.accountid as bigint)         as chrgd_account_id,
  ccr.accountkey          as acct_id,
  ccr.billcycleid          as bll_cycl_id,
  ccr.subscriberkey         as subscriberid_src,
  cast(ccr.discountamount/10000 as decimal(30,5) )     as dscnt_amt,
  case
    when ccr.paytype = '0' then ccr.prepaidbalance
    when ccr.paytype = '1' then ccr.postpaidbalance 
  end  
              as prmry_sbscrbr_blnc,
  case
    when ccr.secondchargingpartypaytype= '0' then ccr.secondprepaidaccountbalance
    when ccr.secondchargingpartypaytype= '1' then ccr.secondpostpaidaccountbalance
  end
              as scndry_sbscrbr_blnc,
  ccr.secondaccountkey        as scndry_acct_id,
  'Items'            as chrg_qty_uom_cd,
  ccr.chargefromprepaid        as prmry_acct_prepd_chrg,
  ccr.chargefrompostpaid        as prmry_acct_pstpd_chrg,
  ccr.chargeoffundaccounts       as prmry_acct_mntry_chrg,
  ccr.chargefromsecondprepaidaccount     as scndry_acct_prepd_chrg,
  ccr.chargefromsecondpostpaidaccoun     as scndry_acct_pstpd_chrg,
  ccr.chargeofitemssecondaccounts      as scndry_acct_qty_chrg,
  ccr.chargeofdurationsecondaccounts     as scndry_acct_drtn_chrg,
  ccr.chargeoffundsecondaccounts      as scndry_acct_mntry_chrg,
  ccr.contenttype                 as cntnt_typ_cd,
  ccr.contentservicetype          as cntnt_srvc_typ_cd,
  null                            as ntwrk_sesn_id,
  ccr.cpid                        as cntnt_prvdr_prty_id,
  ccr.messageid                   as mssg_id,
  ccr.transitionid                as trnsictn_id,
  ccr.contentid                   as cntnt_id,
  ccr.serviceid                   as srvc_id,
  case
    when NVL(ccr.chargeamount1,0) <0 then 2 else 1 
  end
              as cntnt_pymnt_ind,
  cast(ccr.owedfee/10000  as decimal(30,5))        as ntwrk_acty_chrg_debt_amt,
  cast((
    case when ccr.accounttype1  in (2000,2200)  then  (ccr.chargeamount1/10000.0000) else 0 end  +
    case when ccr.accounttype2  in (2000,2200)  then  (ccr.chargeamount2/10000.0000) else 0 end  +
    case when ccr.accounttype3  in (2000,2200)  then  (ccr.chargeamount3/10000.0000) else 0 end  +
    case when ccr.accounttype4  in (2000,2200)  then  (ccr.chargeamount4/10000.0000) else 0 end  +
    case when ccr.accounttype5  in (2000,2200)  then  (ccr.chargeamount5/10000.0000) else 0 end  +
    case when ccr.accounttype6  in (2000,2200)  then  (ccr.chargeamount6/10000.0000) else 0 end  +
    case when ccr.accounttype7  in (2000,2200)  then  (ccr.chargeamount7/10000.0000) else 0 end  +
    case when ccr.accounttype8  in (2000,2200)  then  (ccr.chargeamount8/10000.0000) else 0 end  +
    case when ccr.accounttype9  in (2000,2200)  then  (ccr.chargeamount9/10000.0000) else 0 end  +
    case when ccr.accounttype10 in (2000,2200)  then  (ccr.chargeamount10/10000.0000) else 0 end
  )as decimal(30,5))              as rvnue_amt,
  new_accounttype as defnd_val_id ,
  case
	when cat.measureid = 1004 	    then 'Minute'
	when cat.measureid = 1107 	    then 'KB'
	when cat.measureid = 1108 	    then 'MB'
	when cat.measureid = 1009 	    then 'GB'
    when cat.measureid in (1,1003)  then 'Second'
    when cat.measureid = 101        then 'Baht'
    when cat.measureid in (2,1106)   then 'Byte'
    when cat.measureid in (4,508)    then 'Points'
    when cat.measureid = 5          then 'Entries'
    when cat.measureid in (3,1006)   then 'Times'
    when cat.measureid in (6,1101)   then 'Items'
    when cat.measureid = 7          then 'Day'
    when cat.measureid = 502        then 'Days'
    else cast(cat.measureid as string)
end as SUB_ACCT_CHRG_UOM_CD ,
case  when cat.measureid =101 then (ccr.new_chargeamount/10000)
 else ccr.new_chargeamount
 end  AS SUB_ACCT_CHRG_AMT,
  ccr.comp_cd           as src_systm_cd,
  ccr.process_name              as process_name,
  ccr.file_id              as fle_id,
  ccr.file_date             as fle_dt
FROM DWO_PHX_CBS_CDR_VAS ccr
LEFT OUTER JOIN (select max(effc_date), pack_code, pack_type from ${DB_BASE}.dim_ccb_cs_pkpl_pcn WHERE pack_code is not NULL group by pack_code, pack_type) pcn
ON ccr.primaryofferid = pcn.pack_code
    left outer join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
left outer join (select distinct 0 as feeid , BALANCE_TYPE_ID as accounttype,101 as measureid from ${DB_BASE}.DIM_PHX_CBS_CM_BALANCE_TYPE
                where file_date = '${DATE_DATE}'
                 union all
                 select distinct 0 as feeid , FREE_UNIT_TYPE_ID as accounttype,MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.DIM_PHX_CBS_PE_FREE_UNIT_TYPE
                 where file_date = '${DATE_DATE}') cat
on ccr.new_accounttype = cat.accounttype 
''').registerTempTable('DWB_NTWRK_VAS_USG')


df_mgr = spark.sql('''
select 
null                            as seq_nbr
,BALANCE_TYPE_01                as new_accounttype
,CUR_BALANCE_01                 as new_currentacctamount
,case when oper_type_01 in (2,3) then 1
      when oper_type_01 = 0 then 0 end  as new_feetype
,CHG_BALANCE_01                 as new_chargeamount
,ADJUST_LOG_ID                          as serialno
,PRI_IDENTITY                           as chargingpartynumber
,cast(ENTRY_DATE as string)                             as chargingtime
,MAINOFFERINGID                         as primaryoffercode
,MAINOFFERINGID                         as primaryofferid
,CASE WHEN ADJUSTTYPE = '1' THEN 3907
		  WHEN CAST(REASON_CODE AS INT) >= 4000 THEN 3906
		  WHEN CAST(REASON_CODE AS INT) >= 1000 AND CAST(REASON_CODE AS INT) <= 3999 THEN 3911
		  ELSE 3919 END                 as usageservicetype
,ACCOUNT_KEY                            as accountid
,sbscrpn_id
,paytype
,CONCAT(SUBSTR(CAST(ENTRY_DATE AS STRING), 1, 4), 
       SUBSTR(CAST(ENTRY_DATE AS STRING), 6, 2), 
       '99')                            as billcycleid
,BALANCE_TYPE_01                as accounttype1
,BALANCE_TYPE_02                as accounttype2
,BALANCE_TYPE_03                as accounttype3
,BALANCE_TYPE_04                as accounttype4
,BALANCE_TYPE_05                as accounttype5
,BALANCE_TYPE_06                as accounttype6
,BALANCE_TYPE_07                as accounttype7
,BALANCE_TYPE_08                as accounttype8
,BALANCE_TYPE_09                as accounttype9
,BALANCE_TYPE_10                as accounttype10
,CUR_BALANCE_01                 as currentacctamount1
,CUR_BALANCE_02                 as currentacctamount2
,CUR_BALANCE_03                 as currentacctamount3
,CUR_BALANCE_04                 as currentacctamount4
,CUR_BALANCE_05                 as currentacctamount5
,CUR_BALANCE_06                 as currentacctamount6
,CUR_BALANCE_07                 as currentacctamount7
,CUR_BALANCE_08                 as currentacctamount8
,CUR_BALANCE_09                 as currentacctamount9
,CUR_BALANCE_10                 as currentacctamount10
,case when oper_type_01 in (2,3) then 1
      when oper_type_01 = 0 then 0 end as feetype1
,case when oper_type_02 in (2,3) then 1
      when oper_type_02 = 0 then 0 end as feetype2
,case when oper_type_03 in (2,3) then 1
      when oper_type_03 = 0 then 0 end as feetype3
,case when oper_type_04 in (2,3) then 1
      when oper_type_04 = 0 then 0 end as feetype4
,case when oper_type_05 in (2,3) then 1
      when oper_type_05 = 0 then 0 end as feetype5
,case when oper_type_06 in (2,3) then 1
      when oper_type_06 = 0 then 0 end as feetype6
,case when oper_type_07 in (2,3) then 1
      when oper_type_07 = 0 then 0 end as feetype7
,case when oper_type_08 in (2,3) then 1
      when oper_type_08 = 0 then 0 end as feetype8
,case when oper_type_09 in (2,3) then 1
      when oper_type_09 = 0 then 0 end as feetype9
,case when oper_type_10 in (2,3) then 1
      when oper_type_10 = 0 then 0 end as feetype10
,cast(ENTRY_DATE as string)                     as timestampx
,process_name
,ACCT_ID                        as accountkey
,result_code                    as resultcode
,CAST(MAINBALANCEINFO AS bigint)    as prepaidbalance
,null                           as secondchargingpartypaytype
,null                           as secondchargingpartybillcycleid
,null                           as secondaccountkey
,DEBIT_FROM_PREPAID             as chargefromprepaid
,DEBIT_FROM_POSTPAID            as chargefrompostpaid
,0                              as chargeoffundaccounts
,null                           as chargefromsecondprepaidaccount
,CHG_BALANCE_01                 as chargeamount1
,CHG_BALANCE_02                 as chargeamount2
,CHG_BALANCE_03                 as chargeamount3
,CHG_BALANCE_04                 as chargeamount4
,CHG_BALANCE_05                 as chargeamount5
,CHG_BALANCE_06                 as chargeamount6
,CHG_BALANCE_07                 as chargeamount7
,CHG_BALANCE_08                 as chargeamount8
,CHG_BALANCE_09                 as chargeamount9
,CHG_BALANCE_10                 as chargeamount10
,comp_cd
,CAST(null as string)			as offercode
,SUB_ID                         as subscriberkey
,0                              as postpaidbalance
,0                              as chargefromsecondpostpaidaccoun
,MainOfferingID                 as offerid
,CAST(reason_code AS bigint)    as reasoncode
,null                           as diametersessionid
,ADJUST_TRANS_ID                as transitionid
,file_id
,file_date
from ${DB_ODS}.dwo_phx_cbs_cdr_adj
where file_date_p =  '${DATE_DATE}'
and result_code=0
and PAYTYPE = '0'
and ADJUSTTYPE <> '1' and cast(reason_code as int) >= 4000 --usageservicetype = 3906
and cast(reason_code as int) in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
''')

dfSchemaMgr = StructType([
StructField('seq_nbr', LongType() , True) ,
StructField('new_accounttype', LongType() , True) ,
StructField('new_currentacctamount', LongType() , True) ,
StructField('new_feetype', LongType() , True) ,
StructField('new_chargeamount', LongType() , True) ,
StructField('serialno', LongType() , True) ,
StructField('chargingpartynumber', StringType() , True) ,
StructField('chargingtime', StringType() , True) ,
StructField('primaryoffercode', StringType() , True) ,
StructField('primaryofferid', StringType() , True) ,
StructField('usageservicetype', LongType() , True) ,
StructField('accountid', StringType() , True) ,
StructField('sbscrpn_id', LongType() , True) ,
StructField('paytype', StringType() , True) ,
StructField('billcycleid', StringType() , True) ,
StructField('accounttype1', LongType() , True) ,
StructField('accounttype2', LongType() , True) ,
StructField('accounttype3', LongType() , True) ,
StructField('accounttype4', LongType() , True) ,
StructField('accounttype5', LongType() , True) ,
StructField('accounttype6', LongType() , True) ,
StructField('accounttype7', LongType() , True) ,
StructField('accounttype8', LongType() , True) ,
StructField('accounttype9', LongType() , True) ,
StructField('accounttype10', LongType() , True) ,
StructField('feetype1', LongType() , True) ,
StructField('feetype2', LongType() , True) ,
StructField('feetype3', LongType() , True) ,
StructField('feetype4', LongType() , True) ,
StructField('feetype5', LongType() , True) ,
StructField('feetype6', LongType() , True) ,
StructField('feetype7', LongType() , True) ,
StructField('feetype8', LongType() , True) ,
StructField('feetype9', LongType() , True) ,
StructField('feetype10', LongType() , True) ,
StructField('timestampx', StringType() , True) ,
StructField('process_name', StringType() , True) ,
StructField('accountkey', LongType() , True) ,
StructField('resultcode', LongType() , True) ,
StructField('prepaidbalance', LongType() , True) ,
StructField('secondchargingpartypaytype', StringType() , True) ,
StructField('secondchargingpartybillcycleid', StringType() , True) ,
StructField('secondaccountkey', LongType() , True) ,
StructField('chargefromprepaid', LongType() , True) ,
StructField('chargefrompostpaid', LongType() , True) ,
StructField('chargeoffundaccounts', LongType() , True) ,
StructField('chargefromsecondprepaidaccount', LongType() , True) ,
StructField('chargeamount1', LongType() , True) ,
StructField('chargeamount2', LongType() , True) ,
StructField('chargeamount3', LongType() , True) ,
StructField('chargeamount4', LongType() , True) ,
StructField('chargeamount5', LongType() , True) ,
StructField('chargeamount6', LongType() , True) ,
StructField('chargeamount7', LongType() , True) ,
StructField('chargeamount8', LongType() , True) ,
StructField('chargeamount9', LongType() , True) ,
StructField('chargeamount10', LongType() , True) ,
StructField('comp_cd', StringType() , True) ,
StructField('offercode', StringType() , True) ,
StructField('subscriberkey', LongType() , True) ,
StructField('postpaidbalance', LongType() , True) ,
StructField('chargefromsecondpostpaidaccoun', LongType() , True) ,
StructField('offerid', StringType() , True) ,
StructField('reasoncode', LongType() , True) ,
StructField('diametersessionid', StringType() , True) ,
StructField('transitionid', StringType() , True) ,
StructField('file_id', LongType() , True) ,
StructField('file_date', StringType() , True)
])

rdd_mgr = df_mgr.rdd.flatMap(lambda x: [(
x['seq_nbr'],
x['new_accounttype'],
x['new_currentacctamount'],
x['new_feetype'],
x['new_chargeamount'],
x['serialno'],
x['chargingpartynumber'],
x['chargingtime'],
x['primaryoffercode'],
x['primaryofferid'],
x['usageservicetype'],
x['accountid'],
x['sbscrpn_id'],
x['paytype'],
x['billcycleid'],
x['accounttype1'],
x['accounttype2'],
x['accounttype3'],
x['accounttype4'],
x['accounttype5'],
x['accounttype6'],
x['accounttype7'],
x['accounttype8'],
x['accounttype9'],
x['accounttype10'],
x['feetype1'],
x['feetype2'],
x['feetype3'],
x['feetype4'],
x['feetype5'],
x['feetype6'],
x['feetype7'],
x['feetype8'],
x['feetype9'],
x['feetype10'],
x['timestampx'],
x['process_name'],
x['accountkey'],
x['resultcode'],
x['prepaidbalance'],
str(x['secondchargingpartypaytype']),
str(x['secondchargingpartybillcycleid']),
x['secondaccountkey'],
x['chargefromprepaid'],
x['chargefrompostpaid'],
x['chargeoffundaccounts'],
x['chargefromsecondprepaidaccount'],
x['chargeamount1'],
x['chargeamount2'],
x['chargeamount3'],
x['chargeamount4'],
x['chargeamount5'],
x['chargeamount6'],
x['chargeamount7'],
x['chargeamount8'],
x['chargeamount9'],
x['chargeamount10'],
x['comp_cd'],
str(x['offercode']),
x['subscriberkey'],
x['postpaidbalance'],
x['chargefromsecondpostpaidaccoun'],
str(x['offerid']),
x['reasoncode'],
str(x['diametersessionid']),
str(x['transitionid']),
x['file_id'],
x['file_date']\
)])\

spark.createDataFrame(rdd_mgr, schema = dfSchemaMgr).replace('None',None).registerTempTable('DWO_PHX_CBS_CDR_MGR')


spark.sql('''
select
  concat(  cast((61 * 1000000000000000000000000000000000000) + (ccr.serialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
                                                   as ntwrk_actvty_id,
  cast(hour(ccr.chargingtime) as int)        as hr_key,
  cast(day(ccr.chargingtime) as int)        as dy_key,
  cast(month(ccr.chargingtime) as int)        as year_key,
     case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end 				   							   as sbscrptn_id,
  ccr.chargingpartynumber               as chrgd_msisdn,
  ccr.serialno          as ntwrk_acty_srl_ref_nm,
  0             as ntwrk_acty_rerated_ind,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyy-MM-dd HH:mm:ss'))
              as actvty_tmstmp,
  1             as actvty_typ_cd,
  'Rated Usage'          as actvty_typ_dsc,
  'Content'             as usg_typ_cd,
  '1'             as call_drctn_typ_cd,
  'MO process'          as call_drctn_typ_dsc,
  ccr.resultcode          as call_cmpltn_typ_cd,
  ccr.chargingpartynumber               as orgntng_nm,
  ccr.paytype           as chrgd_subs_typ,
  from_unixtime(unix_timestamp(ccr.chargingtime,'yyyy-MM-dd HH:mm:ss'))
              as rated_tmstmp,
  case 
    when ccr.primaryoffercode is not null then ccr.primaryoffercode
    else
      concat('02',pcn.pack_code)
  end 
              as prmry_offr_id,
  cast(null as string) as spplmntry_offr_id,
  ccr.accounttype1         as prmry_sub_acct_id,
  CASE ccr.reasoncode
    WHEN 5392 THEN 1814
    WHEN 5395 THEN 1810
    WHEN 5396 THEN 1811
    WHEN 5397 THEN 1812
    WHEN 5398 THEN 1829
    WHEN 5399 THEN 1813
    WHEN 5400 THEN 1800
    WHEN 5401 THEN 1806
  END
              as usg_srvc_typ_cd,
  1             as rtng_md_ind,
  cast(ccr.accountid as bigint)         as chrgd_account_id,
  ccr.accountkey          as acct_id,
  ccr.billcycleid          as bll_cycl_id,
  ccr.subscriberkey         as subscriberid_src,
  0             as dscnt_amt,
  case
    when ccr.paytype = '0' then ccr.prepaidbalance
    when ccr.paytype = '1' then ccr.postpaidbalance
  end 
              as prmry_sbscrbr_blnc,
  null             as scndry_sbscrbr_blnc,
  ccr.secondaccountkey        as scndry_acct_id,
  'Items'            as chrg_qty_uom_cd,
  ccr.chargefromprepaid        as prmry_acct_prepd_chrg,
  ccr.chargefrompostpaid        as prmry_acct_pstpd_chrg,
  ccr.chargeoffundaccounts       as prmry_acct_mntry_chrg,
  ccr.chargefromsecondprepaidaccount     as scndry_acct_prepd_chrg,
  ccr.chargefromsecondpostpaidaccoun     as scndry_acct_pstpd_chrg,
  null               as scndry_acct_qty_chrg,
  null               as scndry_acct_drtn_chrg,
  null                as scndry_acct_mntry_chrg,
  null                as cntnt_typ_cd,
  null                as cntnt_srvc_typ_cd,
  ccr.diametersessionid        as ntwrk_sesn_id,
  null            as cntnt_prvdr_prty_id,
  null            as mssg_id,
  ccr.transitionid          as trnsictn_id,
  null             as cntnt_id,
  null             as srvc_id,
  null             as cntnt_pymnt_ind,
  0              as ntwrk_acty_chrg_debt_amt,
cast((
    case when ccr.accounttype1  in (2000,2200) and feetype1 = 1 then (ccr.chargeamount1/10000.0000) * -1 else (ccr.chargeamount1/10000.0000) end  +
    case when ccr.accounttype2  in (2000,2200) and feetype2 = 1 then (ccr.chargeamount2/10000.0000) * -1 else (ccr.chargeamount2/10000.0000) end  +
    case when ccr.accounttype3  in (2000,2200) and feetype3 = 1 then (ccr.chargeamount3/10000.0000) * -1 else (ccr.chargeamount3/10000.0000) end  +
    case when ccr.accounttype4  in (2000,2200) and feetype4 = 1 then (ccr.chargeamount4/10000.0000) * -1 else (ccr.chargeamount4/10000.0000) end  +
    case when ccr.accounttype5  in (2000,2200) and feetype5 = 1 then (ccr.chargeamount5/10000.0000) * -1 else (ccr.chargeamount5/10000.0000) end  +
    case when ccr.accounttype6  in (2000,2200) and feetype6 = 1 then (ccr.chargeamount6/10000.0000) * -1 else (ccr.chargeamount6/10000.0000) end  +
    case when ccr.accounttype7  in (2000,2200) and feetype7 = 1 then (ccr.chargeamount7/10000.0000) * -1 else (ccr.chargeamount7/10000.0000) end  +
    case when ccr.accounttype8  in (2000,2200) and feetype8 = 1 then (ccr.chargeamount8/10000.0000) * -1 else (ccr.chargeamount8/10000.0000) end  +
    case when ccr.accounttype9  in (2000,2200) and feetype9 = 1 then (ccr.chargeamount9/10000.0000) * -1 else (ccr.chargeamount8/10000.0000) end  +
    case when ccr.accounttype10 in (2000,2200) and feetype10 = 1 then (ccr.chargeamount10/10000.0000) * -1 else (ccr.chargeamount10/10000.0000) end
  )as decimal(30,5))              as rvnue_amt, 
  new_accounttype as defnd_val_id ,
     case
	when cat.measureid = 1004 	    then 'Minute'
	when cat.measureid = 1107 	    then 'KB'
	when cat.measureid = 1108 	    then 'MB'
	when cat.measureid = 1009 	    then 'GB'
    when cat.measureid in (1,1003)  then 'Second'
    when cat.measureid = 101        then 'Baht'
    when cat.measureid in (2,1106)   then 'Byte'
    when cat.measureid in (4,508)    then 'Points'
    when cat.measureid = 5          then 'Entries'
    when cat.measureid in (3,1006)   then 'Times'
    when cat.measureid in (6,1101)   then 'Items'
    when cat.measureid = 7          then 'Day'
    when cat.measureid = 502        then 'Days'
    else cast(cat.measureid as string)
end as SUB_ACCT_CHRG_UOM_CD ,
 case 
   when cat.measureid = 101 and ccr.new_feetype = 1 then (ccr.new_chargeamount/10000.0000) * (-1)
   when cat.measureid = 101 and ccr.new_feetype <> 1 then (ccr.new_chargeamount/10000.0000)
   else new_chargeamount
  end  AS SUB_ACCT_CHRG_AMT,
  ccr.comp_cd           as src_systm_cd,
  ccr.process_name              as process_name,
  ccr.file_id             as fle_id,
  ccr.file_date             as fle_dt
FROM DWO_PHX_CBS_CDR_MGR ccr 
LEFT OUTER JOIN (select max(effc_date), pack_code, pack_type from ${DB_BASE}.dim_ccb_cs_pkpl_pcn WHERE pack_code is not NULL group by pack_code, pack_type) pcn
  ON ccr.primaryofferid = pcn.pack_code
    left outer join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyy-MM-dd HH:mm:ss')) between lkp.start_date  and lkp.end_date
left outer join (select distinct 0 as feeid , BALANCE_TYPE_ID as accounttype,101 as measureid from ${DB_BASE}.DIM_PHX_CBS_CM_BALANCE_TYPE
                 where file_date = '${DATE_DATE}'
                 union all
                 select distinct 0 as feeid , FREE_UNIT_TYPE_ID as accounttype,MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.DIM_PHX_CBS_PE_FREE_UNIT_TYPE
                 where file_date = '${DATE_DATE}') cat
on ccr.new_accounttype = cat.accounttype 
''').registerTempTable('DWB_NTWRK_MGR_USG')


spark.sql('''
select 
	USG_SRVC_PROD_ID,
	CALL_NATION,
	USG_SRVC_PROD_NM,
	CALL_TYPE_CAT,
	CALL_TYPE_GRP,
	CALL_TYPE_SUB_GRP,
	DATA_CHRG_METH,
    DATA_CONNECTIVITY
From ${DB_BASE}.DWR_DIM_USG_SVC_TYPE
Where to_date(rcrd_end_dt)='9999-12-31'
''').registerTempTable('DWR_DIM_USG_SVC_TYPE')

spark.sql('''
 SELECT CAST(DEFND_VAL_SRC_CD_VAL AS STRING) AS DEFND_VAL_SRC_CD_VAL,
        DEFND_VAL_CLASS_TYPE_GRP_NM
 FROM ${DB_AGG}.MAPP_POCKET
 GROUP BY 1,2
''').registerTempTable('USAGE_USG_TMP3')


spark.sql('''
INSERT INTO TABLE ${DB_COMMON}.USG_A_VAS_USAGE_DAILY_PRE
SELECT
    RATED_TMSTMP AS NTWK_ACTY_START_DTTM,
    Case When COALESCE(B.CALL_NATION,'N/A') = 'Roaming' Then 'IR' Else 'Domestic' End AS CALL_SRVC_TYPE_CD,
    B.USG_SRVC_PROD_NM AS USG_SRVC_PROD_NM,
    B.CALL_TYPE_CAT AS CALL_TYPE_CAT,
    B.CALL_TYPE_GRP AS CALL_TYPE_GRP,
    B.CALL_TYPE_SUB_GRP AS CALL_TYPE_SUB_GRP,
    B.DATA_CHRG_METH AS DATA_CHRG_METH,
    NTWRK_ACTY_RERATED_IND AS NTWRK_ACTY_RERATED_IND,
    SBSCRPTN_ID AS CHRGD_SBSCRPN_ID,
    CHRGD_MSISDN AS CHRGD_ACCS_METH_ID,
    CALL_DRCTN_TYP_CD AS NTWK_ACTY_DIRCTN_CD,
    CALL_DRCTN_TYP_DSC AS NTWK_ACTY_DIRCTN_DSC,
    CHRGD_SUBS_TYP AS PRE_PST_NOW_PMT_CD,
    ORGNTNG_NM AS ORIGNG_SRVC_NUM_VAL,
    PRMRY_OFFR_ID AS PRIM_OFFER_ID,
    SPPLMNTRY_OFFR_ID AS PRIM_PROD_ID,
    RTNG_MD_IND AS RTNG_ONLINE_OFFLINE_IND,
    CHRGD_ACCOUNT_ID AS CHRGD_ACCT_ID,
    BLL_CYCL_ID AS BLL_CYCL_ID, 
    COALESCE(PRMRY_SBSCRBR_BLNC,0)/10000.00 AS PRMRY_SBSCRBR_BLNC,
    COALESCE(SCNDRY_SBSCRBR_BLNC,0)/10000.00 AS SCNDRY_SBSCRBR_BLNC,
    SCNDRY_ACCT_ID AS SCNDRY_ACCT_ID,
    NULL AS CALL_TYPE_CD,
    1 AS NCALL,
    NULL AS CHRG_DUR_UOM_CD,
    concat(CNTNT_PRVDR_PRTY_ID,'_',SRVC_ID,'_',COALESCE(CNTNT_ID,'-1'),'_',CNTNT_SRVC_TYP_CD,'_',COALESCE(CNTNT_TYP_CD,'-1')) AS CONTNT_ITEM_PROD_ID,
    CASE WHEN process_name LIKE '%_mgr_%' THEN 2 ELSE CNTNT_PYMNT_IND END AS CNTNT_PYMNT_IND,
    SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501') AND SUB_ACCT_CHRG_UOM_CD <> 'Baht'  THEN 1 ELSE 0 END) AS VAS_IND_POCK,
    0 AS NTWK_ACTY_CHRG_DEBT_AMT,
    SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END)  AS NTWK_ACTY_CHRG_AMT_MAIN,
    SUM(CASE WHEN DEFND_VAL_ID = '2500' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END)  AS NTWK_ACTY_CHRG_AMT_BONUS,
    SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END) AS NTWK_ACTY_CHRG_AMT_ALL_BONUS,
    SUM(CASE WHEN DEFND_VAL_ID = '2501' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END) AS NTWK_ACTY_CHRG_AMT_BONUS_HAPPY,
    SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END)  AS NTWK_ACTY_CHRG_AMT_OTHER,
    SUM(CASE WHEN DEFND_VAL_ID = '2200' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END)  AS NTWK_ACTY_CHRG_AMT_LOAN,
    COALESCE(DSCNT_AMT,0)/10000.00  AS NTWK_ACTY_TTL_DISC_AMT,
    (COALESCE(PRMRY_ACCT_PREPD_CHRG,0) + COALESCE(PRMRY_ACCT_PSTPD_CHRG,0))/10000.00  AS PRMRY_ACCT_TTL_CHRG_AMT,
    COALESCE(PRMRY_ACCT_PREPD_CHRG,0)/10000.00 AS PRMRY_ACCT_PREPD_CHRG_AMT,
    COALESCE(PRMRY_ACCT_PSTPD_CHRG,0)/10000.00 AS PRMRY_ACCT_PSTPD_CHRG_AMT,
    COALESCE(PRMRY_ACCT_MNTRY_CHRG,0)/10000.00 AS PRMRY_ACCT_FUND_CHRG_AMT,
    COALESCE(SCNDRY_ACCT_PREPD_CHRG,0)/10000.00 AS SCNDRY_ACCT_PREPD_CHRG_AMT,
    COALESCE(SCNDRY_ACCT_QTY_CHRG,0) AS SCNDRY_ACCT_FREE_CALL_QTY,
    COALESCE(SCNDRY_ACCT_DRTN_CHRG,0)  AS SCNDRY_ACCT_FREE_DUR_SEC,
    COALESCE(SCNDRY_ACCT_MNTRY_CHRG,0)/10000.00 AS SCNDRY_ACCT_FUND_CHRG_AMT,
    COALESCE(NTWRK_ACTY_CHRG_DEBT_AMT,0) AS NTWRK_ACTY_CHRG_DEBT_AMT,
    NULL AS ATX_PROD_ID,
    PRMRY_SUB_ACCT_ID AS PRIM_DEFND_VAL_ID,
    USG_SRVC_TYP_CD AS USG_SRVC_PROD_ID,
    COALESCE(RVNUE_AMT,0) AS NTWK_ACTY_CHRG_AMT,
    SRC_SYSTM_CD AS COMP_CD,
    FLE_DT AS FILE_DT,
    PROCESS_NAME,
    ${EXECUTION_ID} AS EXECUTION_ID,
    0  AS CHRG_BYTE_OTHER,
    0 AS CHRG_BYTE,
    0 AS CHRG_TIME_OTHER,
    0 AS CHRG_TIME,
    NULL AS TRMNG_ACCS_METH_ID,
    'Content' AS USG_TYPE_CD,
    A.NTWRK_ACTVTY_ID,
    B.CALL_NATION AS CALL_NATION,
    B.DATA_CONNECTIVITY AS DATA_CONNECTIVITY,
    A.ACTVTY_TMSTMP,
    HR_KEY AS HR ,
    0  AS NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT,
	0  AS NTWK_ACTY_SUB_SEQ_REF_NUM,
    '${DATE_DATE}' AS DATA_DT
FROM  ( SELECT * FROM  DWB_NTWRK_MGR_USG UNION ALL SELECT * FROM DWB_NTWRK_VAS_USG ) AS A
LEFT JOIN DWR_DIM_USG_SVC_TYPE AS B
    ON A.USG_SRVC_TYP_CD = B.USG_SRVC_PROD_ID
LEFT JOIN USAGE_USG_TMP3 AS F
   ON A.DEFND_VAL_ID = F.DEFND_VAL_SRC_CD_VAL
    group by  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27, 29, 36,37,38,39,40,41,42,43,44,45,46,47,48,49,50 ,
51,52,53,54, 55,56,57,58,59,60,61,62,63,64,65,66
''')


