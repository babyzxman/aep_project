#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_005.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY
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
#  1.0     Gun T.            2020-11-04                     Initial Version
#  1.1     Varaporn L.       2025-03-19                     Revised source table to be dwo_phx_cbs_cdr_data
#  1.2     Varaporn L.       2025-08-13                     Change INSERT OVERWRITE to INSERT INTO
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

def split_tariff(tariff):
	output=[]
	if tariff :
		list_tariff = tariff.split(';')
		for i in range(1,len(list_tariff)-1):
			output.append(str(i)+','+list_tariff[i])
	else:
		output=[',,,,,,,']
	return(output)
df_data = spark.sql('''
select 
CDR_ID                         as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as subsequence
,CAST(null AS BIGINT)           as sourcesubsequence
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
,CHARGINGTYPE                   as datachargingtype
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
,elapseduration
,callingcellid
,RESULT_CODE                    as resultcode
,roamstate
,callingpartynumber
,callingpartyimsi
,imei
,callinghomecountrycode
,callinghomeareanumber
,chargetariffinfo
,ONLINECHARGINGFLAG             as onlinetype
,callingroamcountrycode
,callingroamareanumber
,0                              as discountamount
,CAST(MAINBALANCEINFO AS BIGINT) as prepaidbalance
,cast(null as bigint)             as secondprepaidaccountbalance
,cast(null as string)           as secondchargingpartypaytype
,cast(null as string)           as secondchargingpartybillcycleid
,cast(null as string)           as secondaccountkey
,homezoneid     
,ELAPSEDURATION                 as chargeduration
,TOTALFLUX                      as totalchargeflux
,DEBIT_FROM_PREPAID             as chargefromprepaid
,DEBIT_FROM_POSTPAID            as chargefrompostpaid
,FREE_UNIT_AMOUNT_OF_FLUX       as chargeoffluxaccounts
,FREE_UNIT_AMOUNT_OF_DURATION   as chargeofdurationaccounts
,DEBIT_AMOUNT                   as chargeoffundaccounts
,cast(null as bigint)             as chargefromsecondprepaidaccount
,cast(null as bigint)           as chargeoffluxsecondaccounts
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
,TOTALFLUX                      as totalflux
,apn
,chargingid
,ratinggroup
,RATTYPE                        as x3gpprattype
,comp_cd
,file_date
,ggsnaddress
from ${DB_ODS}.dwo_phx_cbs_cdr_data
where file_date_p =  '${DATE_DATE}'
and load_date between '${START_TIME}' AND '${END_TIME}'
and RESULT_CODE = 0
and PAYTYPE = '0'
and (CHG_BALANCE_01 <> 0 or CHG_BALANCE_02 <> 0 or CHG_BALANCE_03 <> 0 or CHG_BALANCE_04 <> 0  or CHG_BALANCE_05 <> 0 
or CHG_BALANCE_06 <> 0  or CHG_BALANCE_07 <> 0  or CHG_BALANCE_08 <> 0 or CHG_BALANCE_09 <> 0  or CHG_BALANCE_10 <> 0 )

''')


dfSchema = StructType([
StructField('row_num', StringType() , True) ,
StructField('offerid', StringType() , True) ,
StructField('offercode_1', StringType() , True) ,
StructField('offercode_2', StringType() , True) ,
StructField('offerorderintegrationkey', StringType() , True) ,
StructField('servicetype', StringType() , True) ,
StructField('defnd_val_id', StringType() , True) ,
StructField('acctrelateoffercode', StringType() , True) ,
StructField('defnd_val_chrg_dur_meas', StringType() , True) ,
StructField('unittype', StringType() , True) ,
StructField('chargeamt', StringType() , True) ,
StructField('anynetflag', StringType() , True) ,
StructField('offerorderintegrationcode', StringType() , True) ,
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
StructField('datachargingtype', StringType() , True) ,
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
StructField('elapseduration', LongType() , True) ,
StructField('callingcellid', StringType() , True) ,
StructField('resultcode', LongType() , True) ,
StructField('roamstate', StringType() , True) ,
StructField('callingpartynumber', StringType() , True) ,
StructField('callingpartyimsi', StringType() , True) ,
StructField('imei', StringType() , True) ,
StructField('callinghomecountrycode', LongType() , True) ,
StructField('callinghomeareanumber', LongType() , True) ,
StructField('chargetariffinfo', StringType() , True) ,
StructField('onlinetype', StringType() , True) ,
StructField('callingroamcountrycode', LongType() , True) ,
StructField('callingroamareanumber', LongType() , True) ,
StructField('discountamount', LongType() , True) ,
StructField('prepaidbalance', LongType() , True) ,
StructField('secondprepaidaccountbalance', LongType() , True) ,
StructField('secondchargingpartypaytype', StringType() , True) ,
StructField('secondchargingpartybillcycleid', StringType() , True) ,
StructField('secondaccountkey', StringType() , True) ,
StructField('homezoneid', StringType() , True) ,
StructField('chargeduration', LongType() , True) ,
StructField('totalchargeflux', LongType() , True) ,
StructField('chargefromprepaid', LongType() , True) ,
StructField('chargefrompostpaid', LongType() , True) ,
StructField('chargeoffluxaccounts', LongType() , True) ,
StructField('chargeofdurationaccounts', LongType() , True) ,
StructField('chargeoffundaccounts', LongType() , True) ,
StructField('chargefromsecondprepaidaccount', LongType() , True) ,
StructField('chargeoffluxsecondaccounts', LongType() , True) ,
StructField('chargeofdurationsecondaccounts', LongType() , True) ,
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
StructField('totalflux', LongType() , True) ,
StructField('apn', StringType() , True) ,
StructField('chargingid', StringType() , True) ,
StructField('ratinggroup', StringType() , True) ,
StructField('x3gpprattype', LongType() , True) ,
StructField('comp_cd', StringType() , True) ,
StructField('file_date', StringType() , True) ,
StructField('ggsn_ip_addr', StringType() , True)
])



rdd_data = df_data.rdd.flatMap(lambda x: [(
w,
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
x['timestampx'],
x['process_name'],
x['callinghomenetworkcode'],
x['callingroamnetworkcode'],
x['accountkey'],
x['elapseduration'],
x['callingcellid'],
x['resultcode'],
x['roamstate'],
x['callingpartynumber'],
x['callingpartyimsi'],
x['imei'],
x['callinghomecountrycode'],
x['callinghomeareanumber'],
x['chargetariffinfo'],
x['onlinetype'],
x['callingroamcountrycode'],
x['callingroamareanumber'],
x['discountamount'],
x['prepaidbalance'],
x['secondprepaidaccountbalance'],
str(x['secondchargingpartypaytype']),
str(x['secondchargingpartybillcycleid']),
x['secondaccountkey'],
x['homezoneid'],
x['chargeduration'],
x['totalchargeflux'],
x['chargefromprepaid'],
x['chargefrompostpaid'],
x['chargeoffluxaccounts'],
x['chargeofdurationaccounts'],
x['chargeoffundaccounts'],
x['chargefromsecondprepaidaccount'],
x['chargeoffluxsecondaccounts'],
x['chargeofdurationsecondaccounts'],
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
x['totalflux'],
x['apn'],
x['chargingid'],
x['ratinggroup'],
x['x3gpprattype'],
x['comp_cd'],
x['file_date'],
x['ggsnaddress']\
) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0].split(','),x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],x[39],x[40],
x[41],x[42],x[43],x[44],x[45],x[46],x[47],x[48],x[49],x[50],
x[51],x[52],x[53],x[54],x[55],x[56],x[57],x[58],x[59],x[60],
x[61],x[62],x[63],x[64],x[65],x[66],x[67],x[68],x[69],x[70],
x[71],x[72],x[73],x[74],x[75],x[76],x[77],x[78],x[79]))\
.map(lambda x: (\
x[0][0],
x[0][1],
x[0][2].split('_')[0],
x[0][2].split('_')[1] if len(x[0][2].split('_')) > 1 else '',
None,None,x[0][3],None,None,x[0][5],x[0][6],None,x[0][7],
x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],x[39],x[40],
x[41],x[42],x[43],x[44],x[45],x[46],str(x[47]),str(x[48]),x[49],x[50],
x[51],x[52],x[53],x[54],x[55],x[56],x[57],x[58],x[59],x[60],
x[61],x[62],x[63],x[64],x[65],x[66],x[67],x[68],x[69],x[70],
x[71],x[72],x[73],x[74],x[75],x[76],x[77],x[78],x[79]\
))

spark.createDataFrame(rdd_data, schema = dfSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_DATA')


spark.sql('''
select	   
 concat(cast(((31*1000000000000000000000000000000000000)+(dat.serialno*10000000000000000000)+(dat.subsequence*10000000000000)) as string),substr(dat.chargingpartynumber,1,14)) as ntwrk_actvty_id
 ,cast(substr(dat.chargingtime,9,2) as int) as hr_key
 ,cast(substr(dat.chargingtime,7,2) as int) as dy_key
 ,cast(substr(dat.chargingtime,1,4) as int) as year_key  
 ,dat.serialno as ntwrk_acty_srl_ref_nm 
 ,dat.subsequence as ntwrk_acty_sub_seq_ref_nm 
 ,case 
 when dat.sourceserialno is not null and dat.sourceserialno <> 0 then 1
 else 0 end as ntwrk_acty_rerated_ind
 ,case when dat.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else dat.sbscrpn_id          
  end 				   as sbscrptn_id
 ,dat.chargingpartynumber as chrgd_msisdn
 ,from_unixtime(unix_timestamp(dat.timestampx,'yyyyMMddHHmmss')) as actvty_tmstmp    
 ,dat.accountkey  as acct_id  
 ,dat.elapseduration as actvty_drtn
 ,'Second' as actvty_drtn_uom_cd
 ,1 as actvty_typ_cd
 ,'Rated Usage' as actvty_typ_dsc
 ,'DATA' as usg_typ_cd     
 ,substr(trim(dat.callingcellid),6,5) as cllng_lac
 ,substr(trim(dat.callingcellid),11,5) as cllng_ci
 ,dat.resultcode as call_cmpltn_typ_cd  
 ,dat.paytype as chrgd_subs_typ
 ,dat.roamstate as rmng_typ_cd  
 ,case dat.roamstate
 when '0' then 'No roaming'
 when '1' then 'Roaming within charging area'
 when '2' then 'Roaming out of charging area'
 when '3' then 'International Roaming'
 when '4' then \"Other subscriber roaming on DTAC's network\"
 when '5' then 'DTAC subscriber roaming on another network'
 else 'NA'
 end as wrls_rmr_typ_dsc      
 ,dat.callingpartynumber as orgntng_nm
 ,dat.callingcellid as orgntng_cellid
 ,dat.callingpartyimsi as orgntng_imsi_nm
 ,case 
 when dat.chargingpartynumber = dat.callingpartynumber then dat.imei 
 end as orgntng_imei_nm
 ,case
  when dat.callinghomecountrycode = 1 and dat.callinghomeareanumber = 999 then 'PRM1USA'
  when upper(NETWORKCODE_CALLING_H.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLING_H.COUNTRY_NAME)
  when dat.callinghomecountrycode = 1 then 'PRM1USA'
  when dat.callinghomecountrycode = 7 and dat.callinghomeareanumber = 999 then 'PRM7RUSSIA'
  when upper(NETWORKCODE_CALLING_H.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLING_H.COUNTRY_NAME)
  when dat.callinghomecountrycode = 7 then 'PRM7RUSSIA' else cast(dat.callinghomecountrycode as string)
 end as orgntng_hme_cntry_cd     
 ,coalesce(dat.callinghomenetworkcode,dat.callingroamnetworkcode) as orgntng_hme_ntwrk_oprtr_cd
 ,dat.callinghomenetworkcode as trmntng_hme_ntwrk_oprtr_cd
 ,from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp
 ,case 
 when dat.primaryoffercode is not null then dat.primaryoffercode
 else concat('02',pcn.pack_code) 
 end as prmry_offr_id 
 , case when split(replace(dat.chargetariffinfo,';',','),',')[2]  is null
     then     
		case when cast(SUBSTRING(split(dat.offercodelist,'_')[0],-8,1)as int)<>1 
			then concat(split(dat.offercodelist,'_')[1],SUBSTRING(split(dat.offercodelist,'_')[0],-8))
		end 
	else case when cast(substring(split(replace(dat.chargetariffinfo,';',','),',')[2],1,1)as int)<>1
			then concat(split(split(replace(dat.chargetariffinfo,';',','),',')[2],'_')[1],split(split(replace(dat.chargetariffinfo,';',','),',')[2],'_')[0])
 		end 
	end as spplmntry_offr_id		  
 ,dat.onlinetype as rtng_md_ind     
 ,cast(dat.accountid as bigint) as chrgd_account_id 
 ,dat.billcycleid as bll_cycl_id      
 ,dat.callingroamnetworkcode as orgntng_roam_ntwrk_oprtr_cd
 ,case
 when dat.callingroamcountrycode = 1 and dat.callingroamareanumber = 999 then 'PRM1USA'
 when upper(NETWORKCODE_CALLING_R.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLING_R.COUNTRY_NAME)
 when dat.callingroamcountrycode = 1 then 'PRM1USA'
 when dat.callingroamcountrycode = 7 and dat.callingroamareanumber = 999 then 'PRM7RUSSIA'
 when upper(NETWORKCODE_CALLING_R.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLING_R.COUNTRY_NAME)
 when dat.callingroamcountrycode = 7 then 'PRM7RUSSIA' else cast(dat.callingroamcountrycode as string)
 end as orgntng_roam_cntry_cd    
 ,cast((dat.discountamount/10000) as decimal(18,6)) as dscnt_amt
 ,dat.prepaidbalance as prmry_sbscrbr_blnc 
 ,dat.secondprepaidaccountbalance as scndry_sbscrbr_blnc 
 ,dat.secondchargingpartypaytype as scndry_subs_typ
 ,dat.secondchargingpartybillcycleid as scndry_subs_bll_cycl_id
 ,dat.secondaccountkey as scndry_acct_id
 ,dat.homezoneid as prcng_zn_id
 ,cast(case dat.datachargingtype
  when '0' then dat.chargeduration
  when '1' then dat.totalchargeflux
 end as bigint) as chrg_drtn  
 ,case dat.datachargingtype
  when '0' then 'Second' 
  when '1' then 'Byte'	   
 end as chrg_dur_uom_cd  
 ,dat.totalchargeflux as chrg_qty 
 ,'Byte' as chrg_qty_uom_cd
 ,dat.chargefromprepaid as prmry_acct_prepd_chrg 
 ,dat.chargefrompostpaid as prmry_acct_pstpd_chrg 
 ,dat.chargeoffluxaccounts as prmry_acct_qty_chrg 
 ,dat.chargeofdurationaccounts as prmry_acct_drtn_chrg 
 ,dat.chargeoffundaccounts  as prmry_acct_mntry_chrg 
 ,dat.chargefromsecondprepaidaccount  as scndry_acct_prepd_chrg 
 ,dat.chargeoffluxsecondaccounts  as scndry_acct_qty_chrg 
 ,dat.chargeofdurationsecondaccounts  as scndry_acct_drtn_chrg 
 ,dat.chargeoffundsecondaccounts as scndry_acct_mntry_chrg 
 ,dat.callingroamareanumber as orgntng_roam_area_cd
 ,split(replace(dat.chargetariffinfo,';',','),',')[5] as prmry_sub_acct_id    
 ,dat.usageservicetype as usg_srvc_typ_cd 
 ,cast((
  case when dat.accounttype1  in (2000, 2200)  then  (cast(dat.chargeamount1 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype2  in (2000, 2200)  then  (cast(dat.chargeamount2 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype3  in (2000, 2200)  then  (cast(dat.chargeamount3 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype4  in (2000, 2200)  then  (cast(dat.chargeamount4 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype5  in (2000, 2200)  then  (cast(dat.chargeamount5 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype6  in (2000, 2200)  then  (cast(dat.chargeamount6 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype7  in (2000, 2200)  then  (cast(dat.chargeamount7 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype8  in (2000, 2200)  then  (cast(dat.chargeamount8 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype9  in (2000, 2200)  then  (cast(dat.chargeamount9 as decimal(30,5))/10000.0000)  else 0 end +
  case when dat.accounttype10 in (2000, 2200)  then  (cast(dat.chargeamount10 as decimal(30,5))/10000.0000) else 0 end
 ) as decimal(30,5)) as rvnue_amt
 ,dat.totalflux as ttal_traffc 
 ,'Byte' as ttal_traffc_uom_cd
 ,dat.apn as apn
 ,dat.ggsn_ip_addr
 ,dat.chargingid as gprs_chrg_id
 ,dat.ratinggroup as contnt_app_cd 
 ,dat.x3gpprattype as rat_typ_cd
 ,case dat.x3gpprattype
  when 0 then 'UNKNOWN'
  when 1 then '3G Traffic'
  when 2 then '2G Traffic'
  when 3 then '3G Traffic'
  when 4 then '3G Traffic'
  when 5 then '3G Traffic'
  when 6 then '4G Traffic'
  else 'NA'
  end as rat_typ_dsc   
 ,dat.comp_cd as src_systm_cd
 ,dat.process_name as process_name
 ,dat.file_date as fle_dt
  ,case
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
	end as SUB_ACCT_CHRG_UOM_CD,
defnd_val_id,
 case
 when cat.measureid = 101 then (cast(dat.chargeamt as decimal(38,6))/10000) 
 else cast(dat.chargeamt as decimal(38,6)) 
 end as sub_acct_chrg_amt ,
case dat.datachargingtype
 when '0' then 'Second' 
 when '1' then 'Byte'	   
 end as defnd_val_chrg_dur_uom_cd,
 defnd_val_chrg_dur_meas
from DWO_CBS_CDR_DATA dat
left outer join (select pack_code, max(effc_date), max(expr_date) from ${DB_BASE}.dim_ccb_cs_pkpl_pcn where pack_code is not null group by pack_code) pcn 
on dat.primaryofferid = pcn.pack_code
LEFT OUTER JOIN 
(
	SELECT DISTINCT 
		UPPER(TRIM(SPLIT(NAME_LANG1,',')[-1])) AS COUNTRY_NAME,
		NETWORKCODE
	FROM ${DB_BASE}.DIM_CBS_TB_NETWORKCDDEF
)NETWORKCODE_CALLING_H
ON NETWORKCODE_CALLING_H.NETWORKCODE =dat.CALLINGHOMENETWORKCODE AND dat.CALLINGHOMENETWORKCODE IS NOT NULL
LEFT OUTER JOIN 
(
	SELECT DISTINCT 
		UPPER(TRIM(SPLIT(NAME_LANG1,',')[-1])) AS COUNTRY_NAME,
		NETWORKCODE
	FROM ${DB_BASE}.DIM_CBS_TB_NETWORKCDDEF
)NETWORKCODE_CALLING_R
ON NETWORKCODE_CALLING_R.NETWORKCODE =dat.CALLINGROAMNETWORKCODE AND dat.CALLINGROAMNETWORKCODE IS NOT NULL
    left outer join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date  from ${DB_BASE}.dwl_primary_msisdn_lkp) lkp 
on lkp.msisdn_encr = dat.chargingpartynumber 
and from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
left outer join (select distinct 0 as feeid , BALANCE_TYPE_ID as accounttype,101 as measureid 
                 from ${DB_BASE}.DIM_PHX_CBS_CM_BALANCE_TYPE
                 where file_date = '${DATE_DATE}'
                 union all
                 select distinct 0 as feeid , FREE_UNIT_TYPE_ID as accounttype,MEASUREMENT_UNIT_ID as measureid 
                 from ${DB_BASE}.DIM_PHX_CBS_PE_FREE_UNIT_TYPE
                 where file_date = '${DATE_DATE}') cat
on dat.defnd_val_id = cat.accounttype 
''').registerTempTable('DWB_NTWRK_DTA_USG')

spark.sql('''
SELECT 
	USG_SRVC_PROD_ID,
	CALL_NATION,
	USG_SRVC_PROD_NM,
	CALL_TYPE_CAT,
	CALL_TYPE_GRP,
	CALL_TYPE_SUB_GRP,
	DATA_CHRG_METH,
    DATA_CONNECTIVITY
From ${DB_BASE}.DWR_DIM_USG_SVC_TYPE
''').registerTempTable('DWR_DIM_USG_SVC_TYPE_DTA_PRE')

spark.sql('''
SELECT CAST(COUNTRYCODE AS INT) AS COUNTRYCODE,
        NAME_LANG1,
        NAME_LANG2,
        NAME_LANG3,
        cast(COUNTRYCODE as STRING) AS COUNTRYCODE_var
FROM ${DB_COMMON}.DIM_CBS_TB_COUNTRYDEF 
''').registerTempTable('DIM_COUNTRYDEF_TMP1_DTA_PRE')

spark.sql('''
 SELECT CAST(DEFND_VAL_SRC_CD_VAL AS STRING) AS DEFND_VAL_SRC_CD_VAL,
        DEFND_VAL_CLASS_TYPE_GRP_NM
FROM ${DB_AGG}.MAPP_POCKET
GROUP BY 1,2
''').registerTempTable('IUSAGE_DATA_USG_TMP3_PRE')


spark.sql('''
INSERT INTO ${DB_COMMON}.USG_A_DATA_USAGE_DAILY_PRE 
SELECT  /*+ BROADCAST(B,C,D) */									
    RATED_TMSTMP AS NTWK_ACTY_START_DTTM,										
    CASE WHEN COALESCE(B.CALL_NATION,'N/A') = 'Roaming' Then 'IR'										
         Else 'Domestic'										
    End AS CALL_SRVC_TYPE_CD,										
    B.USG_SRVC_PROD_NM AS USG_SRVC_PROD_NM,										
    B.CALL_TYPE_CAT AS CALL_TYPE_CAT,										
    B.CALL_TYPE_GRP AS CALL_TYPE_GRP,										
    B.CALL_TYPE_SUB_GRP AS CALL_TYPE_SUB_GRP,										
    B.DATA_CHRG_METH AS DATA_CHRG_METH,										
    NTWRK_ACTY_RERATED_IND AS NTWRK_ACTY_RERATED_IND,										
    SBSCRPTN_ID AS CHRGD_SBSCRPN_ID,										
    CHRGD_MSISDN AS CHRGD_ACCS_METH_ID,										
    CLLNG_LAC AS CLLNG_LAC,										
    CLLNG_CI AS CLLNG_CI,										
    CHRGD_SUBS_TYP AS PRE_PST_NOW_PMT_CD,										
    RMNG_TYP_CD AS WRLS_RMR_TYPE_CD,										
    WRLS_RMR_TYP_DSC AS WRLS_RMR_TYPE_DSC,										
    ORGNTNG_NM AS ORIGNG_SRVC_NUM_VAL,										
    ORGNTNG_CELLID AS ORIGNG_CELL_SITE_ID,										
    ORGNTNG_IMSI_NM AS ORIGNG_IMSI_NUM,										
    ORGNTNG_IMEI_NM AS ORIGNG_IMEI_NUM,										
    ORGNTNG_HME_CNTRY_CD AS CALLD_FROM_HM_CNTRY_ID,										
    ORGNTNG_HME_NTWRK_OPRTR_CD AS ORIGNG_HM_NTWK_OPR_ID,										
    PRMRY_OFFR_ID AS PRIM_OFFER_ID,										
    SPPLMNTRY_OFFR_ID AS PRIM_PROD_ID,										
    RTNG_MD_IND AS RTNG_ONLINE_OFFLINE_IND,										
    CHRGD_ACCOUNT_ID AS CHRGD_ACCT_ID,										
    BLL_CYCL_ID AS BLL_CYCL_ID,										
    CAST('1' AS STRING) AS CHRG_PARTY_IND,										
    ORGNTNG_ROAM_NTWRK_OPRTR_CD AS ORIGNG_ROAMG_NTWK_OPR_ID,										
    COALESCE(C.COUNTRYCODE_var, 'N/A') AS RMNG_CNTRY_CD,										
    COALESCE(C.NAME_LANG1, 'N/A') AS RMNG_CNTRY_NM,										
    ORGNTNG_ROAM_CNTRY_CD AS CALLD_FROM_ROAMG_CNTRY_ID,										
    CAST(COALESCE(PRMRY_SBSCRBR_BLNC,0)/10000.00 AS DECIMAL(18,4))	AS PRMRY_SBSCRBR_BLNC,										
    CAST(COALESCE(SCNDRY_SBSCRBR_BLNC,0)/10000.00 AS DECIMAL(18,4))  AS SCNDRY_SBSCRBR_BLNC,										
    SCNDRY_SUBS_TYP AS SCNDRY_SUBS_TYP,										
    SCNDRY_SUBS_BLL_CYCL_ID AS SCNDRY_SUBS_BLL_CYCL_ID,										
    SCNDRY_ACCT_ID AS SCNDRY_ACCT_ID,										
    PRCNG_ZN_ID AS PRCNG_ZN_ID,										
    1 AS CALL_TYPE_CD,										
    APN AS APN_ID_VAL,										
    CONTNT_APP_CD AS CONTNT_APP_CD,										
    RAT_TYP_CD AS RAT_TYPE_CD,										
    RAT_TYP_DSC AS RAT_TYPE_DSC,										
    1 AS NCALL,										
    COALESCE(ACTVTY_DRTN,0)	 AS DUR_MEAS,										
    ACTVTY_DRTN_UOM_CD AS DUR_UOM_CD,										
    COALESCE(CHRG_DRTN,0) AS CHRG_DUR_MEAS,										
    CHRG_DUR_UOM_CD AS CHRG_DUR_UOM_CD,										
    SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501') AND SUB_ACCT_CHRG_UOM_CD <> 'Baht'  THEN 1 ELSE 0 END)  AS VAS_IND_POCK,	
    0.0	AS NTWK_ACTY_CHRG_DEBT_AMT,										
    SUM(CAST(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_MAIN ,
    SUM(CAST(CASE WHEN DEFND_VAL_ID = '2500' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_BONUS,   
    SUM(CAST(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_ALL_BONUS, 
    SUM(CAST(CASE WHEN DEFND_VAL_ID = '2501' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_BONUS_HAPPY,  
	SUM(CAST(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_OTHER	,
	SUM(CAST(CASE WHEN DEFND_VAL_ID = '2200' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_LOAN,   
	COALESCE(TTAL_TRAFFC,0)	AS TTL_DATA_VOL_NUM,										
    TTAL_TRAFFC_UOM_CD AS TTL_DATA_VOL_NUM_UOM_CD,										
    CAST(COALESCE(DSCNT_AMT,0)/10000.00 AS DECIMAL(18,4)) AS NTWK_ACTY_TTL_DISC_AMT,										
    CAST((COALESCE(PRMRY_ACCT_PREPD_CHRG,0) + COALESCE(PRMRY_ACCT_PSTPD_CHRG,0) )/10000.00 AS DECIMAL(18,4))	AS PRMRY_ACCT_TTL_CHRG_AMT,										
    CAST(COALESCE(PRMRY_ACCT_PREPD_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS PRMRY_ACCT_PREPD_CHRG_AMT,										
	CAST(COALESCE(PRMRY_ACCT_PSTPD_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS PRMRY_ACCT_PSTPD_CHRG_AMT,										
    COALESCE(PRMRY_ACCT_QTY_CHRG,0)	AS PRMRY_ACCT_FREE_CALL_QTY,										
    COALESCE(PRMRY_ACCT_DRTN_CHRG,0) AS PRMRY_ACCT_FREE_DUR_SEC,										
    CAST(COALESCE(PRMRY_ACCT_MNTRY_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS PRMRY_ACCT_FUND_CHRG_AMT,										
    CAST(COALESCE(SCNDRY_ACCT_PREPD_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_ACCT_PREPD_CHRG_AMT,										
    COALESCE(SCNDRY_ACCT_QTY_CHRG,0) AS SCNDRY_ACCT_FREE_CALL_QTY,										
	COALESCE(SCNDRY_ACCT_DRTN_CHRG,0) AS SCNDRY_ACCT_FREE_DUR_SEC,										
    CAST(COALESCE(SCNDRY_ACCT_MNTRY_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_ACCT_FUND_CHRG_AMT,										
    PRMRY_SUB_ACCT_ID AS PRIM_DEFND_VAL_ID,										
    CAST(USG_SRVC_TYP_CD AS INT) AS USG_SRVC_PROD_ID,										
    COALESCE(RVNUE_AMT,0) AS NTWK_ACTY_CHRG_AMT,										
    SRC_SYSTM_CD AS COMP_CD,										
    FLE_DT AS FILE_DT,										
	SUM(CAST(CASE WHEN DEFND_VAL_ID NOT IN ('2000','2200','2500','2501','3000') And DEFND_VAL_CHRG_DUR_UOM_CD = 'Byte' THEN COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0) ELSE 0 END AS DECIMAL(38,6))) AS CHRG_BYTE_OTHER,
	SUM(CAST(CASE WHEN DEFND_VAL_CHRG_DUR_UOM_CD = 'Byte' THEN COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0) ELSE 0 END AS DECIMAL(38,6))) AS CHRG_BYTE,
	SUM(CAST(CASE WHEN DEFND_VAL_ID NOT IN ('2000','2200','2500','2501','3000') And DEFND_VAL_CHRG_DUR_UOM_CD = 'Second' THEN COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0)  ELSE 0 END AS DECIMAL(38,6))) AS CHRG_TIME_OTHER,
	SUM(CAST(CASE WHEN DEFND_VAL_CHRG_DUR_UOM_CD = 'Second' THEN COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0) ELSE 0 END AS DECIMAL(38,6))) AS CHRG_TIME ,
    CAST(NULL AS STRING) AS TRMNG_ACCS_METH_ID,										
    'DATA' AS USG_TYPE_CD,										
    NTWRK_ACTVTY_ID ,										
    B.CALL_NATION AS CALL_NATION,										
    B.DATA_CONNECTIVITY AS DATA_CONNECTIVITY,										
    ACTVTY_TMSTMP,										
    ${EXECUTION_ID} AS EXECUTION_ID,										
    PROCESS_NAME  ,										
    HR_KEY AS HR,										
    GPRS_CHRG_ID,										
    GGSN_IP_ADDR,										
    CAST(NULL AS BIGINT)                      AS NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT,									
    ntwrk_acty_sub_seq_ref_nm,										
    '${DATE_DATE}' AS DATA_DT,
    ${ROUND} AS ROUND_ID								
FROM DWB_NTWRK_DTA_USG  AS A
LEFT JOIN DWR_DIM_USG_SVC_TYPE_DTA_PRE AS B
   ON  A.USG_SRVC_TYP_CD = B.USG_SRVC_PROD_ID
   AND A.USG_SRVC_TYP_CD IS NOT NULL
LEFT JOIN DIM_COUNTRYDEF_TMP1_DTA_PRE AS C
  ON  A.ORGNTNG_ROAM_CNTRY_CD = C.COUNTRYCODE_VAR
  AND A.ORGNTNG_ROAM_CNTRY_CD IS NOT NULL
LEFT JOIN IUSAGE_DATA_USG_TMP3_PRE AS D
  ON  A.DEFND_VAL_ID = D.DEFND_VAL_SRC_CD_VAL
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,49,
        56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,78,79,80,81,82,83,84,85,86,87,88,89,90
''')







