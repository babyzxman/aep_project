#######################################################################
#  Script               :  Transform_OLAP_SUSAGE_SUSAGE_USG_A_MMS_USAGE_DAILY_PRE_001.py
#  Project              :  DTAC - AEP
#  Process name    	    :  SUSAGE_USG_A_MMS_USAGE_DAILY_PRE.sql 
#  Team                 :  BI
#  Developer        	:  Owat
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_SMS_USAGE_DAILY_PRE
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
#  1.0     Owat                         2021-07-21           Initial Version
#  1.1     Varaporn L.                  2025-03-19           Revised source table to be dwo_phx_cbs_cdr_mms
#  1.2     Varaporn L.                  2025-08-13           Change INSERT OVERWRITE to INSERT INTO
#  ---------------------------------------------------------------------
########################################################################*/
from pyspark.context import SparkContext
from pyspark.sql.functions import *
from pyspark.sql import *
from pyspark.sql.types import DoubleType,StructType,StructField, StringType, LongType
import sys

spark = SparkSession.builder.getOrCreate()
sc = spark.sparkContext
sc.setLogLevel('ERROR')
spark.conf.set('hive.exec.dynamic.partition', 'true')
spark.conf.set('hive.exec.dynamic.partition.mode', 'nonstrict')
spark.conf.set('spark.sql.autoBroadcastJoinThreshold', 100000000)


df_mms = spark.sql('''
select 
CAST(BALANCE_TYPE_01 AS STRING)                as defnd_val_id
,ACTUAL_USAGE                   as defnd_val_chrg_dur_meas
,CHG_BALANCE_01                 as chargeamt
,CDR_ID                         as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as subsequence
,SRC_CDR_NO                     as sourcesubsequence
,CHARGINGPARTYNUMBER            as chargingpartynumber
,CHARGINGTIME                   as chargingtime
,cast(null as string)           as offercodelist
,CAST(MAINOFFERINGID   AS STRING) as primaryoffercode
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
,date_format(CREATE_DATE,'yyyyMMddHHmmss')                     as timestampx
,process_name
,callinghomenetworkcode
,callingroamnetworkcode
,DEFAULT_ACCT_ID                as accountkey
,callingcellid
,result_code                    as resultcode
,roamstate
,callingpartynumber
,callingpartyimsi
,imei
,callinghomecountrycode
,callinghomeareanumber
,ONLINECHARGINGFLAG             as onlinetype
,callingroamcountrycode
,callingroamareanumber
,0                              as discountamount
,0                              as postpaidbalance
,cast(null as bigint)             as secondpostpaidaccountbalance
,cast(null as string)           as secondchargingpartypaytype
,cast(null as string)           as secondchargingpartybillcycleid
,cast(null as string)           as secondaccountkey
,cast(null as string)           as homezoneid
,DEBIT_FROM_PREPAID             as chargefromprepaid
,DEBIT_FROM_POSTPAID            as chargefrompostpaid
,DEBIT_AMOUNT                   as chargeoffundaccounts
,cast(null as bigint)             as chargefromsecondprepaidaccount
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
,CALLEDHOMENETWORKCODE
,CALLEDROAMNETWORKCODE
,CALLEDPARTYNUMBER
,cast(null as bigint)             as chargebyroamingpartner
,serviceflow
,ONNETINDICATOR
,CALLEDCELLID
,calledpartyimsi
,CALLEDHOMECOUNTRYCODE
,CALLEDHOMEAREANUMBER
,chargepartyindicator
,cast(MAINBALANCEINFO as bigint)                as prepaidbalance
,cast(null as bigint)             as secondprepaidaccountbalance
,FREE_UNIT_AMOUNT_OF_TIMES      as chargeofitemsaccounts
,cast(null as bigint)             as chargefromsecondpostpaidaccoun
,cast(null as bigint)             as chargeofitemssecondaccounts
,calledroamcountrycode
,calledroamareanumber
,FREE_UNIT_AMOUNT_OF_DURATION   as chargeofdurationaccounts
,cast(null as bigint)             as chargeofdurationsecondaccounts
,message_type
,mmsid
,file_id
,file_date
from ${DB_ODS}.dwo_phx_cbs_cdr_mms
where file_date_p =  '${DATE_DATE}' 
and result_code=0
and PAYTYPE = '0'
and (CHG_BALANCE_01 <> 0 or CHG_BALANCE_02 <> 0 or CHG_BALANCE_03 <> 0 or CHG_BALANCE_04 <> 0  or CHG_BALANCE_05 <> 0 
or CHG_BALANCE_06 <> 0  or CHG_BALANCE_07 <> 0  or CHG_BALANCE_08 <> 0 or CHG_BALANCE_09 <> 0  or CHG_BALANCE_10 <> 0 )''')


#df_mms.registerTempTable('DWO_PHX_CBS_CDR_MMS')

dfSchema = StructType([
StructField('defnd_val_id', StringType() , True) ,
StructField('defnd_val_chrg_dur_meas', StringType() , True) , 
StructField('chargeamt', StringType() , True) ,
StructField('serialno', LongType() , True) ,
StructField('sourceserialno', LongType() , True) ,
StructField('subsequence', LongType() , True) ,
StructField('sourcesubsequence', LongType() , True) ,
StructField('chargingpartynumber', StringType() , True) ,
StructField('chargingtime', StringType() , True) ,
StructField('offercodelist', StringType() , True) ,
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
StructField('callinghomenetworkcode', LongType() , True) ,
StructField('callingroamnetworkcode', LongType() , True) ,
StructField('accountkey', LongType() , True) ,
StructField('callingcellid', StringType() , True) ,
StructField('resultcode', LongType() , True) ,
StructField('roamstate', StringType() , True) ,
StructField('callingpartynumber', StringType() , True) ,
StructField('callingpartyimsi', StringType() , True) ,
StructField('imei', StringType() , True) ,
StructField('callinghomecountrycode', LongType() , True) ,
StructField('callinghomeareanumber', LongType() , True) ,
StructField('onlinetype', StringType() , True) ,
StructField('callingroamcountrycode', LongType() , True) ,
StructField('callingroamareanumber', LongType() , True) ,
StructField('discountamount', LongType() , True) ,
StructField('postpaidbalance', LongType() , True) ,
StructField('secondpostpaidaccountbalance', LongType() , True) ,
StructField('secondchargingpartypaytype', StringType() , True) ,
StructField('secondchargingpartybillcycleid', StringType() , True) ,
StructField('secondaccountkey', StringType() , True) ,
StructField('homezoneid', StringType() , True) ,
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
StructField('CALLEDHOMENETWORKCODE', LongType() , True) ,
StructField('CALLEDROAMNETWORKCODE', LongType() , True) ,
StructField('CALLEDPARTYNUMBER', StringType() , True) ,
StructField('chargebyroamingpartner', LongType() , True) ,
StructField('serviceflow', StringType() , True) ,
StructField('ONNETINDICATOR', StringType() , True) ,
StructField('CALLEDCELLID', StringType() , True) ,
StructField('calledpartyimsi', StringType() , True) ,
StructField('CALLEDHOMECOUNTRYCODE', LongType() , True) ,
StructField('CALLEDHOMEAREANUMBER', LongType() , True) ,
StructField('chargepartyindicator', StringType() , True) ,
StructField('prepaidbalance', LongType() , True) ,
StructField('secondprepaidaccountbalance', LongType() , True) ,
StructField('chargeofitemsaccounts', LongType() , True) ,
StructField('chargefromsecondpostpaidaccoun', LongType() , True) ,
StructField('chargeofitemssecondaccounts', LongType() , True) ,
StructField('calledroamcountrycode', LongType() , True) ,
StructField('calledroamareanumber', LongType() , True) ,
StructField('chargeofdurationaccounts', LongType() , True) ,
StructField('chargeofdurationsecondaccounts', LongType() , True) ,
StructField('message_type', LongType() , True) ,
StructField('mmsid', StringType() , True) ,
StructField('file_id', LongType() , True) ,
StructField('file_date', StringType() , True) 
])



rdd_mms = df_mms.rdd.flatMap(lambda x: [(
x['defnd_val_id'],
x['defnd_val_chrg_dur_meas'],
x['chargeamt'],
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']),
str(x['primaryoffercode']),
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
x['callinghomenetworkcode'],
x['callingroamnetworkcode'],
x['accountkey'],
str(x['callingcellid']),
x['resultcode'],
x['roamstate'],
x['callingpartynumber'],
x['callingpartyimsi'],
str(x['imei']),
x['callinghomecountrycode'],
x['callinghomeareanumber'],
x['onlinetype'],
x['callingroamcountrycode'],
x['callingroamareanumber'],
x['discountamount'],
x['postpaidbalance'],
x['secondpostpaidaccountbalance'],
str(x['secondchargingpartypaytype']),
str(x['secondchargingpartybillcycleid']),
x['secondaccountkey'],
x['homezoneid'],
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
x['CALLEDHOMENETWORKCODE'],
x['CALLEDROAMNETWORKCODE'],
x['CALLEDPARTYNUMBER'],
x['chargebyroamingpartner'],
x['serviceflow'],
x['ONNETINDICATOR'],
str(x['CALLEDCELLID']),
str(x['calledpartyimsi']),
x['CALLEDHOMECOUNTRYCODE'],
x['CALLEDHOMEAREANUMBER'],
x['chargepartyindicator'],
x['prepaidbalance'],
x['secondprepaidaccountbalance'],
x['chargeofitemsaccounts'],
x['chargefromsecondpostpaidaccoun'],
x['chargeofitemssecondaccounts'],
x['calledroamcountrycode'],
x['calledroamareanumber'],
x['chargeofdurationaccounts'],
x['chargeofdurationsecondaccounts'],
x['message_type'],
x['mmsid'],
x['file_id'],
x['file_date']\
)])\


spark.createDataFrame(rdd_mms, schema = dfSchema).replace('None',None).registerTempTable('DWO_PHX_CBS_CDR_MMS')

spark.sql('''
select  chargingpartynumber , chargingtime , skey_sub_id
from 
( 
 select chargingpartynumber , chargingtime 
from DWO_PHX_CBS_CDR_MMS ccs
group by  chargingpartynumber , chargingtime 
) ccs
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp) lkp 
on lkp.msisdn_encr = ccs.chargingpartynumber 
and from_unixtime(unix_timestamp(ccs.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
''').registerTempTable('LKP_SUBR')


spark.sql('''
select  calledpartynumber ,  from_unixtime(unix_timestamp(ccs.timestampx, 'yyyyMMddHHmmss')) as timestampx , skey_sub_id
from 
( 
 select calledpartynumber , timestampx 
from DWO_PHX_CBS_CDR_MMS ccs
group by  calledpartynumber , timestampx 
) ccs
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp) lkp 
on lkp.msisdn_encr = ccs.calledpartynumber 
and from_unixtime(unix_timestamp(ccs.timestampx, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
''').registerTempTable('LKP_B')


spark.sql('''
select         
  case when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 
     concat( cast(((41 *1000000000000000000000000000000000000) + (ccr.sourceserialno *10000000000000000000) + (ccr.sourcesubsequence *10000000000000)) as string), substr(ccr.chargingpartynumber,1,14))
else
     concat( cast(((41 *1000000000000000000000000000000000000) + (ccr.serialno *10000000000000000000) + (ccr.subsequence *10000000000000)) as string), substr(ccr.chargingpartynumber,1,14)) 	 
end as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int)      as hr_key,
  cast(substr(ccr.chargingtime,7,2) as int)      as dy_key,
  cast(substr(ccr.chargingtime,1,4) as int)      as year_key,            
  ccr.serialno           as ntwrk_acty_srl_ref_nm,
  ccr.subsequence       as ntwrk_acty_sub_seq_ref_nm,   
  case 
   when ccr.sourceserialno is not null and sourceserialno !=0 then 1 else 0
  end            as ntwrk_acty_rerated_ind,
    case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end 				   as sbscrptn_id,
  ccr.chargingpartynumber       as chrgd_msisdn, 
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss')) as actvty_tmstmp,
  ccr.accountkey         as acct_id,
  1            as actvty_drtn,
  'Items'           as actvty_drtn_uom_cd,
  1             as actvty_typ_cd,
  case when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 'Rerated Usage'
  else  'Rated Usage'   end     as actvty_typ_dsc,
  ccr.chargebyroamingpartner      as ntwrk_acty_roamg_prtnr_chrg_amt,
  'MMS'           as usg_typ_cd,
  ccr.serviceflow        as call_drctn_typ_cd,
  ccr.onnetindicator        as usg_sb_typ_cd,
  case 
    when ccr.onnetindicator='0' then 'Onnet'
             when ccr.onnetindicator='1' then 'Offnet'
    else 'NA'
  end            as usg_sb_typ_dsc,
  substr(trim(ccr.callingcellid),6,5)    as cllng_lac,
  substr(trim(ccr.callingcellid),11,5)   as cllng_ci,
  ccr.resultcode         as call_cmpltn_typ_cd,
  ccr.paytype          as chrgd_subs_typ,
  ccr.roamstate         as rmng_typ_cd,
  case 
   when ccr.roamstate='0' then 'No roaming'
   when ccr.roamstate='1' then 'Roaming within charging area'
   when ccr.roamstate='2' then 'Roaming out of charging area'
   when ccr.roamstate='3' then 'International Roaming'
   when ccr.roamstate='4' then \"Other subscriber roaming on DTAC's network\"
   when ccr.roamstate='5' then 'DTAC subscriber roaming on another network'
   else 'NA'
  end            as wrls_rmr_typ_dsc,
  ccr.callingpartynumber       as orgntng_nm,
  ccr.callingcellid        as orgntng_cellid,
  ccr.calledcellid        as trmntng_cellid,
  ccr.calledpartynumber       as trmntng_nm,
  ccr.callingpartyimsi       as orgntng_imsi_nm,
  ccr.calledpartyimsi       as trmntng_imsi_nm,
  case when ccr.CHARGINGPARTYNUMBER = ccr.CALLINGPARTYNUMBER then ccr.imei end as orgntng_imei_nm,
  case when ccr.CHARGINGPARTYNUMBER = ccr.CALLEDPARTYNUMBER then ccr.imei end as trmntng_imei_nm,
  case
   when ccr.callinghomecountrycode=1 and ccr.callinghomeareanumber=999 then 'PRM1USA'
   when ccr.callinghomecountrycode=1 and ccr.callinghomeareanumber <> 999 then 'PRM1CANADA'
   when ccr.callinghomecountrycode=7 and ccr.callinghomeareanumber=999 then 'PRM7RUSSIA'
   when ccr.callinghomecountrycode=7 and ccr.callinghomeareanumber <> 999 then 'PRM7KAZAKHSTAN'
   else cast(ccr.callinghomecountrycode as string)
  end            as orgntng_hme_cntry_cd,
  case
   when ccr.CALLEDHOMECOUNTRYCODE=1 and ccr.CALLEDHOMEAREANUMBER=999 then 'PRM1USA'
   when ccr.CALLEDHOMECOUNTRYCODE=1 and ccr.CALLEDHOMEAREANUMBER <> 999 then 'PRM1CANADA'
   when ccr.CALLEDHOMECOUNTRYCODE=7 and ccr.CALLEDHOMEAREANUMBER=999 then 'PRM7RUSSIA'
   when ccr.CALLEDHOMECOUNTRYCODE=7 and ccr.CALLEDHOMEAREANUMBER <> 999 then 'PRM7KAZAKHSTAN'
   else cast(ccr.CALLEDHOMECOUNTRYCODE as string)
  end             as trmntng_hme_cntry_cd,
  ccr.callinghomenetworkcode       as orgntng_hme_ntwrk_oprtr_cd,
  ccr.calledhomenetworkcode        as trmntng_hme_ntwrk_oprtr_cd,
  from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss'))      
               as rated_tmstmp,
case  when ccr.primaryoffercode is not null then ccr.primaryoffercode
else concat('02',pcn.pack_code)
 end as prmry_offr_id,
 null              as spplmntry_offr_id,
  ccr.onlinetype          as rtng_md_ind,
  cast(ccr.accountid as bigint)        as chrgd_account_id,
  ccr.billcycleid          as bll_cycl_id,
  ccr.chargepartyindicator       as chrg_typ_cd,
  ccr.sbscrpn_id         as subscriberid_src,
  ccr.callingroamnetworkcode       as orgntng_roam_ntwrk_oprtr_cd,
  case
   when ccr.CALLINGROAMCOUNTRYCODE=1 and ccr.CALLINGROAMAREANUMBER=999 then 'PRM1USA'
   when ccr.CALLINGROAMCOUNTRYCODE=1 and ccr.CALLINGROAMAREANUMBER <> 999 then 'PRM1CANADA'
   when ccr.CALLINGROAMCOUNTRYCODE=7 and ccr.CALLINGROAMAREANUMBER=999 then 'PRM7RUSSIA'
   when ccr.CALLINGROAMCOUNTRYCODE=7 and ccr.CALLINGROAMAREANUMBER <> 999 then 'PRM7KAZAKHSTAN'
   else cast(ccr.CALLINGROAMCOUNTRYCODE as string)
  end             as orgntng_roam_cntry_cd,
  cast((ccr.discountamount/10000) as decimal(18,6))      as dscnt_amt,
  ccr.prepaidbalance as prmry_sbscrbr_blnc,
  ccr.secondpostpaidaccountbalance as scndry_sbscrbr_blnc,
  ccr.secondchargingpartypaytype      as scndry_subs_typ,
  ccr.secondchargingpartybillcycleid      as scndry_subs_bll_cycl_id,
  ccr.secondaccountkey         as scndry_acct_id,
  ccr.homezoneid           as prcng_zn_id,
  1             as chrg_drtn,
  'Items'            as chrg_dur_uom_cd,
  1             as chrg_qty,
  'Items'            as chrg_qty_uom_cd,
  ccr.chargefromprepaid        as prmry_acct_prepd_chrg,
  ccr.chargefrompostpaid        as prmry_acct_pstpd_chrg,
  ccr.chargeofitemsaccounts       as prmry_acct_qty_chrg,
  ccr.chargeofdurationaccounts      as prmry_acct_drtn_chrg,
  ccr.chargeoffundaccounts       as prmry_acct_mntry_chrg,
  ccr.chargefromsecondprepaidaccount     as scndry_acct_prepd_chrg,
  ccr.chargefromsecondpostpaidaccoun     as scndry_acct_pstpd_chrg,
  ccr.chargeofitemssecondaccounts      as scndry_acct_qty_chrg,
  ccr.chargeofdurationsecondaccounts     as scndry_acct_drtn_chrg,
  ccr.chargeoffundsecondaccounts      as scndry_acct_mntry_chrg,
  case
   when ccr.calledroamcountrycode=1 and ccr.CALLEDROAMAREANUMBER=999 then 'PRM1USA'
   when ccr.calledroamcountrycode=1 and ccr.CALLEDROAMAREANUMBER <> 999 then 'PRM1CANADA'
   when ccr.calledroamcountrycode=7 and ccr.CALLEDROAMAREANUMBER=999 then 'PRM7RUSSIA'
   when ccr.calledroamcountrycode=7 and ccr.CALLEDROAMAREANUMBER <> 999 then 'PRM7KAZAKHSTAN'
   else cast(ccr.CALLEDROAMCOUNTRYCODE as string)
  end             as trmntng_roam_cntry_cd,  
  ccr.calledroamnetworkcode       as trmntng_roam_ntwrk_oprtr_cd,
  ccr.callingroamareanumber       as orgntng_roam_area_cd,
  ccr.calledroamareanumber       as trmntng_roam_area_cd,
 cast(null as string)            as prmry_sub_acct_id,
  ccr.usageservicetype        as usg_srvc_typ_cd,
   cast(
   ( case when ccr.accounttype1  in (2000,2200)  then  (ccr.chargeamount1/10000.0000) else 0 end +
    case when ccr.accounttype2  in (2000,2200)  then  (ccr.chargeamount2/10000.0000) else 0 end +
    case when ccr.accounttype3  in (2000,2200)  then  (ccr.chargeamount3/10000.0000) else 0 end +
    case when ccr.accounttype4  in (2000,2200)  then  (ccr.chargeamount4/10000.0000) else 0 end +
    case when ccr.accounttype5  in (2000,2200)  then  (ccr.chargeamount5/10000.0000) else 0 end +
    case when ccr.accounttype6  in (2000,2200)  then  (ccr.chargeamount6/10000.0000) else 0 end +
    case when ccr.accounttype7  in (2000,2200)  then  (ccr.chargeamount7/10000.0000) else 0 end +
    case when ccr.accounttype8  in (2000,2200)  then  (ccr.chargeamount8/10000.0000) else 0 end +
    case when ccr.accounttype9  in (2000,2200)  then  (ccr.chargeamount9/10000.0000) else 0 end +
    case when ccr.accounttype10 in (2000,2200)  then  (ccr.chargeamount10/10000.0000) else 0 end)
    as decimal(30,5)  )          as rvnue_amt,
  ccr.message_type         as mms_typ,
  ccr.mmsid           as mms_id,
  ccr.comp_cd           as src_systm_cd,
  defnd_val_id ,
   case
    when cat.measureid = 1003   then 'Second'
    when cat.measureid = 101  	then 'Baht'
    when cat.measureid = 1106   then 'Byte'
    when cat.measureid = 1006   then 'Times'
    when cat.measureid = 1101   then 'Items'
	when cat.measureid = 1004 	then 'Minute'
	when cat.measureid = 1107 	then 'KB'
	when cat.measureid = 1108 	then 'MB'
	when cat.measureid = 1009 	then 'GB'
    when cat.measureid = 1    then 'Second'
    when cat.measureid = 2    then 'Byte'
    when cat.measureid = 4    then 'Points'
    when cat.measureid = 5    then 'Entries'
    when cat.measureid = 3    then 'Times'
    when cat.measureid = 6    then 'Items'
    when cat.measureid = 7    then 'Day'
    when cat.measureid = 502  then 'Days'
    when cat.measureid = 508  then 'Points'
    else cast(cat.measureid as string)
end as SUB_ACCT_CHRG_UOM_CD ,
 case
 when cat.measureid = 101 then (cast(ccr.chargeamt as decimal(38,6))/10000) 
 else cast(ccr.chargeamt as decimal(38,6)) 
 end as sub_acct_chrg_amt ,
 defnd_val_chrg_dur_meas ,
  ccr.chargebyroamingpartner      as ntwk_acty_roamg_prtnr_chrg_amt,
  ccr.process_name            as process_name,
  ccr.file_id          as fle_id,
  ccr.file_date           as fle_dt
from  DWO_PHX_CBS_CDR_MMS ccr 
left outer join (select max(effc_date), pack_code from ${DB_BASE}.dim_ccb_cs_pkpl_pcn where pack_code is not NULL group by pack_code) pcn 
 on ccr.primaryofferid = pcn.pack_code 
left outer join LKP_SUBR lkp 
on lkp.chargingpartynumber = ccr.chargingpartynumber 
and ccr.chargingtime = lkp.chargingtime
left outer join (select distinct 0 as feeid , BALANCE_TYPE_ID as accounttype,101 as measureid 
                 from ${DB_BASE}.DIM_PHX_CBS_CM_BALANCE_TYPE
                 where file_date = '${DATE_DATE}'
                 union all
                 select distinct 0 as feeid , FREE_UNIT_TYPE_ID as accounttype,MEASUREMENT_UNIT_ID as measureid 
                 from ${DB_BASE}.DIM_PHX_CBS_PE_FREE_UNIT_TYPE
                 where file_date = '${DATE_DATE}') cat
on ccr.defnd_val_id = cat.accounttype 
''').registerTempTable('DWB_NTWRK_MMS_USG')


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
 SELECT CAST(COUNTRYCODE AS INT) AS COUNTRYCODE,
	NAME_LANG1,
	NAME_LANG2,
	NAME_LANG3,
	CAST(COUNTRYCODE AS STRING) AS COUNTRYCODE_VAR
 FROM ${DB_COMMON}.DIM_CBS_TB_COUNTRYDEF
''').registerTempTable('DIM_COUNTRYDEF_TMP1')

spark.sql('''
 SELECT CAST(DEFND_VAL_SRC_CD_VAL AS STRING) AS DEFND_VAL_SRC_CD_VAL,
        DEFND_VAL_CLASS_TYPE_GRP_NM
 FROM ${DB_AGG}.MAPP_POCKET
 GROUP BY 1,2
''').registerTempTable('USAGE_USG_TMP3')

spark.sql('''
INSERT INTO ${DB_COMMON}.USG_A_MMS_USAGE_DAILY_PRE 
SELECT
    A.RATED_TMSTMP                AS NTWK_ACTY_START_DTTM,
    CASE When COALESCE(B.CALL_NATION,'N/A') = 'International' Then 'IDD'
         When COALESCE(B.CALL_NATION,'N/A') = 'Roaming' Then 'IR'
         Else 'Domestic'
    End                           AS CALL_SRVC_TYPE_CD,
    B.USG_SRVC_PROD_NM            AS USG_SRVC_PROD_NM,
    B.CALL_TYPE_CAT               AS CALL_TYPE_CAT,
    B.CALL_TYPE_GRP               AS CALL_TYPE_GRP,
    B.CALL_TYPE_SUB_GRP           AS CALL_TYPE_SUB_GRP,
    B.DATA_CHRG_METH              AS DATA_CHRG_METH,
    A.NTWRK_ACTY_RERATED_IND      AS NTWRK_ACTY_RERATED_IND,
    A.SBSCRPTN_ID                 AS CHRGD_SBSCRPN_ID,
    A.CHRGD_MSISDN                AS CHRGD_ACCS_METH_ID,
    A.CALL_DRCTN_TYP_CD           AS NTWK_ACTY_DIRCTN_CD,
    A.USG_SB_TYP_CD               AS NTWK_ACTY_PATH_TYPE_CD,
    A.USG_SB_TYP_DSC              AS NTWK_ACTY_PATH_TYPE_DSC,
    A.CLLNG_LAC                   AS CLLNG_LAC,
    A.CLLNG_CI                    AS CLLNG_CI,
    A.CHRGD_SUBS_TYP              AS PRE_PST_NOW_PMT_CD,
    A.RMNG_TYP_CD                 AS WRLS_RMR_TYPE_CD,
    A.WRLS_RMR_TYP_DSC            AS WRLS_RMR_TYPE_DSC,
    A.ORGNTNG_NM                  AS ORIGNG_SRVC_NUM_VAL,
    A.ORGNTNG_CELLID              AS ORIGNG_CELL_SITE_ID,
    A.TRMNTNG_CELLID              AS TRMNG_CELL_SITE_ID,
    A.ORGNTNG_IMSI_NM             AS ORIGNG_IMSI_NUM,
    A.TRMNTNG_IMSI_NM             AS TRMNG_IMSI_NUM,
    A.ORGNTNG_IMEI_NM             AS ORIGNG_IMEI_NUM,
    A.TRMNTNG_IMEI_NM             AS TRMNG_IMEI_NUM,
    A.ORGNTNG_HME_CNTRY_CD        AS CALLD_FROM_HM_CNTRY_ID,
    A.TRMNTNG_HME_CNTRY_CD        AS CALLD_TO_HM_CNTRY_ID,
    A.ORGNTNG_HME_NTWRK_OPRTR_CD  AS ORIGNG_HM_NTWK_OPR_ID,
    A.TRMNTNG_HME_NTWRK_OPRTR_CD  AS TRMNG_HM_NTWK_OPR_ID,
    A.PRMRY_OFFR_ID               AS PRIM_OFFER_ID,
    A.SPPLMNTRY_OFFR_ID           AS PRIM_PROD_ID,
    A.RTNG_MD_IND                 AS RTNG_ONLINE_OFFLINE_IND,
    A.CHRGD_ACCOUNT_ID            AS CHRGD_ACCT_ID,
    A.BLL_CYCL_ID                 AS BLL_CYCL_ID,
    A.CHRG_TYP_CD                 AS CHRG_PARTY_IND,
    A.ORGNTNG_ROAM_NTWRK_OPRTR_CD AS ORIGNG_ROAMG_NTWK_OPR_ID,
    A.ORGNTNG_ROAM_CNTRY_CD       AS CALLD_FROM_ROAMG_CNTRY_ID,
    COALESCE(C.NAME_LANG1, 'N/A') AS CALLD_FROM_ROAMG_CNTRY_NM, --40
    CAST(COALESCE(A.PRMRY_SBSCRBR_BLNC,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_SBSCRBR_BLNC,
    CAST(COALESCE(A.SCNDRY_SBSCRBR_BLNC,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_SBSCRBR_BLNC,
    A.SCNDRY_SUBS_TYP             AS SCNDRY_SUBS_TYP,
    A.SCNDRY_SUBS_BLL_CYCL_ID     AS SCNDRY_SUBS_BLL_CYCL_ID,
    A.SCNDRY_ACCT_ID              AS SCNDRY_ACCT_ID,
    A.PRCNG_ZN_ID                 AS PRCNG_ZN_ID,
    NULL                          AS CALL_TYPE_CD,
    1                             AS NCALL,
    COALESCE(A.ACTVTY_DRTN,0)     AS DUR_MEAS,
    A.ACTVTY_DRTN_UOM_CD          AS DUR_UOM_CD, --50
    COALESCE(A.CHRG_DRTN,0)       AS CHRG_DUR_MEAS,
    'Items'                       AS CHRG_DUR_UOM_CD,
    SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501') AND SUB_ACCT_CHRG_UOM_CD <> 'Baht'  THEN 1 ELSE 0 END) AS VAS_IND_POCK,
    0                AS NTWK_ACTY_CHRG_DEBT_AMT,
    SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END)  AS NTWK_ACTY_CHRG_AMT_MAIN ,
    SUM(CASE WHEN DEFND_VAL_ID = '2500' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END)  AS NTWK_ACTY_CHRG_AMT_BONUS,  
    SUM(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END ) AS NTWK_ACTY_CHRG_AMT_ALL_BONUS, 
    SUM(CASE WHEN DEFND_VAL_ID = '2501' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END)  AS NTWK_ACTY_CHRG_AMT_BONUS_HAPPY, 
    SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END ) AS NTWK_ACTY_CHRG_AMT_OTHER	,
    SUM(CASE WHEN DEFND_VAL_ID = '2200' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END) AS NTWK_ACTY_CHRG_AMT_LOAN,
    CAST(COALESCE(DSCNT_AMT,0)/10000.00 AS DECIMAL(18,4)) AS NTWK_ACTY_TTL_DISC_AMT,
    CAST((COALESCE(A.PRMRY_ACCT_PREPD_CHRG,0) + COALESCE(PRMRY_ACCT_PSTPD_CHRG,0))/10000.00 AS DECIMAL(18,4)) AS PRMRY_ACCT_TTL_CHRG_AMT,
    CAST(COALESCE(A.PRMRY_ACCT_PREPD_CHRG,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_ACCT_PREPD_CHRG_AMT,
    CAST(COALESCE(A.PRMRY_ACCT_PSTPD_CHRG,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_ACCT_PSTPD_CHRG_AMT,
    COALESCE(A.PRMRY_ACCT_QTY_CHRG,0)                                    AS PRMRY_ACCT_FREE_CALL_QTY,
    COALESCE(A.PRMRY_ACCT_DRTN_CHRG,0)                                   AS PRMRY_ACCT_FREE_DUR_SEC,
    CAST(COALESCE(A.PRMRY_ACCT_MNTRY_CHRG,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_ACCT_FUND_CHRG_AMT,
    CAST(COALESCE(A.SCNDRY_ACCT_PREPD_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_ACCT_PREPD_CHRG_AMT,
    COALESCE(A.SCNDRY_ACCT_QTY_CHRG,0)                                   AS SCNDRY_ACCT_FREE_CALL_QTY,
    COALESCE(A.SCNDRY_ACCT_DRTN_CHRG,0)                                  AS SCNDRY_ACCT_FREE_DUR_SEC,
    CAST(COALESCE(A.SCNDRY_ACCT_MNTRY_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_ACCT_FUND_CHRG_AMT,
    A.TRMNTNG_ROAM_CNTRY_CD       AS CALLD_TO_ROAMG_CNTRY_ID,
    COALESCE(D.NAME_LANG1, 'N/A') AS CALLD_TO_ROAMG_CNTRY_NM,
    A.TRMNTNG_ROAM_NTWRK_OPRTR_CD AS TRMNG_ROAMG_NTWK_OPR_ID,
    NULL                          AS ATX_PROD_ID,
    A.PRMRY_SUB_ACCT_ID           AS PRIM_DEFND_VAL_ID,
    A.USG_SRVC_TYP_CD AS USG_SRVC_PROD_ID,
    CASE WHEN COALESCE(B.CALL_NATION,'N/A') = 'International' Then
         CASE WHEN A.USG_SRVC_TYP_CD IN ('1134-00400','1157')      THEN '00400'
              WHEN A.USG_SRVC_TYP_CD IN ('1134-004','1317','1134') THEN '004'
              WHEN A.USG_SRVC_TYP_CD IN ('1134-000','1158')        THEN '+'
              WHEN A.USG_SRVC_TYP_CD IN ('1112-007','1112')        THEN '007'
              WHEN A.USG_SRVC_TYP_CD IN ('1112-008','1154')        THEN '008'
              WHEN A.USG_SRVC_TYP_CD IN ('1133-009','1156')        THEN '009'
              WHEN A.USG_SRVC_TYP_CD IN ('1133-001','1315','1133') THEN '001'
              ELSE 'N/A'
         END
    END                           AS IDD_PREFIX,
    COALESCE(A.RVNUE_AMT,0)       AS NTWK_ACTY_CHRG_AMT,
    A.SRC_SYSTM_CD                AS COMP_CD,
    A.FLE_DT                      AS FILE_DT,
    A.PROCESS_NAME             AS PROCESS_NAME,
    ${EXECUTION_ID} AS EXECUTION_ID ,
    0  AS CHRG_BYTE_OTHER,
    0  AS CHRG_BYTE ,
    SUM(CASE WHEN DEFND_VAL_ID NOT IN ('2000','2200','2500','2501','3000')  THEN COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0)  ELSE 0 END)  AS CHRG_TIME_OTHER,
    SUM(COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0)) AS CHRG_TIME ,
    A.TRMNTNG_NM                  AS TRMNG_ACCS_METH_ID,
    'MMS' AS USG_TYPE_CD,
    A.NTWRK_ACTVTY_ID,
    B.CALL_NATION                 AS CALL_NATION,
    B.DATA_CONNECTIVITY           AS DATA_CONNECTIVITY,
    G.SKEY_SUB_ID                 AS TRMNG_SBSCRPN_ID,
    A.ACTVTY_TMSTMP,
    A.HR_KEY AS HR,
    A.NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT,
    A.ntwrk_acty_sub_seq_ref_nm as NTWK_ACTY_SUB_SEQ_REF_NUM,
    '${DATE_DATE}' AS DATA_DT
FROM DWB_NTWRK_MMS_USG AS A
LEFT JOIN LKP_B AS G
  ON A.TRMNTNG_NM = G.calledpartynumber
  AND A.ACTVTY_TMSTMP = G.timestampx
LEFT JOIN DWR_DIM_USG_SVC_TYPE   AS B
   ON A.USG_SRVC_TYP_CD = B.USG_SRVC_PROD_ID
LEFT JOIN DIM_COUNTRYDEF_TMP1    AS C
  ON A.ORGNTNG_ROAM_CNTRY_CD = C.COUNTRYCODE_VAR
  AND A.ORGNTNG_ROAM_CNTRY_CD IS NOT NULL
LEFT JOIN DIM_COUNTRYDEF_TMP1    AS D
  ON A.TRMNTNG_ROAM_CNTRY_CD = D.COUNTRYCODE_VAR
  AND A.TRMNTNG_ROAM_CNTRY_CD IS NOT NULL
LEFT JOIN USAGE_USG_TMP3 AS F
   ON A.DEFND_VAL_ID = F.DEFND_VAL_SRC_CD_VAL
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50
,52,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,86,87,88,89,90,91,92,93,94,95
''')


