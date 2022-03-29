#######################################################################
#  Script               :  Transform_OLAP_SUSAGE_SUSAGE_USG_A_VAS_USAGE_DAILY_PRE_001.py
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
#  1.0     Owat            2021-07-21         Initial Version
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


def split_vas(account_list):
	output=[]
	for i in range(len(account_list)):
		if account_list[i][1] > 0 :
			output.append(account_list[i])
	if len(output) == 0:
		output.append(account_list[0])
	return(output)

df_vas = spark.sql('''
select 
chargetariffinfo
,serialno
,sourceserialno
,sourcesubsequence
,chargingpartynumber
,chargingtime
,primaryoffercode
,primaryofferid
,usageservicetype
,accountid
,sbscrpn_id
,paytype
,billcycleid
,accounttype1
,accounttype2
,accounttype3
,accounttype4
,accounttype5
,accounttype6
,accounttype7
,accounttype8
,accounttype9
,accounttype10
,currentacctamount1
,currentacctamount2
,currentacctamount3
,currentacctamount4
,currentacctamount5
,currentacctamount6
,currentacctamount7
,currentacctamount8
,currentacctamount9
,currentacctamount10
,feetype1
,feetype2
,feetype3
,feetype4
,feetype5
,feetype6
,feetype7
,feetype8
,feetype9
,feetype10
,timestampx
,process_name
,accountkey
,resultcode
,chargetariffinfo
,onlinetype
,discountamount
,prepaidbalance
,secondprepaidaccountbalance
,secondchargingpartypaytype
,secondchargingpartybillcycleid
,secondaccountkey
,chargefromprepaid
,chargefrompostpaid
,chargeoffundaccounts
,chargefromsecondprepaidaccount
,chargeofdurationsecondaccounts
,chargeoffundsecondaccounts
,chargeamount1
,chargeamount2
,chargeamount3
,chargeamount4
,chargeamount5
,chargeamount6
,chargeamount7
,chargeamount8
,chargeamount9
,chargeamount10
,comp_cd
,serviceflow
,offercode
,subscriberkey
,postpaidbalance
,secondpostpaidaccountbalance
,chargefromsecondpostpaidaccoun
,chargeofitemssecondaccounts
,contenttype
,contentservicetype
,cpid
,messageid
,transitionid
,contentid
,serviceid
,owedfee
,file_id
,file_date
from ${DB_ODS}.dwo_cbs_cdr_content
where file_date_p =  '${DATE_DATE}'
and resultcode=0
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
StructField('timestampx', StringType() , True) ,
StructField('process_name', StringType() , True) ,
StructField('accountkey', LongType() , True) ,
StructField('resultcode', LongType() , True) ,
StructField('chargetariffinfo', StringType() , True) ,
StructField('onlinetype', LongType() , True) ,
StructField('discountamount', LongType() , True) ,
StructField('prepaidbalance', LongType() , True) ,
StructField('secondprepaidaccountbalance', LongType() , True) ,
StructField('secondchargingpartypaytype', StringType() , True) ,
StructField('secondchargingpartybillcycleid', StringType() , True) ,
StructField('secondaccountkey', LongType() , True) ,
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
w,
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
x['chargetariffinfo'],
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
) for w in split_vas([\
[1,x['accounttype1'],x['currentacctamount1'],x['feetype1'],x['chargeamount1']],
[2,x['accounttype2'],x['currentacctamount2'],x['feetype2'],x['chargeamount2']],
[3,x['accounttype3'],x['currentacctamount3'],x['feetype3'],x['chargeamount3']],
[4,x['accounttype4'],x['currentacctamount4'],x['feetype4'],x['chargeamount4']],
[5,x['accounttype5'],x['currentacctamount5'],x['feetype5'],x['chargeamount5']],
[6,x['accounttype6'],x['currentacctamount6'],x['feetype6'],x['chargeamount6']],
[7,x['accounttype7'],x['currentacctamount7'],x['feetype7'],x['chargeamount7']],
[8,x['accounttype8'],x['currentacctamount8'],x['feetype8'],x['chargeamount8']],
[9,x['accounttype9'],x['currentacctamount9'],x['feetype9'],x['chargeamount9']],
[10,x['accounttype10'],x['currentacctamount10'],x['feetype10'],x['chargeamount10']]])])\
.map(lambda x: (x[0][0],x[0][1],x[0][2],x[0][3],x[0][4],
x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],x[39],x[40],
x[41],x[42],x[43],x[44],x[45],x[46],x[47],x[48],x[49],x[50],
x[51],x[52],x[53],x[54],x[55],x[56],x[57],x[58],x[59],x[60],
x[61],x[62],x[63],x[64],x[65],x[66],x[67],x[68]))

spark.createDataFrame(rdd_vas, schema = dfSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_VAS')


spark.sql('''
select
  concat(  cast((51 * 1000000000000000000000000000000000000) + (ccr.serialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
                                                   as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int)        as hr_key,
  cast(substr(ccr.chargingtime,7,2) as int)        as dy_key,
  cast(substr(ccr.chargingtime,1,4) as int)        as year_key,
   case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end 				   							   as sbscrptn_id,
  ccr.chargingpartynumber                          as chrgd_msisdn,
  ccr.serialno                                     as ntwrk_acty_srl_ref_nm,
  0             as ntwrk_acty_rerated_ind,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss'))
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
  from_unixtime(unix_timestamp(ccr.chargingtime,'yyyyMMddHHmmss'))
              as rated_tmstmp,
  case 
    when ccr.primaryoffercode is not null then
      concat(split(ccr.primaryoffercode,'_')[1],split(ccr.primaryoffercode,'_')[0])
    else
      concat('02',pcn.pack_code)
  end 
                                                  as prmry_offr_id,
  case
    when ccr.offercode <> ccr.primaryoffercode then
      concat(SUBSTR(ccr.offercode, instr(ccr.offercode, '_' )+1, 2),TRIM(SUBSTR(ccr.offercode, 1, instr(offercode, '_' )-1)))
    else
      null
  end
              as spplmntry_offr_id,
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
    when cat.measureid = 1    then 'Second'
    when cat.measureid = 101  then 'Baht'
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
case  when ca.measureid =101 then (ccr.new_chargeamount/10000)
 else ccr.new_chargeamount
 end  AS SUB_ACCT_CHRG_AMT,
  ccr.comp_cd           as src_systm_cd,
  ccr.process_name              as process_name,
  ccr.file_id              as fle_id,
  ccr.file_date             as fle_dt
FROM DWO_CBS_CDR_VAS ccr
left outer join (select distinct accounttype, measureid from ${DB_BASE}.dim_cbs_account_type) ca 
ON ccr.new_accounttype=ca.accounttype 
LEFT OUTER JOIN (select max(effc_date), pack_code, pack_type from ${DB_BASE}.dim_ccb_cs_pkpl_pcn WHERE pack_code is not NULL group by pack_code, pack_type) pcn
ON ccr.primaryofferid = pcn.pack_code
    left outer join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
left outer join (select distinct 0 as feeid , accounttype,measureid from ${DB_BASE}.dim_cbs_account_type) cat
on ccr.new_accounttype = cat.accounttype 
''').registerTempTable('DWB_NTWRK_VAS_USG')


df_mgr = spark.sql('''
select 
 serialno
,chargingpartynumber
,chargingtime
,primaryoffercode
,primaryofferid
,usageservicetype
,accountid
,sbscrpn_id
,paytype
,billcycleid
,accounttype1
,accounttype2
,accounttype3
,accounttype4
,accounttype5
,accounttype6
,accounttype7
,accounttype8
,accounttype9
,accounttype10
,currentacctamount1
,currentacctamount2
,currentacctamount3
,currentacctamount4
,currentacctamount5
,currentacctamount6
,currentacctamount7
,currentacctamount8
,currentacctamount9
,currentacctamount10
,feetype1
,feetype2
,feetype3
,feetype4
,feetype5
,feetype6
,feetype7
,feetype8
,feetype9
,feetype10
,timestampx
,process_name
,accountkey
,resultcode
,prepaidbalance
,secondchargingpartypaytype
,secondchargingpartybillcycleid
,secondaccountkey
,chargefromprepaid
,chargefrompostpaid
,chargeoffundaccounts
,chargefromsecondprepaidaccount
,chargeamount1
,chargeamount2
,chargeamount3
,chargeamount4
,chargeamount5
,chargeamount6
,chargeamount7
,chargeamount8
,chargeamount9
,chargeamount10
,comp_cd
,offercode
,subscriberkey
,postpaidbalance
,chargefromsecondpostpaidaccoun
,offerid
,reasoncode
,diametersessionid
,transitionid
,file_id
,file_date
from ${DB_ODS}.dwo_cbs_cdr_mgr
where file_date_p =  '${DATE_DATE}'
and resultcode=0
and usageservicetype = 3906
and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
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
w,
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
) for w in split_vas([\
[1,x['accounttype1'],x['currentacctamount1'],x['feetype1'],x['chargeamount1']],
[2,x['accounttype2'],x['currentacctamount2'],x['feetype2'],x['chargeamount2']],
[3,x['accounttype3'],x['currentacctamount3'],x['feetype3'],x['chargeamount3']],
[4,x['accounttype4'],x['currentacctamount4'],x['feetype4'],x['chargeamount4']],
[5,x['accounttype5'],x['currentacctamount5'],x['feetype5'],x['chargeamount5']],
[6,x['accounttype6'],x['currentacctamount6'],x['feetype6'],x['chargeamount6']],
[7,x['accounttype7'],x['currentacctamount7'],x['feetype7'],x['chargeamount7']],
[8,x['accounttype8'],x['currentacctamount8'],x['feetype8'],x['chargeamount8']],
[9,x['accounttype9'],x['currentacctamount9'],x['feetype9'],x['chargeamount9']],
[10,x['accounttype10'],x['currentacctamount10'],x['feetype10'],x['chargeamount10']]])])\
.map(lambda x: (x[0][0],x[0][1],x[0][2],x[0][3],x[0][4],
x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],x[39],x[40],
x[41],x[42],x[43],x[44],x[45],x[46],x[47],x[48],x[49],x[50],
x[51],x[52],x[53],x[54],x[55],x[56],x[57],x[58],x[59],x[60],
x[61],x[62],x[63]))

spark.createDataFrame(rdd_mgr, schema = dfSchemaMgr).replace('None',None).registerTempTable('DWO_CBS_CDR_MGR')


spark.sql('''
select
  concat(  cast((61 * 1000000000000000000000000000000000000) + (ccr.serialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
                                                   as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int)        as hr_key,
  cast(substr(ccr.chargingtime,7,2) as int)        as dy_key,
  cast(substr(ccr.chargingtime,1,4) as int)        as year_key,
     case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end 				   							   as sbscrptn_id,
  ccr.chargingpartynumber               as chrgd_msisdn,
  ccr.serialno          as ntwrk_acty_srl_ref_nm,
  0             as ntwrk_acty_rerated_ind,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss'))
              as actvty_tmstmp,
  1             as actvty_typ_cd,
  'Rated Usage'          as actvty_typ_dsc,
  'Content'             as usg_typ_cd,
  '1'             as call_drctn_typ_cd,
  'MO process'          as call_drctn_typ_dsc,
  ccr.resultcode          as call_cmpltn_typ_cd,
  ccr.chargingpartynumber               as orgntng_nm,
  ccr.paytype           as chrgd_subs_typ,
  from_unixtime(unix_timestamp(ccr.chargingtime,'yyyyMMddHHmmss'))
              as rated_tmstmp,
  case 
    when ccr.primaryoffercode is not null then
      concat(split(ccr.primaryoffercode,'_')[1],split(ccr.primaryoffercode,'_')[0])
    else
      concat('02',pcn.pack_code)
  end 
              as prmry_offr_id,
  CASE
    WHEN (ccr.offercode = '0' OR ccr.offercode IS null  ) AND (ccr.offerid <> '0' AND ccr.offerid IS NOT null  ) AND (pcn.pack_code IS null  ) AND (pf.offertype = 1) THEN null
    WHEN ((ccr.offercode <> '0'  AND ccr.offercode IS NOT null  ) AND (pf.offertype = 1)) THEN 
      CASE
        WHEN (instr(ccr.offercode,'_' )-1  <0 ) THEN null  
        ELSE concat(TRIM(SUBSTR(ccr.offercode , instr(ccr.offercode, '_' )+1 ,2)),TRIM(SUBSTR(ccr.offercode,1,instr(ccr.offercode, '_' )-1))) 
      END
    WHEN (pcn.pack_code IS NOT null  AND pcn.pack_type IN ('20', '30')) THEN concat('02',pcn.pack_code )
  END
              as spplmntry_offr_id,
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
    when cat.measureid = 1    then 'Second'
    when cat.measureid = 101  then 'Baht'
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
   when ca.measureid = 101 and cf.feeid = 1 then (ccr.new_chargeamount/10000.0000) * (-1)
   when ca.measureid = 101 and cf.feeid <> 1 then (ccr.new_chargeamount/10000.0000)
   else new_chargeamount
  end  AS SUB_ACCT_CHRG_AMT,
  ccr.comp_cd           as src_systm_cd,
  ccr.process_name              as process_name,
  ccr.file_id             as fle_id,
  ccr.file_date             as fle_dt
FROM DWO_CBS_CDR_MGR ccr 
left outer join (select distinct accounttype, measureid from ${DB_BASE}.dim_cbs_account_type) ca 
 ON ccr.new_accounttype=ca.accounttype
left outer join (select distinct feeid, feeclass from ${DB_BASE}.dim_cbs_feeid) cf 
 ON cf.feeid = ccr.new_feetype
LEFT OUTER JOIN (select max(effc_date), pack_code, pack_type from ${DB_BASE}.dim_ccb_cs_pkpl_pcn WHERE pack_code is not NULL group by pack_code, pack_type) pcn
  ON ccr.primaryofferid = pcn.pack_code
LEFT OUTER JOIN(select distinct productofferkey,offertype from ${DB_BASE}.dim_cbs_ts_productoffer)pf 
ON cast(ccr.offerid as string)= cast(pf.productofferkey as string)
    left outer join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
left outer join (select distinct 0 as feeid , accounttype,measureid from ${DB_BASE}.dim_cbs_account_type) cat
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
INSERT OVERWRITE TABLE DTPHTC.USG_A_VAS_USAGE_DAILY_PRE PARTITION (DATA_DT='${DATE_DATE}')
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
	0  AS NTWK_ACTY_SUB_SEQ_REF_NUM
FROM  ( SELECT * FROM  DWB_NTWRK_MGR_USG UNION ALL SELECT * FROM DWB_NTWRK_VAS_USG ) AS A
LEFT JOIN DWR_DIM_USG_SVC_TYPE AS B
    ON A.USG_SRVC_TYP_CD = B.USG_SRVC_PROD_ID
LEFT JOIN USAGE_USG_TMP3 AS F
   ON A.DEFND_VAL_ID = F.DEFND_VAL_SRC_CD_VAL
    group by  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27, 29, 36,37,38,39,40,41,42,43,44,45,46,47,48,49,50 ,
51,52,53,54, 55,56,57,58,59,60,61,62,63,64,65,66
''')


