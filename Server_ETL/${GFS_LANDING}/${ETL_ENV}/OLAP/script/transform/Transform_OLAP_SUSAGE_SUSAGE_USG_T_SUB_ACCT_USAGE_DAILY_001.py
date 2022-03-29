#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  SUSAGE_SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
#  Team                 :  BI
#  Developer            :  Owat  
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - VOICE
#  Target Table         :  DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY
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
#  1.0     Owat              2021-06-21         Initial Version
#  ---------------------------------------------------------------------
########################################################################

from pyspark.context import SparkContext
from pyspark.sql.types import DoubleType,StructType,StructField, StringType, LongType
from pyspark.sql.functions import *
from pyspark.sql import *

spark = SparkSession.builder.getOrCreate()
sc = spark.sparkContext
spark.conf.set('hive.exec.dynamic.partition', 'true')
spark.conf.set('hive.exec.dynamic.partition.mode', 'nonstrict')
spark.conf.set('spark.sql.autoBroadcastJoinThreshold', 100000000)

def split_tariff(tariff):
	output=[]
	if tariff :
		list_tariff = tariff.split(';')
		for i in range(1,len(list_tariff)-1):
			output.append(str(i)+','+list_tariff[i])
	else:
		output=[',,,,,,,,,,,']
	return(output)

def split_vas(account_list):
	output=[]
	for i in range(len(account_list)):
		if account_list[i][1] > 0 :
			output.append(account_list[i])
	return(output)

df = spark.sql('''
select serialno
,sourceserialno
,subsequence
,chargingpartynumber
,chargingtime
,offercodelist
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_rec
where file_date_p = '${DATE_DATE}'
''')

dfSchema = StructType([
StructField('serialno', LongType() , True) ,
StructField('sourceserialno', LongType() , True) ,
StructField('subsequence', LongType() , True) ,
StructField('chargingpartynumber', StringType() , True) ,
StructField('chargingtime', StringType() , True) ,
StructField('offercodelist', StringType() , True) ,
StructField('primaryoffercode_1', StringType() , True) ,
StructField('primaryoffercode_2', StringType() , True) ,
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
StructField('currentacctamount1', LongType() , True) ,
StructField('currentacctamount2', LongType() , True) ,
StructField('currentacctamount3', LongType() , True) ,
StructField('currentacctamount4', LongType() , True) ,
StructField('currentacctamount5', LongType() , True) ,
StructField('currentacctamount6', LongType() , True) ,
StructField('currentacctamount7', LongType() , True) ,
StructField('currentacctamount8', LongType() , True) ,
StructField('currentacctamount9', LongType() , True) ,
StructField('currentacctamount10', LongType() , True) ,
StructField('timestampx', StringType() , True) ,
StructField('process_name', StringType() , True) ,
StructField('resultcode', LongType() , True) ,
StructField('row_num', StringType() , True) ,
StructField('offerid', StringType() , True) ,
StructField('offercode_1', StringType() , True) ,
StructField('offercode_2', StringType() , True) ,
StructField('offerorderintegrationkey', StringType() , True) ,
StructField('servicetype', StringType() , True) ,
StructField('subaccttype', StringType() , True) ,
StructField('acctrelateoffercode', StringType() , True) ,
StructField('used', StringType() , True) ,
StructField('unittype', StringType() , True) ,
StructField('chargeamt', StringType() , True) ,
StructField('anynetflag', StringType() , True) ,
StructField('offerorderintegrationcode', StringType() , True) ,
])


rdd_rec = df.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],
x[37][0],
x[37][1],
x[37][2].split('_')[0],
x[37][2].split('_')[1] if len(x[37][2].split('_')) > 1 else '',
x[37][3],x[37][4],x[37][5],x[37][6],x[37][7],x[37][8],x[37][9],x[37][10],x[37][11]))


spark.createDataFrame(rdd_rec, schema = dfSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_REC')


df_vce_usg_sb_acct_pre = spark.sql('''
select
concat(cast(((11 *1000000000000000000000000000000000000) + (ccr.serialno *10000000000000000000) +  (ccr.subsequence *10000000000000)) as string), ccr.chargingpartynumber) as ntwrk_actvty_id,
cast(substr(ccr.chargingtime,9,2) as int) as HR_KEY,
cast(substr(ccr.chargingtime,7,2) as int) as DY_KEY,
cast(substr(ccr.chargingtime,1,4) as int) as year_key,
cast(case when ca.measureid =101 then (cast(ccr.chargeamt as decimal(30,5))/10000)
         else cast(ccr.chargeamt as decimal(30,5)) 
    end  as decimal(30,5)) as ntwrk_acty_chrg_amt,
ccr.subaccttype          as sb_acct_id,
0 as sb_acct_fee_typ_cd,     -- Consume 
cfe.feeclass   as sb_acct_fee_clss_cd,
from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss'))     as rated_tmstmp,
case when ccr.offercodelist is null and ccr.offerid is null then 1             
      when ccr.offercodelist <> ccr.primaryoffercode_1 and  ccr.offercode_1 <> ccr.primaryoffercode_1 then 200+ccr.row_num       
else 100 + ccr.row_num 
end as NTWRK_ACTVTY_CHRG_SEQ_NM,
 cast(case when ca.measureid =101 then (cast(ccr.chargeamt as decimal(30,5))/10000) else cast(ccr.chargeamt as decimal(30,5)) end as decimal(18,6))as SB_ACCT_CHRG,  
   case when ca.measureid =1   then 'Second'
     when ca.measureid =101  then 'Baht'
     when ca.measureid =2   then 'Byte'
     when ca.measureid =3   then 'Times'
     when ca.measureid =4   then 'Points'
     when ca.measureid =5  then 'Entries'
     when ca.measureid =6  then 'Items'
     when ca.measureid =7  then 'Day'
     when ca.measureid =502  then 'Days'
     when ca.measureid =508  then 'Points'
    else cast(ca.measureid as string)
end                  as SB_ACCT_CHRG_UOM_CD,
ccr.usageservicetype         as USG_SRVC_TYP_CD,
case  when ccr.primaryoffercode_1 is not null then concat(ccr.primaryoffercode_2, ccr.primaryoffercode_1) end as prmry_offr_id,
ccr.accountid           as CHRGD_ACCT_ID,
case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id else ccr.sbscrpn_id    end as chrgd_sbscrpn_id,
ccr.chargingpartynumber     as CHRG_MSISDN,
cast(ccr.used as int) as CHRG_DUR_MEAS,
'Second'            as chrg_dur_uom_cd,
case when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 1  else 0 end              as ntwrk_acty_rerated_ind,
ccr.paytype   as chrgd_subs_typ,
ccr.billcycleid           as BLL_CYCL_ID,
case when ccr.offercodelist is null and ccr.offercode_1 is null then null
     when ccr.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(ccr.offercode_2, ccr.offercode_1)
end as chrg_offr_id,
case when ca.measureid=101
            then cast((case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc,
case when ca.measureid =1   then 'Second'
     when ca.measureid =101  then 'Baht'
     when ca.measureid =2   then 'Byte'
     when ca.measureid =3   then 'Times'
     when ca.measureid =4   then 'Points'
     when ca.measureid =5  then 'Entries'
     when ca.measureid =6  then 'Items'
     when ca.measureid =7  then 'Day'
     when ca.measureid =502  then 'Days'
     when ca.measureid =508  then 'Points'
    else cast(ca.measureid as string)
   end as  SB_ACCT_BLNC_UOM_CD,
from_unixtime(unix_timestamp(ccr.timestampx,'yyyyMMddHHmmss')) as actvty_tmstmp,
ccr.process_name as PROCESS_NAME
from DWO_CBS_CDR_REC  ccr
left outer join (select distinct 0 as feeid, accounttype,measureid from dtphtb.dim_cbs_account_type) as  ca
on cast(ccr.subaccttype as string) = cast(ca.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid)  cfe
on cfe.feeid = ca.feeid
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp) as lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          ) pcn 
on ccr.primaryofferid  = pcn.pack_code
where  ccr.resultcode = 0
''')

df_orec = spark.sql('''
select serialno
,sourceserialno
,subsequence
,sourcesubsequence
,chargingpartynumber
,chargingtime
,offercodelist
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
,timestampx
,process_name
,resultcode
, chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_orec
where file_date_p =  '${DATE_DATE}'
''')


orecSchema = StructType([
StructField('serialno', LongType() ,True) ,
StructField('sourceserialno', LongType() ,True) ,
StructField('subsequence', LongType() ,True) ,
StructField('sourcesubsequence', LongType() ,True) ,
StructField('chargingpartynumber', StringType() ,True) ,
StructField('chargingtime', StringType() ,True) ,
StructField('offercodelist', StringType() ,True) ,
StructField('primaryoffercode_1', StringType() ,True) ,
StructField('primaryoffercode_2', StringType() ,True) ,
StructField('primaryofferid', StringType() ,True) ,
StructField('usageservicetype', LongType() ,True) ,
StructField('accountid', StringType() ,True) ,
StructField('sbscrpn_id', LongType() ,True) ,
StructField('paytype', StringType() ,True) ,
StructField('billcycleid', StringType() ,True) ,
StructField('accounttype1', LongType() ,True) ,
StructField('accounttype2', LongType() ,True) ,
StructField('accounttype3', LongType() ,True) ,
StructField('accounttype4', LongType() ,True) ,
StructField('accounttype5', LongType() ,True) ,
StructField('accounttype6', LongType() ,True) ,
StructField('accounttype7', LongType() ,True) ,
StructField('accounttype8', LongType() ,True) ,
StructField('accounttype9', LongType() ,True) ,
StructField('accounttype10', LongType() ,True) ,
StructField('currentacctamount1', LongType() ,True) ,
StructField('currentacctamount2', LongType() ,True) ,
StructField('currentacctamount3', LongType() ,True) ,
StructField('currentacctamount4', LongType() ,True) ,
StructField('currentacctamount5', LongType() ,True) ,
StructField('currentacctamount6', LongType() ,True) ,
StructField('currentacctamount7', LongType() ,True) ,
StructField('currentacctamount8', LongType() ,True) ,
StructField('currentacctamount9', LongType() ,True) ,
StructField('currentacctamount10', LongType() ,True) ,
StructField('timestampx', StringType() ,True) ,
StructField('process_name', StringType() ,True) ,
StructField('resultcode', LongType() ,True) ,
StructField('row_num', StringType() ,True) ,
StructField('offerid', StringType() ,True) ,
StructField('offercode_1', StringType() ,True) ,
StructField('offercode_2', StringType() ,True) ,
StructField('offerorderintegrationkey', StringType() ,True) ,
StructField('servicetype', StringType() ,True) ,
StructField('subaccttype', StringType() ,True) ,
StructField('acctrelateoffercode', StringType() ,True) ,
StructField('used', StringType() ,True) ,
StructField('unittype', StringType() ,True) ,
StructField('chargeamt', StringType() ,True) ,
StructField('anynetflag', StringType() ,True) ,
StructField('offerorderintegrationcode', StringType() ,True) 
])



rdd_orec = df_orec.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],
x[38][0],
x[38][1],
x[38][2].split('_')[0],
x[38][2].split('_')[1] if len(x[38][2].split('_')) > 1 else '',
x[38][3],x[38][4],x[38][5],x[38][6],x[38][7],x[38][8],x[38][9],x[38][10],x[38][11]))


spark.createDataFrame(rdd_orec, schema = orecSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_OREC')


df_vce_usg_sb_acct_pos = spark.sql('''
select
case when ccr.SOURCESERIALNO IS NOT NULL AND ccr.SOURCESERIALNO <> 0 then       
		concat(
		cast(((10 *1000000000000000000000000000000000000) + (ccr.SOURCESERIALNO *10000000000000000000) +  (ccr.SOURCESUBSEQUENCE *10000000000000)) as string),
		ccr.chargingpartynumber)
	else 
		concat(
		cast(((10 *1000000000000000000000000000000000000) + (ccr.serialno *10000000000000000000) +  (ccr.subsequence *10000000000000)) as string),
		ccr.chargingpartynumber)
end            as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int) as HR_KEY,
  cast(substr(ccr.chargingtime,7,2) as int) as DY_KEY,
  cast(substr(ccr.chargingtime,1,4) as int) as year_key,
  cast(case when ca.measureid =101 then (cast(ccr.chargeamt as decimal(30,5))/10000)
    else cast(ccr.chargeamt as decimal(30,5))
 end  as decimal(30,5))            as ntwrk_acty_chrg_amt,
  ccr.subaccttype          as sb_acct_id,
 0           as sb_acct_fee_typ_cd,
 cfe.feeclass            as sb_acct_fee_clss_cd,
 from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss'))               
               as rated_tmstmp,
 case 
  when ccr.offercodelist is null and ccr.offerid  is null then 1             
     when ccr.offercodelist <> ccr.primaryoffercode_1 
	and   ccr.offercode_1 <> ccr.primaryoffercode_1 then 200+ccr.row_num         
  else 100+ccr.row_num 
 end as NTWRK_ACTVTY_CHRG_SEQ_NM,
  cast(
   case 
     when ca.measureid =101 then (cast(ccr.chargeamt as decimal(30,5))/10000)
     else cast(ccr.chargeamt as decimal(30,5))
   end as decimal(18,6))as SB_ACCT_CHRG,
   case when ca.measureid =1   then 'Second'
     when ca.measureid =101  then 'Baht'
     when ca.measureid =2   then 'Byte'
     when ca.measureid =3   then 'Times'
     when ca.measureid =4   then 'Points'
     when ca.measureid =5  then 'Entries'
     when ca.measureid =6  then 'Items'
     when ca.measureid =7  then 'Day'
     when ca.measureid =502  then 'Days'
     when ca.measureid =508  then 'Points'
    else cast(ca.measureid as string)
 end                  as SB_ACCT_CHRG_UOM_CD, 
 ccr.usageservicetype         as USG_SRVC_TYP_CD,
case  when ccr.primaryoffercode_1 is not null then concat(ccr.primaryoffercode_2,ccr.primaryoffercode_1)
 end as prmry_offr_id ,
 ccr.accountid           as CHRGD_ACCT_ID,
 case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
else ccr.sbscrpn_id          
end as chrgd_sbscrpn_id,
 ccr.chargingpartynumber     as CHRG_MSISDN,
 cast(ccr.used as int) as CHRG_DUR_MEAS,
 'Second'            as chrg_dur_uom_cd,
 case when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 1
  else 0
 end              as ntwrk_acty_rerated_ind,
 ccr.paytype            as chrgd_subs_typ,
 ccr.billcycleid           as BLL_CYCL_ID,
case 
     when ccr.offercodelist is null and ccr.offercode_1 is null then null
	 when ccr.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(ccr.offercode_2,ccr.offercode_1)
 end as chrg_offr_id,                        
  case when ca.measureid=101
            then cast((case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc,
 case when ca.measureid =1   then 'Second'
     when ca.measureid =101  then 'Baht'
     when ca.measureid =2   then 'Byte'
     when ca.measureid =3   then 'Times'
     when ca.measureid =4   then 'Points'
     when ca.measureid =5  then 'Entries'
     when ca.measureid =6  then 'Items'
     when ca.measureid =7  then 'Day'
     when ca.measureid =502  then 'Days'
     when ca.measureid =508  then 'Points'
    else cast(ca.measureid as string)
   end as SB_ACCT_BLNC_UOM_CD,
 from_unixtime(unix_timestamp(ccr.timestampx,'yyyyMMddHHmmss')) as actvty_tmstmp,
ccr.process_name as PROCESS_NAME
from DWO_CBS_CDR_OREC as ccr
left outer join (select distinct 0 as feeid, accounttype,measureid from dtphtb.dim_cbs_account_type) ca
on cast(ccr.subaccttype as string) = cast(ca.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cfe
on cfe.feeid = ca.feeid
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date ,end_date - interval 7 hours as end_date  from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where ccr.resultcode = 0
''')



df_vce_usg_sb_acct_pos.union(df_vce_usg_sb_acct_pre).registerTempTable('DWB_NTWRK_VCE_USG_SB_ACCT')


df_voice_sub_acct_usage_daily = spark.sql('''
 SELECT VCE.*
 FROM 
 ( SELECT 
     ntwrk_actvty_id          AS NTWK_ACTY_ID
    ,hr_key                   AS HR
    ,cast(coalesce(ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,case when sb_acct_id = '' then null else sb_acct_id end AS DEFND_VAL_ID
    ,sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,prmry_offr_id            AS MAIN_OFFER_ID
    ,chrgd_acct_id            AS CHRGD_ACCT_ID
    ,chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,bll_cycl_id              AS BLL_CYCL_ID
    ,chrg_offr_id             AS CHRGD_PROD_ID
    ,sb_acct_blnc             AS NTWK_ACTY_BAL_AFT_AMT
    ,sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('VOICE' AS STRING)  AS USG_TYPE_CD
    ,process_name           AS PROCESS_NAME
    ,rank() over (partition by ntwrk_actvty_id, rated_tmstmp, actvty_tmstmp,sb_acct_id,ntwrk_actvty_chrg_seq_nm order by actvty_tmstmp desc) as rank_no
  FROM  DWB_NTWRK_VCE_USG_SB_ACCT 
  ) AS  VCE
 where VCE.rank_no = 1
 ''')
 
 
df_data = spark.sql('''
select serialno
,sourceserialno
,subsequence
,sourcesubsequence
,chargingpartynumber
,chargingtime
,offercodelist
,primaryoffercode
,primaryofferid
,usageservicetype
,accountid
,sbscrpn_id
,paytype
,billcycleid
,datachargingtype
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_data
where file_date_p =  '${DATE_DATE}'
''')

dataSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('subsequence', LongType() , True),
StructField('sourcesubsequence', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('datachargingtype', StringType() , True),
StructField('accounttype1', LongType() , True),
StructField('accounttype2', LongType() , True),
StructField('accounttype3', LongType() , True),
StructField('accounttype4', LongType() , True),
StructField('accounttype5', LongType() , True),
StructField('accounttype6', LongType() , True),
StructField('accounttype7', LongType() , True),
StructField('accounttype8', LongType() , True),
StructField('accounttype9', LongType() , True),
StructField('accounttype10', LongType() , True),
StructField('currentacctamount1', LongType() , True),
StructField('currentacctamount2', LongType() , True),
StructField('currentacctamount3', LongType() , True),
StructField('currentacctamount4', LongType() , True),
StructField('currentacctamount5', LongType() , True),
StructField('currentacctamount6', LongType() , True),
StructField('currentacctamount7', LongType() , True),
StructField('currentacctamount8', LongType() , True),
StructField('currentacctamount9', LongType() , True),
StructField('currentacctamount10', LongType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('row_num', StringType() , True),
StructField('offerid', StringType() , True),
StructField('offercode_1', StringType() , True),
StructField('offercode_2', StringType() , True),
StructField('offerorderintegrationkey', StringType() , True),
StructField('servicetype', StringType() , True),
StructField('subaccttype', StringType() , True),
StructField('acctrelateoffercode', StringType() , True),
StructField('used', StringType() , True),
StructField('unittype', StringType() , True),
StructField('chargeamt', StringType() , True),
StructField('anynetflag', StringType() , True),
StructField('offerorderintegrationcode', StringType() , True)
])



rdd_data = df_data.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
x['primaryofferid'],
x['usageservicetype'],
x['accountid'],
x['sbscrpn_id'],
x['paytype'],
x['billcycleid'],
x['datachargingtype'],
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],x[39].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],
x[39][0],
x[39][1],
x[39][2].split('_')[0],
x[39][2].split('_')[1] if len(x[39][2].split('_')) > 1 else '',
x[39][3],x[39][4],x[39][5],x[39][6],x[39][7],x[39][8],x[39][9],x[39][10],x[39][11]))


spark.createDataFrame(rdd_data, schema = dataSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_DATA')


df_dta_usg_sb_acct_pre = spark.sql('''
select
 concat(cast(((31*1000000000000000000000000000000000000)+(dat.serialno*10000000000000000000)+(dat.subsequence*10000000000000)) as string),substr(dat.chargingpartynumber,1,14)) as ntwrk_actvty_id   
 ,cast(substr(dat.chargingtime,9,2) as int) as hr_key
 ,cast(substr(dat.chargingtime,7,2) as int) as dy_key
 ,cast(substr(dat.chargingtime,1,4) as int) as year_key
 ,dat.subaccttype as sb_acct_id 
 ,0 as sb_acct_fee_typ_cd
 ,cfe.feeclass as sb_acct_fee_clss_cd   				    
 ,from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp  
 ,case
	when dat.offercodelist is null and dat.offerid is null then 1
	when dat.offercodelist <> dat.primaryoffercode_1 
	and  dat.offercode_1<> dat.primaryoffercode_1 then 200+dat.row_num
  else 100+dat.row_num
  end         as ntwrk_actvty_chrg_seq_nm       
 ,
 case
 when cat.measureid = 101 then (cast(dat.chargeamt as decimal(38,6))/10000) 
 else cast(dat.chargeamt as decimal(38,6)) 
 end as sb_acct_chrg 														
 ,
 case 
 when cat.measureid = 1   then 'Second'
 when cat.measureid = 101 then 'Baht'
 when cat.measureid = 2   then 'Byte'
 when cat.measureid = 3   then 'Times'
 when cat.measureid = 4   then 'Points'
 when cat.measureid = 5   then 'Entries'
 when cat.measureid = 6   then 'Items'
 when cat.measureid = 7   then 'Day'
 when cat.measureid = 502 then 'Days'
 when cat.measureid = 508 then 'Points'
 else cast(cat.measureid as string)
 end as sb_acct_chrg_uom_cd                                          	
 ,dat.usageservicetype as usg_srvc_typ_cd
 ,case 
 when dat.primaryoffercode_1 is not null then concat(dat.primaryoffercode_2,dat.primaryoffercode_1)
 end as prmry_offr_id
 ,dat.accountid as chrgd_acct_id
 ,case when dat.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else dat.sbscrpn_id          
  end as chrgd_sbscrpn_id
 ,dat.chargingpartynumber as chrg_msisdn
 ,cast(dat.used as int) as chrg_dur_meas
 ,case dat.datachargingtype
 when '0' then 'Second' 
 when '1' then 'Byte'	   
 end as chrg_dur_uom_cd
 ,case 
 when dat.sourceserialno is not null and dat.sourceserialno <> 0 then 1
 else 0 end as ntwrk_acty_rerated_ind
 ,dat.paytype as chrgd_subs_typ
 ,dat.billcycleid as bll_cycl_id
 ,
 case 
     when dat.offercodelist is null and dat.offercode_1 is null then null
	 when dat.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(dat.offercode_2,dat.offercode_1)
 end as chrg_offr_id                       
,case when cat.measureid=101
            then cast((case when cast(dat.accounttype1 as string) = cast(dat.subaccttype as string) then dat.currentacctamount1 
                      when cast(dat.accounttype2 as string) = cast(dat.subaccttype as string) then dat.currentacctamount2
                      when cast(dat.accounttype3 as string) = cast(dat.subaccttype as string) then dat.currentacctamount3
                      when cast(dat.accounttype4 as string) = cast(dat.subaccttype as string) then dat.currentacctamount4
                      when cast(dat.accounttype5 as string) = cast(dat.subaccttype as string) then dat.currentacctamount5
                      when cast(dat.accounttype6 as string) = cast(dat.subaccttype as string) then dat.currentacctamount6
                      when cast(dat.accounttype7 as string) = cast(dat.subaccttype as string) then dat.currentacctamount7
                      when cast(dat.accounttype8 as string) = cast(dat.subaccttype as string) then dat.currentacctamount8
                      when cast(dat.accounttype9 as string) = cast(dat.subaccttype as string) then dat.currentacctamount9
                      when cast(dat.accounttype10 as string) = cast(dat.subaccttype as string) then dat.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(dat.accounttype1 as string) = cast(dat.subaccttype as string) then dat.currentacctamount1 
                      when cast(dat.accounttype2 as string) = cast(dat.subaccttype as string) then dat.currentacctamount2
                      when cast(dat.accounttype3 as string) = cast(dat.subaccttype as string) then dat.currentacctamount3
                      when cast(dat.accounttype4 as string) = cast(dat.subaccttype as string) then dat.currentacctamount4
                      when cast(dat.accounttype5 as string) = cast(dat.subaccttype as string) then dat.currentacctamount5
                      when cast(dat.accounttype6 as string) = cast(dat.subaccttype as string) then dat.currentacctamount6
                      when cast(dat.accounttype7 as string) = cast(dat.subaccttype as string) then dat.currentacctamount7
                      when cast(dat.accounttype8 as string) = cast(dat.subaccttype as string) then dat.currentacctamount8
                      when cast(dat.accounttype9 as string) = cast(dat.subaccttype as string) then dat.currentacctamount9
                      when cast(dat.accounttype10 as string) = cast(dat.subaccttype as string) then dat.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc
 ,case
 when cat.measureid = 1   then 'Second'
 when cat.measureid = 101 then 'Baht'
 when cat.measureid = 2   then 'Byte'
 when cat.measureid = 3   then 'Times'
 when cat.measureid = 4   then 'Points'
 when cat.measureid = 5   then 'Entries'
 when cat.measureid = 502 then 'Days'
 when cat.measureid = 6   then 'Items'
 when cat.measureid = 508 then 'Points'
 when cat.measureid = 7   then 'Day'
 else cast(cat.measureid as string)
 end as sb_acct_blnc_uom_cd				
 ,from_unixtime(unix_timestamp(dat.timestampx,'yyyyMMddHHmmss')) as actvty_tmstmp   
 ,dat.process_name as process_name
from DWO_CBS_CDR_data as dat
left outer join (select distinct 0 as feeid, accounttype,measureid from dtphtb.dim_cbs_account_type) cat
on cast(dat.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cfe
on cfe.feeid = cat.feeid
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on dat.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = dat.chargingpartynumber 
and from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where dat.resultcode = 0
''')




df_odata = spark.sql('''
select serialno
,sourceserialno
,subsequence
,sourcesubsequence
,chargingpartynumber
,chargingtime
,offercodelist
,primaryoffercode
,primaryofferid
,usageservicetype
,accountid
,sbscrpn_id
,paytype
,billcycleid
,datachargingtype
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_odata
where file_date_p =  '${DATE_DATE}'
''')

odataSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('subsequence', LongType() , True),
StructField('sourcesubsequence', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('datachargingtype', StringType() , True),
StructField('accounttype1', LongType() , True),
StructField('accounttype2', LongType() , True),
StructField('accounttype3', LongType() , True),
StructField('accounttype4', LongType() , True),
StructField('accounttype5', LongType() , True),
StructField('accounttype6', LongType() , True),
StructField('accounttype7', LongType() , True),
StructField('accounttype8', LongType() , True),
StructField('accounttype9', LongType() , True),
StructField('accounttype10', LongType() , True),
StructField('currentacctamount1', LongType() , True),
StructField('currentacctamount2', LongType() , True),
StructField('currentacctamount3', LongType() , True),
StructField('currentacctamount4', LongType() , True),
StructField('currentacctamount5', LongType() , True),
StructField('currentacctamount6', LongType() , True),
StructField('currentacctamount7', LongType() , True),
StructField('currentacctamount8', LongType() , True),
StructField('currentacctamount9', LongType() , True),
StructField('currentacctamount10', LongType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('row_num', StringType() , True),
StructField('offerid', StringType() , True),
StructField('offercode_1', StringType() , True),
StructField('offercode_2', StringType() , True),
StructField('offerorderintegrationkey', StringType() , True),
StructField('servicetype', StringType() , True),
StructField('subaccttype', StringType() , True),
StructField('acctrelateoffercode', StringType() , True),
StructField('used', StringType() , True),
StructField('unittype', StringType() , True),
StructField('chargeamt', StringType() , True),
StructField('anynetflag', StringType() , True),
StructField('offerorderintegrationcode', StringType() , True)
])



rdd_odata = df_odata.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
x['primaryofferid'],
x['usageservicetype'],
x['accountid'],
x['sbscrpn_id'],
x['paytype'],
x['billcycleid'],
x['datachargingtype'],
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],x[39].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],
x[39][0],
x[39][1],
x[39][2].split('_')[0],
x[39][2].split('_')[1] if len(x[39][2].split('_')) > 1 else '',
x[39][3],x[39][4],x[39][5],x[39][6],x[39][7],x[39][8],x[39][9],x[39][10],x[39][11]))

spark.createDataFrame(rdd_odata, schema = odataSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_ODATA')


df_dta_usg_sb_acct_pos = spark.sql('''
select
 case 
  when dat.sourceserialno is not null and dat.sourceserialno <> 0
  then concat(cast(((30*1000000000000000000000000000000000000)+(dat.sourceserialno*10000000000000000000)+(dat.sourcesubsequence*10000000000000)) as string),substr(dat.chargingpartynumber,1,14))
  else
   concat(cast(((30*1000000000000000000000000000000000000)+(dat.serialno*10000000000000000000)+(dat.subsequence*10000000000000)) as string),substr(dat.chargingpartynumber,1,14))
  end as ntwrk_actvty_id	   
 ,cast(substr(dat.chargingtime,9,2) as int) as hr_key
 ,cast(substr(dat.chargingtime,7,2) as int) as dy_key
 ,cast(substr(dat.chargingtime,1,4) as int) as year_key
 ,dat.subaccttype as sb_acct_id
 ,0 as sb_acct_fee_typ_cd
 ,cfe.feeclass as sb_acct_fee_clss_cd				    
 ,from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp
 ,case
	when dat.offercodelist is null and dat.offerid is null then 1
	when dat.offercodelist <> dat.primaryoffercode_1 
	and  dat.offercode_1 <>  dat.primaryoffercode_1 then 200+dat.row_num
  else 100+dat.row_num
  end         as ntwrk_actvty_chrg_seq_nm  
 ,
 case
 when cat.measureid = 101 then (cast(dat.chargeamt as decimal(38,6))/10000) 
 else cast(dat.chargeamt as decimal(38,6)) 
 end as sb_acct_chrg 														
 ,
 case 
 when cat.measureid = 1   then 'Second'
 when cat.measureid = 101 then 'Baht'
 when cat.measureid = 2   then 'Byte'
 when cat.measureid = 3   then 'Times'
 when cat.measureid = 4   then 'Points'
 when cat.measureid = 5   then 'Entries'
 when cat.measureid = 6   then 'Items'
 when cat.measureid = 7   then 'Day'
 when cat.measureid = 502 then 'Days'
 when cat.measureid = 508 then 'Points'
 else cast(cat.measureid as string) 
 end as sb_acct_chrg_uom_cd                                          	
 ,dat.usageservicetype as usg_srvc_typ_cd
 ,case 
 when dat.primaryoffercode_1 is not null then concat(dat.primaryoffercode_2,dat.primaryoffercode_1)
 end as prmry_offr_id
 ,dat.accountid as chrgd_acct_id
 ,case when dat.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else dat.sbscrpn_id          
  end as chrgd_sbscrpn_id
 ,dat.chargingpartynumber as chrg_msisdn
 ,cast(dat.used as int) as chrg_dur_meas
 ,case dat.datachargingtype
 when '0' then 'Second' 
 when '1' then 'Byte'	   
 end as chrg_dur_uom_cd
 ,case 
 when dat.sourceserialno is not null and dat.sourceserialno <> 0 then 1
 else 0 
 end as ntwrk_acty_rerated_ind
 ,dat.paytype as chrgd_subs_typ
 ,dat.billcycleid as bll_cycl_id
 , case 
     when dat.offercodelist is null and dat.offercode_1 is null then null
	 when dat.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(dat.offercode_2, dat.offercode_1)
 end as chrg_offr_id                        
,case when cat.measureid=101
            then cast((case when cast(dat.accounttype1 as string) = cast(dat.subaccttype as string) then dat.currentacctamount1 
                      when cast(dat.accounttype2 as string) = cast(dat.subaccttype as string) then dat.currentacctamount2
                      when cast(dat.accounttype3 as string) = cast(dat.subaccttype as string) then dat.currentacctamount3
                      when cast(dat.accounttype4 as string) = cast(dat.subaccttype as string) then dat.currentacctamount4
                      when cast(dat.accounttype5 as string) = cast(dat.subaccttype as string) then dat.currentacctamount5
                      when cast(dat.accounttype6 as string) = cast(dat.subaccttype as string) then dat.currentacctamount6
                      when cast(dat.accounttype7 as string) = cast(dat.subaccttype as string) then dat.currentacctamount7
                      when cast(dat.accounttype8 as string) = cast(dat.subaccttype as string) then dat.currentacctamount8
                      when cast(dat.accounttype9 as string) = cast(dat.subaccttype as string) then dat.currentacctamount9
                      when cast(dat.accounttype10 as string) = cast(dat.subaccttype as string) then dat.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(dat.accounttype1 as string) = cast(dat.subaccttype as string) then dat.currentacctamount1 
                      when cast(dat.accounttype2 as string) = cast(dat.subaccttype as string) then dat.currentacctamount2
                      when cast(dat.accounttype3 as string) = cast(dat.subaccttype as string) then dat.currentacctamount3
                      when cast(dat.accounttype4 as string) = cast(dat.subaccttype as string) then dat.currentacctamount4
                      when cast(dat.accounttype5 as string) = cast(dat.subaccttype as string) then dat.currentacctamount5
                      when cast(dat.accounttype6 as string) = cast(dat.subaccttype as string) then dat.currentacctamount6
                      when cast(dat.accounttype7 as string) = cast(dat.subaccttype as string) then dat.currentacctamount7
                      when cast(dat.accounttype8 as string) = cast(dat.subaccttype as string) then dat.currentacctamount8
                      when cast(dat.accounttype9 as string) = cast(dat.subaccttype as string) then dat.currentacctamount9
                      when cast(dat.accounttype10 as string) = cast(dat.subaccttype as string) then dat.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc
 ,case
 when cat.measureid = 1   then 'Second'
 when cat.measureid = 101 then 'Baht'
 when cat.measureid = 2   then 'Byte'
 when cat.measureid = 3   then 'Times'
 when cat.measureid = 4   then 'Points'
 when cat.measureid = 5   then 'Entries'
 when cat.measureid = 502 then 'Days'
 when cat.measureid = 6   then 'Items'
 when cat.measureid = 508 then 'Points'
 when cat.measureid = 7   then 'Day'
 else cast(cat.measureid as string)
 end as sb_acct_blnc_uom_cd				
 ,from_unixtime(unix_timestamp(dat.timestampx,'yyyyMMddHHmmss')) as actvty_tmstmp
 ,dat.process_name as process_name
from DWO_CBS_CDR_ODATA as dat
left outer join (select distinct 0 as feeid , accounttype,measureid from dtphtb.dim_cbs_account_type) cat
on cast(dat.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cfe
on cfe.feeid = cat.feeid
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on dat.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = dat.chargingpartynumber 
and from_unixtime(unix_timestamp(dat.chargingtime,'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where dat.resultcode = 0
''')


df_dta_usg_sb_acct_pos.union(df_dta_usg_sb_acct_pre).registerTempTable('DWB_NTWRK_DTA_USG_SB_ACCT')

df_data_sub_acct_usage_daily = spark.sql('''
SELECT DTA.*
 FROM 
 ( SELECT 
     ntwrk_actvty_id          AS NTWK_ACTY_ID
    ,hr_key                   AS HR
    ,cast(coalesce(sb_acct_chrg,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,sb_acct_id               AS DEFND_VAL_ID
    ,cast(sb_acct_fee_typ_cd as int) AS DEFND_VAL_FEE_TYPE_CD
    ,sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,cast(rated_tmstmp as timestamp) AS NTWK_ACTY_START_DTTM
    ,ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,prmry_offr_id            AS MAIN_OFFER_ID
    ,cast(chrgd_acct_id as string) AS CHRGD_ACCT_ID
    ,chrgd_sbscrpn_id              AS CHRGD_SBSCRPN_ID
    ,cast(chrg_msisdn as string)   AS CHRGD_ACCS_METH_ID
    ,chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,cast(ntwrk_acty_rerated_ind as int) AS NTWRK_ACTY_RERATED_IND
    ,cast(chrgd_subs_typ as string) AS PRE_PST_NOW_PMT_CD
    ,cast(bll_cycl_id as string)    AS BLL_CYCL_ID
    ,chrg_offr_id             AS CHRGD_PROD_ID
    ,sb_acct_blnc             AS NTWK_ACTY_BAL_AFT_AMT
    ,sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,cast(actvty_tmstmp as timestamp) AS NTWK_ACTY_STAT_DTTM
    ,CAST('DATA' AS STRING)       AS USG_TYPE_CD
	,process_name           AS PROCESS_NAME
    ,rank() over (partition by ntwrk_actvty_id, rated_tmstmp, actvty_tmstmp,sb_acct_id,ntwrk_actvty_chrg_seq_nm order by cast(actvty_tmstmp as timestamp) desc) as rank_no
  FROM  DWB_NTWRK_DTA_USG_SB_ACCT
  ) AS DTA
 where DTA.rank_no = 1
''')

df_sms = spark.sql('''
select serialno
,sourceserialno
,subsequence
,sourcesubsequence
,chargingpartynumber
,chargingtime
,offercodelist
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_sms
where file_date_p =  '${DATE_DATE}'
''')

smsSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('subsequence', LongType() , True),
StructField('sourcesubsequence', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('accounttype1', LongType() , True),
StructField('accounttype2', LongType() , True),
StructField('accounttype3', LongType() , True),
StructField('accounttype4', LongType() , True),
StructField('accounttype5', LongType() , True),
StructField('accounttype6', LongType() , True),
StructField('accounttype7', LongType() , True),
StructField('accounttype8', LongType() , True),
StructField('accounttype9', LongType() , True),
StructField('accounttype10', LongType() , True),
StructField('currentacctamount1', LongType() , True),
StructField('currentacctamount2', LongType() , True),
StructField('currentacctamount3', LongType() , True),
StructField('currentacctamount4', LongType() , True),
StructField('currentacctamount5', LongType() , True),
StructField('currentacctamount6', LongType() , True),
StructField('currentacctamount7', LongType() , True),
StructField('currentacctamount8', LongType() , True),
StructField('currentacctamount9', LongType() , True),
StructField('currentacctamount10', LongType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('row_num', StringType() , True),
StructField('offerid', StringType() , True),
StructField('offercode_1', StringType() , True),
StructField('offercode_2', StringType() , True),
StructField('offerorderintegrationkey', StringType() , True),
StructField('servicetype', StringType() , True),
StructField('subaccttype', StringType() , True),
StructField('acctrelateoffercode', StringType() , True),
StructField('used', StringType() , True),
StructField('unittype', StringType() , True),
StructField('chargeamt', StringType() , True),
StructField('anynetflag', StringType() , True),
StructField('offerorderintegrationcode', StringType() , True)
])

rdd_sms = df_sms.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],
x[38][0],
x[38][1],
x[38][2].split('_')[0],
x[38][2].split('_')[1] if len(x[38][2].split('_')) > 1 else '',
x[38][3],x[38][4],x[38][5],x[38][6],x[38][7],x[38][8],x[38][9],x[38][10],x[38][11]))

spark.createDataFrame(rdd_sms, schema = smsSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_SMS')

df_sms_usg_sb_acct_pre = spark.sql('''
select
concat(cast(((21*1000000000000000000000000000000000000) 
+ (ccr.serialno*10000000000000000000) 
+ (ccr.subsequence*10000000000000)) as string), substr(ccr.chargingpartynumber,1,14)) as ntwrk_actvty_id,
cast(substr(ccr.chargingtime,9,2) as int) as HR_KEY,
cast(substr(ccr.chargingtime,7,2) as int) as DY_KEY,
cast(substr(ccr.chargingtime,1,4) as int) as year_key,
cast(case when cat.measureid =101 then (cast(ccr.chargeamt as decimal(30,5))/10000)
    else cast(ccr.chargeamt as decimal(30,5))
end  as decimal(30,5))            as ntwrk_acty_chrg_amt,
ccr.subaccttype as sb_acct_id,
0  as sb_acct_fee_typ_cd,
cfe.feeclass as sb_acct_fee_clss_cd,
from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp,
case
  when ccr.offercodelist is null and ccr.offerid is null then 1
    when ccr.offercodelist <> ccr.primaryoffercode_1 
	and  ccr.offercode_1 <> ccr.primaryoffercode_1 then 200+ccr.row_num
  else 100+ccr.row_num
end as  ntwrk_actvty_chrg_seq_nm,
cast( case
    when cat.measureid = 101 then cast((cast(ccr.chargeamt as decimal(38,5))/10000) as decimal(38,5))
    else cast(ccr.chargeamt as decimal(38,5))
   end
as decimal(38,5)) as sb_acct_chrg, 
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
end as sb_acct_chrg_uom_cd,
ccr.usageservicetype  as usg_srvc_typ_cd,
case  when ccr.primaryoffercode_1 is not null then concat(ccr.primaryoffercode_2,ccr.primaryoffercode_1)
end as prmry_offr_id,
ccr.accountid as chrgd_acct_id,
case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
else ccr.sbscrpn_id          
end as chrgd_sbscrpn_id,
ccr.chargingpartynumber     as CHRG_MSISDN,
cast(ccr.used as int) as CHRG_DUR_MEAS,
'Items'   as chrg_dur_uom_cd,
case
  when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 1
  else 0
end as ntwrk_acty_rerated_ind,
ccr.paytype as chrgd_subs_typ,
ccr.billcycleid as BLL_CYCL_ID,
case 
     when ccr.offercodelist is null and ccr.offercode_1 is null then null
	 when ccr.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(ccr.offercode_2,ccr.offercode_1)
 end as chrg_offr_id, 
  case when cat.measureid=101
            then cast((case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc, 
case
  when cat.measureid =1     then 'Second'
  when cat.measureid =101   then 'Baht'
  when cat.measureid =2     then 'Byte'
  when cat.measureid =3     then 'Times'
  when cat.measureid =4     then 'Points'
  when cat.measureid =5     then 'Entries'
  when cat.measureid =6     then 'Items'
  when cat.measureid =7     then 'Day'
  when cat.measureid =502   then 'Days'
  when cat.measureid =508   then 'Points'
end as sb_acct_blnc_uom_cd,
from_unixtime(unix_timestamp(ccr.timestampx,'yyyyMMddHHmmss'))            as actvty_tmstmp,
ccr.process_name as process_name
from DWO_CBS_CDR_SMS as ccr
left outer join (select distinct 0 as feeid , accounttype,measureid from dtphtb.dim_cbs_account_type) cat
on cast(ccr.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cfe
on cfe.feeid = cat.feeid
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where  ccr.resultcode = 0
''')


df_osms = spark.sql('''
select serialno
,sourceserialno
,subsequence
,sourcesubsequence
,chargingpartynumber
,chargingtime
,offercodelist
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_osms
where file_date_p =  '${DATE_DATE}'
''')

osmsSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('subsequence', LongType() , True),
StructField('sourcesubsequence', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('accounttype1', LongType() , True),
StructField('accounttype2', LongType() , True),
StructField('accounttype3', LongType() , True),
StructField('accounttype4', LongType() , True),
StructField('accounttype5', LongType() , True),
StructField('accounttype6', LongType() , True),
StructField('accounttype7', LongType() , True),
StructField('accounttype8', LongType() , True),
StructField('accounttype9', LongType() , True),
StructField('accounttype10', LongType() , True),
StructField('currentacctamount1', LongType() , True),
StructField('currentacctamount2', LongType() , True),
StructField('currentacctamount3', LongType() , True),
StructField('currentacctamount4', LongType() , True),
StructField('currentacctamount5', LongType() , True),
StructField('currentacctamount6', LongType() , True),
StructField('currentacctamount7', LongType() , True),
StructField('currentacctamount8', LongType() , True),
StructField('currentacctamount9', LongType() , True),
StructField('currentacctamount10', LongType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('row_num', StringType() , True),
StructField('offerid', StringType() , True),
StructField('offercode_1', StringType() , True),
StructField('offercode_2', StringType() , True),
StructField('offerorderintegrationkey', StringType() , True),
StructField('servicetype', StringType() , True),
StructField('subaccttype', StringType() , True),
StructField('acctrelateoffercode', StringType() , True),
StructField('used', StringType() , True),
StructField('unittype', StringType() , True),
StructField('chargeamt', StringType() , True),
StructField('anynetflag', StringType() , True),
StructField('offerorderintegrationcode', StringType() , True)
])


rdd_osms = df_osms.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],
x[38][0],
x[38][1],
x[38][2].split('_')[0],
x[38][2].split('_')[1] if len(x[38][2].split('_')) > 1 else '',
x[38][3],x[38][4],x[38][5],x[38][6],x[38][7],x[38][8],x[38][9],x[38][10],x[38][11]))

spark.createDataFrame(rdd_osms, schema = osmsSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_OSMS')

df_sms_usg_sb_acct_pos = spark.sql('''
select
case when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then concat(cast(((20*1000000000000000000000000000000000000) + (ccr.sourceserialno *10000000000000000000) + (ccr.sourcesubsequence*10000000000000)) as string),substr( ccr.chargingpartynumber,1,14)) else concat(cast(((20*1000000000000000000000000000000000000) + (ccr.serialno*10000000000000000000) + (ccr.subsequence*10000000000000)) as string), substr(ccr.chargingpartynumber,1,14)) end as ntwrk_actvty_id,
cast(substr(ccr.chargingtime,9,2) as int) as HR_KEY,
cast(substr(ccr.chargingtime,7,2) as int) as DY_KEY,
cast(substr(ccr.chargingtime,1,4) as int) as year_key,
cast(case when cat.measureid =101 then (cast(ccr.chargeamt as decimal(30,5))/10000)
    else cast(ccr.chargeamt as decimal(30,5))
end  as decimal(30,5))            as ntwrk_acty_chrg_amt,
ccr.subaccttype as sb_acct_id,
0  as sb_acct_fee_typ_cd,
cfe.feeclass as sb_acct_fee_clss_cd,
from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp,
case
  when ccr.offercodelist is null and ccr.offerid is null then 1
when ccr.offercodelist <>  ccr.primaryoffercode_1 
	and  ccr.offercode_1 <>  ccr.primaryoffercode_1 then 200+ccr.row_num
  else 100+ccr.row_num
end as  ntwrk_actvty_chrg_seq_nm,
cast( case
    when cat.measureid = 101 then cast((cast(ccr.chargeamt as decimal(38,5))/10000) as decimal(38,5))
    else cast(ccr.chargeamt as decimal(38,5))
   end
as decimal(38,5)) as sb_acct_chrg,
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
end as sb_acct_chrg_uom_cd,
ccr.usageservicetype  as usg_srvc_typ_cd,
case  when ccr.primaryoffercode_1 is not null then concat( ccr.primaryoffercode_2 , ccr.primaryoffercode_1 )
end as prmry_offr_id,
ccr.accountid as chrgd_acct_id,
case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
else ccr.sbscrpn_id          
end as chrgd_sbscrpn_id,
ccr.chargingpartynumber     as CHRG_MSISDN,
cast(ccr.used as int) as CHRG_DUR_MEAS,
'Items'   as chrg_dur_uom_cd,
case
  when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 1
  else 0
end as ntwrk_acty_rerated_ind,
ccr.paytype as chrgd_subs_typ,
ccr.billcycleid as BLL_CYCL_ID,
case 
     when ccr.offercodelist is null and ccr.offercode_1
	 is null then null
	 when ccr.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(ccr.offercode_2, ccr.offercode_1)
 end as chrg_offr_id, 
  case when cat.measureid=101
            then cast((case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc, 
case
  when cat.measureid =1     then 'Second'
  when cat.measureid =101   then 'Baht'
  when cat.measureid =2     then 'Byte'
  when cat.measureid =3     then 'Times'
  when cat.measureid =4     then 'Points'
  when cat.measureid =5     then 'Entries'
  when cat.measureid =6     then 'Items'
  when cat.measureid =7     then 'Day'
  when cat.measureid =502   then 'Days'
  when cat.measureid =508   then 'Points'
end as sb_acct_blnc_uom_cd,
from_unixtime(unix_timestamp(ccr.timestampx,'yyyyMMddHHmmss'))            as actvty_tmstmp,
ccr.process_name as process_name
from DWO_CBS_CDR_OSMS as ccr
left outer join (select distinct 0 as feeid , accounttype,measureid from dtphtb.dim_cbs_account_type) cat
on cast(ccr.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cfe
on cfe.feeid = cat.feeid
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where ccr.resultcode = 0
''')




df_sms_usg_sb_acct_pos.union(df_sms_usg_sb_acct_pre).registerTempTable('DWB_NTWRK_SMS_USG_SB_ACCT')

df_sms_sub_acct_usage_daily = spark.sql('''
SELECT SMS.*
 FROM 
 ( 
  SELECT 
     ntwrk_actvty_id          AS NTWK_ACTY_ID
    ,hr_key                   AS HR
    ,cast(coalesce(ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,sb_acct_id               AS DEFND_VAL_ID
    ,sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,prmry_offr_id            AS MAIN_OFFER_ID
    ,chrgd_acct_id            AS CHRGD_ACCT_ID
    ,chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,bll_cycl_id              AS BLL_CYCL_ID
    ,chrg_offr_id             AS CHRGD_PROD_ID
    ,sb_acct_blnc             AS NTWK_ACTY_BAL_AFT_AMT
    ,sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('SMS' AS STRING)    AS USG_TYPE_CD
	,process_name           AS PROCESS_NAME
    ,rank() over (partition by ntwrk_actvty_id, rated_tmstmp, actvty_tmstmp,sb_acct_id,ntwrk_actvty_chrg_seq_nm order by actvty_tmstmp desc) as rank_no
  FROM  DWB_NTWRK_SMS_USG_SB_ACCT 
  ) AS SMS
 where SMS.rank_no = 1
 ''')
 
 
df_mms = spark.sql('''
select serialno
,sourceserialno
,subsequence
,sourcesubsequence
,chargingpartynumber
,chargingtime
,offercodelist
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_mms
where file_date_p = '${DATE_DATE}'
''')


mmsSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('subsequence', LongType() , True),
StructField('sourcesubsequence', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('accounttype1', LongType() , True),
StructField('accounttype2', LongType() , True),
StructField('accounttype3', LongType() , True),
StructField('accounttype4', LongType() , True),
StructField('accounttype5', LongType() , True),
StructField('accounttype6', LongType() , True),
StructField('accounttype7', LongType() , True),
StructField('accounttype8', LongType() , True),
StructField('accounttype9', LongType() , True),
StructField('accounttype10', LongType() , True),
StructField('currentacctamount1', LongType() , True),
StructField('currentacctamount2', LongType() , True),
StructField('currentacctamount3', LongType() , True),
StructField('currentacctamount4', LongType() , True),
StructField('currentacctamount5', LongType() , True),
StructField('currentacctamount6', LongType() , True),
StructField('currentacctamount7', LongType() , True),
StructField('currentacctamount8', LongType() , True),
StructField('currentacctamount9', LongType() , True),
StructField('currentacctamount10', LongType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('row_num', StringType() , True),
StructField('offerid', StringType() , True),
StructField('offercode_1', StringType() , True),
StructField('offercode_2', StringType() , True),
StructField('offerorderintegrationkey', StringType() , True),
StructField('servicetype', StringType() , True),
StructField('subaccttype', StringType() , True),
StructField('acctrelateoffercode', StringType() , True),
StructField('used', StringType() , True),
StructField('unittype', StringType() , True),
StructField('chargeamt', StringType() , True),
StructField('anynetflag', StringType() , True),
StructField('offerorderintegrationcode', StringType() , True)
])


rdd_mms = df_mms.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],
x[38][0],
x[38][1],
x[38][2].split('_')[0],
x[38][2].split('_')[1] if len(x[38][2].split('_')) > 1 else '',
x[38][3],x[38][4],x[38][5],x[38][6],x[38][7],x[38][8],x[38][9],x[38][10],x[38][11]))

spark.createDataFrame(rdd_mms, schema = mmsSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_MMS')

df_mms_usg_sb_acct_pre = spark.sql('''
select concat( cast(((41 *1000000000000000000000000000000000000) + (ccr.serialno *10000000000000000000) + (ccr.subsequence *10000000000000)) as string) , substr(ccr.chargingpartynumber,1,14))  as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int)     as hr_key,
  cast(substr(ccr.chargingtime,7,2) as int)     as dy_key,
  cast(substr(ccr.chargingtime,1,4) as int)     as year_key,
  cast(case when cat.measureid = 101 then (cast(ccr.chargeamt as decimal(30,5))/10000) else cast(ccr.chargeamt as decimal(30,5)) end as decimal(30,5)) as ntwrk_acty_chrg_amt,
  ccr.subaccttype       as sb_acct_id,  
  0       as sb_acct_fee_typ_cd,  
  cfe.feeclass        as sb_acct_fee_clss_cd,
  from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp,
  case
	when ccr.offercodelist is null and ccr.offerid is null then 1
	when ccr.offercodelist <> ccr.primaryoffercode_1 
	and   ccr.offercode_1 <> ccr.primaryoffercode_1 then 200+ccr.row_num
  else 100+row_num
  end         as ntwrk_actvty_chrg_seq_nm,
    case
     when cat.measureid = 101 then cast((cast(ccr.chargeamt as decimal(30,5))/10000) as decimal(30,5))
     else cast(ccr.chargeamt as decimal(30,5)) 
  end           as sb_acct_chrg,
   case when cat.measureid =1   then 'Second'
     when cat.measureid =101  then 'Baht'
     when cat.measureid =2   then 'Byte'
     when cat.measureid =3   then 'Times'
     when cat.measureid =4   then 'Points'
     when cat.measureid =5  then 'Entries'
     when cat.measureid =6  then 'Items'
     when cat.measureid =7  then 'Day'
     when cat.measureid =502  then 'Days'
     when cat.measureid =508  then 'Points'
    else cast(cat.measureid as string)
  end           as sb_acct_chrg_uom_cd,
  ccr.usageservicetype      as usg_srvc_typ_cd,
  concat(ccr.primaryoffercode_2,ccr.primaryoffercode_1) 
             as prmry_offr_id,
   ccr.accountid        as chrgd_acct_id,
   case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end as chrgd_sbscrpn_id,
  ccr.chargingpartynumber    as chrg_msisdn,
  cast(ccr.used as int)           as chrg_dur_meas,
  'Items'          as chrg_dur_uom_cd,
  case 
   when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 1
   else 0
  end           as ntwrk_acty_rerated_ind,
  ccr.paytype         as chrgd_subs_typ,
  ccr.billcycleid        as bll_cycl_id,
case 
     when ccr.offercodelist is null and ccr.offercode_1 is null then null
	 when ccr.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(ccr.offercode_2,ccr.offercode_1)
 end as chrg_offr_id,    
  case when cat.measureid=101
            then cast((case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc, 
   case when cat.measureid =1   then 'Second'
     when cat.measureid =101  then 'Baht'
     when cat.measureid =2   then 'Byte'
     when cat.measureid =3   then 'Times'
     when cat.measureid =4   then 'Points'
     when cat.measureid =5  then 'Entries'
     when cat.measureid =6  then 'Items'
     when cat.measureid =7  then 'Day'
     when cat.measureid =502  then 'Days'
     when cat.measureid =508  then 'Points'
   end            as sb_acct_blnc_uom_cd,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss')) as actvty_tmstmp,
  ccr.process_name            as process_name
from DWO_CBS_CDR_MMS as ccr
left outer join (select distinct 0 as feeid , accounttype,measureid from dtphtb.dim_cbs_account_type) cat
on cast(ccr.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cfe
on cfe.feeid = cat.feeid
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp) lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where  ccr.resultcode = 0
''')




df_omms = spark.sql('''
select serialno
,sourceserialno
,subsequence
,sourcesubsequence
,chargingpartynumber
,chargingtime
,offercodelist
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_omms
where file_date_p =  '${DATE_DATE}'
''')

ommsSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('subsequence', LongType() , True),
StructField('sourcesubsequence', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('accounttype1', LongType() , True),
StructField('accounttype2', LongType() , True),
StructField('accounttype3', LongType() , True),
StructField('accounttype4', LongType() , True),
StructField('accounttype5', LongType() , True),
StructField('accounttype6', LongType() , True),
StructField('accounttype7', LongType() , True),
StructField('accounttype8', LongType() , True),
StructField('accounttype9', LongType() , True),
StructField('accounttype10', LongType() , True),
StructField('currentacctamount1', LongType() , True),
StructField('currentacctamount2', LongType() , True),
StructField('currentacctamount3', LongType() , True),
StructField('currentacctamount4', LongType() , True),
StructField('currentacctamount5', LongType() , True),
StructField('currentacctamount6', LongType() , True),
StructField('currentacctamount7', LongType() , True),
StructField('currentacctamount8', LongType() , True),
StructField('currentacctamount9', LongType() , True),
StructField('currentacctamount10', LongType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('row_num', StringType() , True),
StructField('offerid', StringType() , True),
StructField('offercode_1', StringType() , True),
StructField('offercode_2', StringType() , True),
StructField('offerorderintegrationkey', StringType() , True),
StructField('servicetype', StringType() , True),
StructField('subaccttype', StringType() , True),
StructField('acctrelateoffercode', StringType() , True),
StructField('used', StringType() , True),
StructField('unittype', StringType() , True),
StructField('chargeamt', StringType() , True),
StructField('anynetflag', StringType() , True),
StructField('offerorderintegrationcode', StringType() , True)
])


omms_rdd = df_omms.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['subsequence'],
x['sourcesubsequence'],
x['chargingpartynumber'],
x['chargingtime'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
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
x['currentacctamount1'],
x['currentacctamount2'],
x['currentacctamount3'],
x['currentacctamount4'],
x['currentacctamount5'],
x['currentacctamount6'],
x['currentacctamount7'],
x['currentacctamount8'],
x['currentacctamount9'],
x['currentacctamount10'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38].split(',')))\
.map(lambda x: (x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],
x[38][0],
x[38][1],
x[38][2].split('_')[0],
x[38][2].split('_')[1] if len(x[38][2].split('_')) > 1 else '',
x[38][3],x[38][4],x[38][5],x[38][6],x[38][7],x[38][8],x[38][9],x[38][10],x[38][11]))

spark.createDataFrame(omms_rdd, schema = ommsSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_OMMS')

df_mms_usg_sb_acct_pos = spark.sql('''
select 
case 
     when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 
     concat( cast(((40 *1000000000000000000000000000000000000) + (ccr.sourceserialno *10000000000000000000) + (ccr.subsequence *10000000000000)) as string) , substr(ccr.chargingpartynumber,1,14))
else
     concat( cast(((40 *1000000000000000000000000000000000000) + (ccr.serialno *10000000000000000000) + (ccr.subsequence *10000000000000)) as string) , substr(ccr.chargingpartynumber,1,14)) 	 
end as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int)     as hr_key,
  cast(substr(ccr.chargingtime,7,2) as int)     as dy_key,
  cast(substr(ccr.chargingtime,1,4) as int)     as year_key,
  cast(case when cat.measureid = 101 then (cast(ccr.chargeamt as decimal(30,5))/10000) else cast(ccr.chargeamt as decimal(30,5)) end as decimal(30,5)) as ntwrk_acty_chrg_amt,
  ccr.subaccttype       as sb_acct_id,  
  0       as sb_acct_fee_typ_cd,  
  cfe.feeclass        as sb_acct_fee_clss_cd,
  from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp,
  case
	when ccr.offercodelist is null and ccr.offerid is null then 1
	when ccr.offercodelist <> ccr.primaryoffercode_1 
	and  ccr.offercode_1 <> ccr.primaryoffercode_1 then 200+ccr.row_num
  else 100+row_num
  end         as ntwrk_actvty_chrg_seq_nm,
    case
     when cat.measureid = 101 then cast((cast(ccr.chargeamt as decimal(30,5))/10000) as decimal(30,5))
     else cast(ccr.chargeamt as decimal(30,5)) 
  end           as sb_acct_chrg,
   case when cat.measureid =1   then 'Second'
     when cat.measureid =101  then 'Baht'
     when cat.measureid =2   then 'Byte'
     when cat.measureid =3   then 'Times'
     when cat.measureid =4   then 'Points'
     when cat.measureid =5  then 'Entries'
     when cat.measureid =6  then 'Items'
     when cat.measureid =7  then 'Day'
     when cat.measureid =502  then 'Days'
     when cat.measureid =508  then 'Points'
    else cast(cat.measureid as string)
  end           as sb_acct_chrg_uom_cd,
  ccr.usageservicetype      as usg_srvc_typ_cd,
  concat(ccr.primaryoffercode_2,ccr.primaryoffercode_1) 
             as prmry_offr_id,
   ccr.accountid        as chrgd_acct_id,
   case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end as chrgd_sbscrpn_id,
   ccr.chargingpartynumber    as chrg_msisdn,
  cast(ccr.used as int)  as chrg_dur_meas,
  'Items'          as chrg_dur_uom_cd,
  case when ccr.sourceserialno is not null and sourceserialno !=0 then 1 else 0  end as ntwrk_acty_rerated_ind,
  ccr.paytype         as chrgd_subs_typ,
  ccr.billcycleid        as bll_cycl_id,
case 
     when ccr.offercodelist is null and ccr.offercode_1 is null then null
	 when ccr.offercode_1 is null then concat('02',pcn.pack_code) 
else concat(ccr.offercode_2,ccr.offercode_1)
 end as chrg_offr_id,
  case when cat.measureid=101
            then cast((case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(ccr.accounttype1 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(ccr.subaccttype as string) then ccr.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc, 
   case when cat.measureid =1   then 'Second'
     when cat.measureid =101  then 'Baht'
     when cat.measureid =2   then 'Byte'
     when cat.measureid =3   then 'Times'
     when cat.measureid =4   then 'Points'
     when cat.measureid =5  then 'Entries'
     when cat.measureid =6  then 'Items'
     when cat.measureid =7  then 'Day'
     when cat.measureid =502  then 'Days'
     when cat.measureid =508  then 'Points'
   end as sb_acct_blnc_uom_cd,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss')) as actvty_tmstmp,
  ccr.process_name            as process_name
from DWO_CBS_CDR_OMMS as ccr
left outer join (select distinct 0 as feeid ,accounttype,measureid from dtphtb.dim_cbs_account_type) cat
on cast(ccr.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cfe
on cfe.feeid = cat.feeid
left outer join (select pack_code ,max(effc_date),max(expr_date) from dtphtb.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where  ccr.resultcode = 0
''')

df_mms_usg_sb_acct_pos.union(df_mms_usg_sb_acct_pre).registerTempTable('DWB_NTWRK_MMS_USG_SB_ACCT')

df_mms_sub_acct_usage_daily = spark.sql('''
SELECT MMS.*
 FROM 
 ( SELECT 
     ntwrk_actvty_id          AS NTWK_ACTY_ID
    ,hr_key                   AS HR
    ,cast(coalesce(ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,sb_acct_id               AS DEFND_VAL_ID
    ,sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,prmry_offr_id            AS MAIN_OFFER_ID
    ,chrgd_acct_id            AS CHRGD_ACCT_ID
    ,chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,bll_cycl_id              AS BLL_CYCL_ID
    ,chrg_offr_id             AS CHRGD_PROD_ID
    ,sb_acct_blnc             AS NTWK_ACTY_BAL_AFT_AMT
    ,sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('MMS' AS STRING)    AS USG_TYPE_CD
	,process_name           AS PROCESS_NAME
    ,rank() over (partition by ntwrk_actvty_id, rated_tmstmp, actvty_tmstmp,sb_acct_id,ntwrk_actvty_chrg_seq_nm order by actvty_tmstmp desc) as rank_no
  FROM  DWB_NTWRK_MMS_USG_SB_ACCT
  ) AS MMS
 where MMS.rank_no = 1
''')



	


df_content = spark.sql('''
select serialno
,sourceserialno
,chargingpartynumber
,chargingtime
,offercode
,offercodelist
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_content
where file_date_p =  '${DATE_DATE}'
''')

contentSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercode', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('seq_nbr', LongType() , True),
StructField('new_accounttype', LongType() , True),
StructField('new_currentacctamount', LongType() , True),
StructField('new_feetype', LongType() , True),
StructField('new_chargeamount', LongType() , True)
])


rdd_content = df_content.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['chargingpartynumber'],
x['chargingtime'],
x['offercode'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
x['primaryofferid'],
x['usageservicetype'],
x['accountid'],
x['sbscrpn_id'],
x['paytype'],
x['billcycleid'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_vas([\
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
.map(lambda x: (x[0],x[1],x[2],x[3],str(x[4]),x[5],x[6],x[7],x[8],x[9],x[10],x[11],x[12],x[13],x[14],x[15],x[16],
x[17][0],x[17][1],x[17][2],x[17][3],x[17][4]))

spark.createDataFrame(rdd_content, schema = contentSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_CONTENT')


df_vas_usg_sb_acct_pre = spark.sql('''
select
 concat(  cast((51 * 1000000000000000000000000000000000000) + (ccr.serialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
                                                  as ntwrk_actvty_id,
 cast(substr(ccr.chargingtime,9,2) as int)        as hr_key,
 cast(substr(ccr.chargingtime,7,2) as int)        as dy_key,
 cast(substr(ccr.chargingtime,1,4) as int)        as year_key,
 ccr.new_accounttype         as sb_acct_id,
 ccr.new_feetype          as sb_acct_fee_typ_cd,
 cf.feeclass           as sb_acct_fee_clss_cd,
 from_unixtime(unix_timestamp(ccr.chargingtime,'yyyyMMddHHmmss'))
              as rated_tmstmp,
  CASE
    WHEN ccr.new_accounttype is not null AND ccr.new_accounttype>0 THEN ccr.seq_nbr
  END
              as ntwrk_actvty_chrg_seq_nm,
 cast(case when ca.measureid =101 then (ccr.new_chargeamount/10000)
		else ccr.new_chargeamount
 end
  as decimal(30,5))            as sb_acct_chrg,
 case 
  when ca.measureid = 1  then 'Second'
  when ca.measureid = 101 then 'Baht'
  when ca.measureid = 2  then 'Byte'
  when ca.measureid = 3  then 'Times'
  when ca.measureid = 4  then 'Points'
  when ca.measureid = 5 then 'Entries'
  when ca.measureid = 6 then 'Items'
  when ca.measureid = 7 then 'Day'
  when ca.measureid = 502 then 'Days'
  when ca.measureid = 508 then 'Points'
  else cast(ca.measureid as string)
 end
              as sb_acct_chrg_uom_cd,
 ccr.usageservicetype        as usg_srvc_typ_cd,
 concat(ccr.primaryoffercode_2,ccr.primaryoffercode_1)
              as prmry_offr_id,
 ccr.accountid          as chrgd_acct_id,
   case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
  else ccr.sbscrpn_id          
  end as chrgd_sbscrpn_id,
 ccr.chargingpartynumber      as chrg_msisdn,
  CASE 
  WHEN ccr.sourceserialno is not null and ccr.sourceserialno <> 0 THEN 1
  ELSE 0
 END
                       as ntwrk_acty_rerated_ind,
 ccr.paytype           as chrgd_subs_typ,
 ccr.billcycleid          as bll_cycl_id,
 case
  when ccr.new_accounttype is not null
   then concat(SUBSTR(ccr.offercode, instr(ccr.offercode, '_' )+1, 2),TRIM(SUBSTR(ccr.offercode, 1, instr(ccr.offercode, '_' )-1)))
  else 
   null
 end as chrg_offr_id,
 cast(case when ca.measureid =101 then (ccr.new_currentacctamount/10000)
  else ccr.new_currentacctamount
 end
  as DECIMAL(30,5))            as sb_acct_blnc,
 case 
  when ca.measureid = 1  then 'Second'
  when ca.measureid = 101 then 'Baht'
  when ca.measureid = 2  then 'Byte'
  when ca.measureid = 3  then 'Times'
  when ca.measureid = 4  then 'Points'
  when ca.measureid = 5 then 'Entries'
  when ca.measureid = 6 then 'Items'
  when ca.measureid = 7 then 'Day'
  when ca.measureid = 502 then 'Days'
  when ca.measureid = 508 then 'Points'
  /*--else ca.measureid*/
 end
              as sb_acct_blnc_uom_cd,
 from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss'))
              as actvty_tmstmp,
ccr.process_name           as process_name 
from DWO_CBS_CDR_CONTENT ccr
left outer join (select distinct accounttype, measureid from dtphtb.dim_cbs_account_type) ca 
ON ccr.new_accounttype = ca.accounttype 
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cf 
ON cf.feeid = ccr.new_feetype
left outer join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where ccr.resultcode=0
''')



df_ocontent = spark.sql('''
select serialno
,sourceserialno
,chargingpartynumber
,chargingtime
,offercode
,offercodelist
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
,timestampx
,process_name
,resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_cbs_cdr_ocontent
where file_date_p =  '${DATE_DATE}'
''')

ocontentSchema = StructType([
StructField('serialno', LongType() , True),
StructField('sourceserialno', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercode', StringType() , True),
StructField('offercodelist', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('seq_nbr', LongType() , True),
StructField('new_accounttype', LongType() , True),
StructField('new_currentacctamount', LongType() , True),
StructField('new_feetype', LongType() , True),
StructField('new_chargeamount', LongType() , True)
])



rdd_ocontent = df_ocontent.rdd.flatMap(lambda x: [(
x['serialno'],
x['sourceserialno'],
x['chargingpartynumber'],
x['chargingtime'],
x['offercode'],
str(x['offercodelist']).split('_')[0].split(';')[-1] if len(str(x['offercodelist']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
x['primaryofferid'],
x['usageservicetype'],
x['accountid'],
x['sbscrpn_id'],
x['paytype'],
x['billcycleid'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_vas([\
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
.map(lambda x: (x[0],x[1],x[2],x[3],str(x[4]),x[5],x[6],x[7],x[8],x[9],x[10],x[11],x[12],x[13],x[14],x[15],x[16],
x[17][0],x[17][1],x[17][2],x[17][3],x[17][4]))

spark.createDataFrame(rdd_ocontent, schema = ocontentSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_OCONTENT')

df_vas_usg_sb_acct_pos = spark.sql('''
select
 CASE 
  WHEN ccr.sourceserialno is not null and ccr.sourceserialno <> 0 THEN
   concat(  cast((50 * 1000000000000000000000000000000000000) + (ccr.sourceserialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
  ELSE
   concat(  cast((50 * 1000000000000000000000000000000000000) + (ccr.serialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
 END
                                                  as ntwrk_actvty_id,
 cast(substr(ccr.chargingtime,9,2) as int)        as hr_key,
 cast(substr(ccr.chargingtime,7,2) as int)        as dy_key,
 cast(substr(ccr.chargingtime,1,4) as int)        as year_key,
 ccr.new_accounttype         as sb_acct_id,
 ccr.new_feetype          as sb_acct_fee_typ_cd,
 /*--TBD (Left Join)*/
 cf.feeclass           as sb_acct_fee_clss_cd,

 from_unixtime(unix_timestamp(ccr.chargingtime,'yyyyMMddHHmmss'))
              as rated_tmstmp,
  CASE
    WHEN ccr.new_accounttype is not null AND ccr.new_accounttype>0 THEN ccr.seq_nbr
  END
              as ntwrk_actvty_chrg_seq_nm,
 /*--FOR_OCONTENT*/
 cast(case
  when ca.measureid =101 then (ccr.new_chargeamount/10000)
  else ccr.new_chargeamount
 end
   as decimal(30,5))           as sb_acct_chrg,
 case 
  when ca.measureid = 1  then 'Second'
  when ca.measureid = 101 then 'Baht'
  when ca.measureid = 2  then 'Byte'
  when ca.measureid = 3  then 'Times'
  when ca.measureid = 4 then 'Points'
  when ca.measureid = 5 then 'Entries'
  when ca.measureid = 6 then 'Items'
  when ca.measureid = 7 then 'Day'
  when ca.measureid = 502 then 'Days'
  when ca.measureid = 508 then 'Points'
  else cast(ca.measureid as string)
 end
              as sb_acct_chrg_uom_cd,
 /*--FOR_OCONTENT*/
 ccr.usageservicetype        as usg_srvc_typ_cd,
 concat(ccr.primaryoffercode_2,ccr.primaryoffercode_1)
              as prmry_offr_id,
 ccr.accountid          as chrgd_acct_id,
  case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
  else ccr.sbscrpn_id          
  end as chrgd_sbscrpn_id,
 ccr.chargingpartynumber      as chrg_msisdn,
 CASE 
  WHEN ccr.sourceserialno is not null and ccr.sourceserialno <> 0 THEN 1
  ELSE 0
 END
                       as ntwrk_acty_rerated_ind,
 ccr.paytype           as chrgd_subs_typ,
 ccr.billcycleid          as bll_cycl_id,
 /*--FOR_OCONTENT*/
 case
  when ccr.new_accounttype is not null
   then concat(SUBSTR(ccr.offercode, instr(ccr.offercode, '_' )+1, 2),TRIM(SUBSTR(ccr.offercode, 1, instr(ccr.offercode, '_' )-1)))
  else null
 end
              as chrg_offr_id,
 cast(case
  when ca.measureid =101 then (ccr.new_currentacctamount/10000)
  else ccr.new_currentacctamount
 end
              as DECIMAL(30,5))  as sb_acct_blnc,
 case 
  when ca.measureid = 1  then 'Second'
  when ca.measureid = 101 then 'Baht'
  when ca.measureid = 2  then 'Byte'
  when ca.measureid = 3  then 'Times'
  when ca.measureid = 4  then 'Points'
  when ca.measureid = 5 then 'Entries'
  when ca.measureid = 6 then 'Items'
  when ca.measureid = 7 then 'Day'
  when ca.measureid = 502 then 'Days'
  when ca.measureid = 508 then 'Points'
  /*--else ca.measureid*/
 end
              as sb_acct_blnc_uom_cd,
 from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss'))
              as actvty_tmstmp,
  ccr.process_name            as process_name
from DWO_CBS_CDR_OCONTENT ccr
left outer join (select distinct accounttype, measureid from dtphtb.dim_cbs_account_type) ca 
ON ccr.new_accounttype=ca.accounttype 
left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cf
ON cf.feeid = ccr.new_feetype
left outer join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
WHERE ccr.resultcode=0
''')



df_mgr = spark.sql('''
select serialno
,chargingpartynumber
,chargingtime
,offercode
,primaryoffercode
,offerid
,primaryofferid
,usageservicetype
,accountid
,sbscrpn_id
,paytype
,billcycleid
,reasoncode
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
,timestampx
,process_name
,resultcode
from ${DB_ODS}.dwo_cbs_cdr_mgr
where file_date_p =  '${DATE_DATE}'
and resultcode=0
and usageservicetype = 3906
and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
''')

mgrSchema = StructType([
StructField('serialno', LongType() , True),
StructField('chargingpartynumber', StringType() , True),
StructField('chargingtime', StringType() , True),
StructField('offercode', StringType() , True),
StructField('primaryoffercode_1', StringType() , True),
StructField('primaryoffercode_2', StringType() , True),
StructField('offerid', StringType() , True),
StructField('primaryofferid', StringType() , True),
StructField('usageservicetype', LongType() , True),
StructField('accountid', StringType() , True),
StructField('sbscrpn_id', LongType() , True),
StructField('paytype', StringType() , True),
StructField('billcycleid', StringType() , True),
StructField('reasoncode', LongType() , True),
StructField('timestampx', StringType() , True),
StructField('process_name', StringType() , True),
StructField('resultcode', LongType() , True),
StructField('seq_nbr', LongType() , True),
StructField('new_accounttype', LongType() , True),
StructField('new_currentacctamount', LongType() , True),
StructField('new_feetype', LongType() , True),
StructField('new_chargeamount', LongType() , True)
])


rdd_mgr = df_mgr.rdd.flatMap(lambda x: [(
x['serialno'],
x['chargingpartynumber'],
x['chargingtime'],
x['offercode'],
str(x['primaryoffercode']).split('_')[0] if len(str(x['primaryoffercode']).split('_')) > 0 else '',
str(x['primaryoffercode']).split('_')[1] if len(str(x['primaryoffercode']).split('_')) > 1 else '',
x['offerid'],
x['primaryofferid'],
x['usageservicetype'],
x['accountid'],
x['sbscrpn_id'],
x['paytype'],
x['billcycleid'],
x['reasoncode'],
x['timestampx'],
x['process_name'],
x['resultcode'],
w) for w in split_vas([\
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
.map(lambda x: (x[0],x[1],x[2],str(x[3]),x[4],x[5],str(x[6]),x[7],x[8],x[9],x[10],x[11],x[12],x[13],x[14],x[15],x[16],
x[17][0],x[17][1],x[17][2],x[17][3],x[17][4]))

spark.createDataFrame(rdd_mgr, schema = mgrSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_MGR')

df_mgr_usg_sb_acct = spark.sql('''
 select
  concat(  cast((61 * 1000000000000000000000000000000000000) + (ccr.serialno * 10000000000000000000) as string), (ccr.chargingpartynumber))
                                                   as ntwrk_actvty_id,
 cast(substr(ccr.chargingtime,9,2) as int)        as hr_key,
 cast(substr(ccr.chargingtime,7,2) as int)        as dy_key,
 cast(substr(ccr.chargingtime,1,4) as int)        as year_key,
  ccr.new_accounttype         as sb_acct_id,
  ccr.new_feetype             as sb_acct_fee_typ_cd,
  /*--TBD (Left Join)*/
  cf.feeclass           as sb_acct_fee_clss_cd,
 
  from_unixtime(unix_timestamp(ccr.chargingtime,'yyyyMMddHHmmss'))
               as rated_tmstmp,
  CASE
    WHEN ccr.new_accounttype is not null AND ccr.new_accounttype>0 THEN ccr.seq_nbr
  END
              as ntwrk_actvty_chrg_seq_nm,
  /*--FOR_MGR*/
  cast(case 
   when ca.measureid = 101 and cf.feeid = 1 then (ccr.new_chargeamount/10000.0000) * (-1)
   when ca.measureid = 101 and cf.feeid <> 1 then (ccr.new_chargeamount/10000.0000)
   else new_chargeamount
  end
   as decimal(30,5))            as sb_acct_chrg,
  case 
   when ca.measureid = 1  then 'Second'
   when ca.measureid = 101 then 'Baht'
   when ca.measureid = 2  then 'Byte'
   when ca.measureid = 3  then 'Times'
   when ca.measureid = 4  then 'Points'
   when ca.measureid = 5 then 'Entries'
   when ca.measureid = 6 then 'Items'
   when ca.measureid = 7 then 'Day'
   when ca.measureid = 502 then 'Days'
   when ca.measureid = 508 then 'Points'
   else cast(ca.measureid as string)
  end
               as sb_acct_chrg_uom_cd,
  /*--FOR_MGR*/
  CASE ccr.reasoncode
   WHEN 5392 THEN 1814 /*--App Store*/
   WHEN 5395 THEN 1810 /*--iRobot*/
   WHEN 5396 THEN 1811 /*--Other Charges*/
   WHEN 5397 THEN 1812 /*--iRobot-LINE*/
   WHEN 5398 THEN 1829 /*--Dynamic CPA Charging*/
   WHEN 5399 THEN 1813 /*--Airtime Top up*/
   WHEN 5400 THEN 1800 /*--Refund API-CPA*/
   WHEN 5401 THEN 1806 /*--Refund API-WAP*/
  END
               as usg_srvc_typ_cd,
  concat(ccr.primaryoffercode_2,ccr.primaryoffercode_1)
               as prmry_offr_id,
  ccr.accountid          as chrgd_acct_id,
  case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
  else ccr.sbscrpn_id          
  end as chrgd_sbscrpn_id,
  ccr.chargingpartynumber      as chrg_msisdn,
  /*--For Prepaid ntwrk_acty_rerated_ind will always be '0'*/
  0                     as ntwrk_acty_rerated_ind,
  ccr.paytype           as chrgd_subs_typ,
  ccr.billcycleid          as bll_cycl_id,
  /*--FOR_MGR*/
  CASE 
   WHEN (ccr.offercode = '0' OR ccr.offercode IS NULL) AND (ccr.offerid <> '0' AND ccr.offerid IS NOT NULL) AND (pcn.pack_code IS NULL) AND (pf.offertype = 1) THEN NULL
   WHEN ((ccr.offercode <> '0'  AND ccr.offercode IS NOT NULL) AND (pf.offertype = 1)) THEN 
   CASE 
    WHEN (instr (ccr.offercode,'_' )-1  <0 ) THEN NULL 
    ELSE concat('PKPL_', TRIM(SUBSTR(ccr.offercode , instr(ccr.offercode, '_' )+1 ,2)),TRIM(SUBSTR(ccr.offercode,1,instr(ccr.offercode, '_' )-1))) END
   WHEN (pcn.pack_code IS NOT NULL AND pcn.pack_type IN ('20', '30')) 
   THEN concat('PKPL_02',pcn.pack_code)
  END
               as chrg_offr_id,
  cast(case
   when ca.measureid =101 then (ccr.new_currentacctamount/10000)
   else ccr.new_currentacctamount
  end
               as DECIMAL(30,5))  as sb_acct_blnc,
  case 
   when ca.measureid = 1  then 'Second'
   when ca.measureid = 101 then 'Baht'
   when ca.measureid = 2  then 'Byte'
   when ca.measureid = 3  then 'Times'
   when ca.measureid = 4  then 'Points'
   when ca.measureid = 5 then 'Entries'
   when ca.measureid = 6 then 'Items'
   when ca.measureid = 7 then 'Day'
   when ca.measureid = 502 then 'Days'
   when ca.measureid = 508 then 'Points'
   /*--else ca.measureid*/
  end
               as sb_acct_blnc_uom_cd,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss'))
               as actvty_tmstmp,
  ccr.process_name            as process_name
 from  DWO_CBS_CDR_MGR ccr
 left outer join (select distinct accounttype, measureid from dtphtb.dim_cbs_account_type) ca 
 ON ccr.new_accounttype=ca.accounttype
 LEFT OUTER JOIN (select offr_id, max(effc_date), pack_code, pack_type from dtphtb.dim_ccb_cs_pkpl_pcn where offr_id is not null and offr_id <> 0 group by offr_id, pack_code, pack_type) pcn
  ON cast(ccr.offerid as string) = cast(pcn.offr_id as string)
 left outer join (select distinct productofferkey,offertype from dtphtb.dim_cbs_ts_productoffer)pf
 on cast(ccr.offerid as string) = cast(pf.productofferkey as string)
 left outer join (select distinct feeid, feeclass from dtphtb.dim_cbs_feeid) cf 
 ON cf.feeid = ccr.new_feetype
left outer join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from dtphtb.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
''')


df_mgr_usg_sb_acct.union(df_vas_usg_sb_acct_pre).union(df_vas_usg_sb_acct_pos).registerTempTable('DWB_NTWRK_VAS_USG_SB_ACCT')


df_vas_sub_acct_usage_daily  = spark.sql('''
 SELECT VAS.*
 FROM 
 ( SELECT 
     ntwrk_actvty_id          AS NTWK_ACTYT_ID
    ,hr_key                   AS HR
    ,cast(coalesce(sb_acct_chrg,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,cast(sb_acct_id   AS STRING) AS DEFND_VAL_ID
    ,sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,cast(ntwrk_actvty_chrg_seq_nm as bigint) AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    ,cast(sb_acct_chrg as decimal(38,4))      AS SUB_ACCT_CHRG_AMT
    ,sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,prmry_offr_id            AS MAIN_OFFER_ID
    ,chrgd_acct_id            AS CHRGD_ACCT_ID
    ,chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,cast(null as int)        AS DEFND_VAL_CHRG_DUR_MEAS
    ,cast(null as string)     AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,bll_cycl_id              AS BLL_CYCL_ID
    ,chrg_offr_id             AS CHRGD_PROD_ID
    ,sb_acct_blnc             AS NTWK_ACTY_BAL_AFT_AMT
    ,sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('CONTENT' AS STRING) AS USG_TYPE_CD
	,PROCESS_NAME
    ,rank() over (partition by ntwrk_actvty_id, rated_tmstmp, actvty_tmstmp,sb_acct_id,ntwrk_actvty_chrg_seq_nm order by actvty_tmstmp desc) as rank_no
  FROM  DWB_NTWRK_VAS_USG_SB_ACCT
  ) AS VAS
 where VAS.rank_no = 1
''')

df_sub_acct_usage_daily  = df_voice_sub_acct_usage_daily.union(df_data_sub_acct_usage_daily).union(df_sms_sub_acct_usage_daily).union(df_mms_sub_acct_usage_daily).union(df_vas_sub_acct_usage_daily).persist()


df_sub_acct_usage_daily.registerTempTable('SUB_ACCT_USAGE_DAILY')

spark.sql('''
INSERT OVERWRITE TABLE DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY PARTITION (DATA_DT='${DATE_DATE}',PRE_PST_NOW_PMT_CD='0')
SELECT
  NTWK_ACTY_ID
, HR
, NTWRK_ACTY_CHRG_AMT
, DEFND_VAL_ID
, DEFND_VAL_FEE_TYPE_CD
, DEFND_VAL_FEE_CLASS_CD
, NTWK_ACTY_START_DTTM
, NTWK_ACTY_APPL_CHRG_SEQ_NUM
, SUB_ACCT_CHRG_AMT
, SUB_ACCT_CHRG_UOM_CD
, USG_SRVC_PROD_ID
, MAIN_OFFER_ID
, CHRGD_ACCT_ID
, CHRGD_SBSCRPN_ID
, CHRGD_ACCS_METH_ID
, DEFND_VAL_CHRG_DUR_MEAS
, DEFND_VAL_CHRG_DUR_UOM_CD
, NTWRK_ACTY_RERATED_IND
, BLL_CYCL_ID
, CHRGD_PROD_ID
, NTWK_ACTY_BAL_AFT_AMT
, NTWK_ACTY_BAL_UOM_CD
, NTWK_ACTY_STAT_DTTM
, USG_TYPE_CD
, PROCESS_NAME
, '${DATE_DATE}' AS FILE_DT
, ${EXECUTION_ID}  AS  EXECUTION_ID
FROM SUB_ACCT_USAGE_DAILY
where PRE_PST_NOW_PMT_CD = '0' /* 0: Prepaid */
 ''')



spark.sql('''
INSERT OVERWRITE TABLE DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY PARTITION (DATA_DT='${DATE_DATE}',PRE_PST_NOW_PMT_CD='1')
SELECT
  NTWK_ACTY_ID
, HR
, NTWRK_ACTY_CHRG_AMT
, DEFND_VAL_ID
, DEFND_VAL_FEE_TYPE_CD
, DEFND_VAL_FEE_CLASS_CD
, NTWK_ACTY_START_DTTM
, NTWK_ACTY_APPL_CHRG_SEQ_NUM
, SUB_ACCT_CHRG_AMT
, SUB_ACCT_CHRG_UOM_CD
, USG_SRVC_PROD_ID
, MAIN_OFFER_ID
, CHRGD_ACCT_ID
, CHRGD_SBSCRPN_ID
, CHRGD_ACCS_METH_ID
, DEFND_VAL_CHRG_DUR_MEAS
, DEFND_VAL_CHRG_DUR_UOM_CD
, NTWRK_ACTY_RERATED_IND
, BLL_CYCL_ID
, CHRGD_PROD_ID
, NTWK_ACTY_BAL_AFT_AMT
, NTWK_ACTY_BAL_UOM_CD
, NTWK_ACTY_STAT_DTTM
, USG_TYPE_CD
, PROCESS_NAME
,'${DATE_DATE}' AS FILE_DT
, ${EXECUTION_ID} AS EXECUTION_ID
FROM SUB_ACCT_USAGE_DAILY
where PRE_PST_NOW_PMT_CD = '1'  /* 1: Postpaid */
 ''')





