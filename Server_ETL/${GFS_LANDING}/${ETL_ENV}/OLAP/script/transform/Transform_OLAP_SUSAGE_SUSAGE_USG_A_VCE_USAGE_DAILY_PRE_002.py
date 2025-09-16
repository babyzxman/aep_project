#######################################################################
#  Script               :  Transform_OLAP_SUSAGE_SUSAGE_USG_A_VCE_USAGE_DAILY_PRE_002.py
#  Project              :  DTAC - AEP
#  Process name    	    :  IUSAGE_USG_A_VCE_USAGE_DAILY_PRE.sql 
#  Team                 :  BI
#  Developer        	:  Owat
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPHTC.USG_A_VCE_USAGE_DAILY_PRE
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
#  1.0      Owat                     2021-07-01              Initial Version
#  1.1      Varaporn L.              2025-04-03              Revised source table to be dwo_phx_cbs_cdr_voice
#  1.2      Phonphailin N.           2025-08-13              Change INSERT OVERWRITE to INSERT INTO
#  ---------------------------------------------------------------------
########################################################################*/
from pyspark.context import SparkContext
from pyspark.sql.types import DoubleType,StructType,StructField, StringType, LongType
from pyspark.sql.functions import *
from pyspark.sql import *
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

df_voice = spark.sql('''
select 
chargetariffinfo
,CDR_ID                         as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as subsequence
,SRC_CDR_NO                     as sourcesubsequence
,chargingpartynumber
,chargingtime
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
,date_format(CREATE_DATE,'yyyyMMddHHmmss')   as timestampx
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
,chargetariffinfo
,ONLINECHARGINGFLAG             as onlinetype
,callingroamcountrycode
,callingroamareanumber
,0                              as discountamount
,0                              as postpaidbalance
,cast(null as bigint)             as secondpostpaidaccountbalance
,cast(null as string)           as secondchargingpartypaytype
,cast(null as string)           as secondchargingpartybillcycleid
,cast(null as string)           as secondaccountkey
,homezoneid
,RATE_USAGE                     as chargeduration
,DEBIT_FROM_PREPAID             as chargefromprepaid
,DEBIT_FROM_POSTPAID            as chargefrompostpaid
,FREE_UNIT_AMOUNT_OF_DURATION   as chargeofdurationaccounts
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
,CALLEDHOMENETWORKCODE
,CALLEDROAMNETWORKCODE
,CALLEDPARTYNUMBER
,calltype
,ACTUAL_USAGE                   as callduration
,cast(null as bigint)             as chargebyroamingpartner
,serviceflow
,CAST(ONNETINDICATOR AS BIGINT) AS ONNETINDICATOR
,terminationreason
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
,callforwardindicator
,calledroamcountrycode
,calledroamareanumber
,accessprefix
,originalcalledparty
,file_date
from ${DB_ODS}.dwo_phx_cbs_cdr_voice
where file_date_p =  '${DATE_DATE}'
and result_code=0
and PAYTYPE = '0'
and (CHG_BALANCE_01 <> 0 or CHG_BALANCE_02 <> 0 or CHG_BALANCE_03 <> 0 or CHG_BALANCE_04 <> 0  or CHG_BALANCE_05 <> 0 
or CHG_BALANCE_06 <> 0  or CHG_BALANCE_07 <> 0  or CHG_BALANCE_08 <> 0 or CHG_BALANCE_09 <> 0  or CHG_BALANCE_10 <> 0 )
''')


dfSchema = StructType([
StructField('row_num', StringType() , True ),
StructField('offerid', StringType() , True ),
StructField('offercode_1', StringType() , True ),
StructField('offercode_2', StringType() , True ),
StructField('offerorderintegrationkey', StringType() , True ),
StructField('servicetype', StringType() , True ),
StructField('defnd_val_id', StringType() , True ),
StructField('acctrelateoffercode', StringType() , True ),
StructField('defnd_val_chrg_dur_meas', StringType() , True ),
StructField('unittype', StringType() , True ),
StructField('chargeamt', StringType() , True ),
StructField('anynetflag', StringType() , True ),
StructField('offerorderintegrationcode', StringType() , True ),
StructField('serialno', LongType() , True ),
StructField('sourceserialno', LongType() , True ),
StructField('subsequence', LongType() , True ),
StructField('sourcesubsequence', LongType() , True ),
StructField('chargingpartynumber', StringType() , True ),
StructField('chargingtime', StringType() , True ),
StructField('offercodelist', StringType() , True ),
StructField('primaryoffercode', StringType() , True ),
StructField('primaryofferid', StringType() , True ),
StructField('usageservicetype', StringType() , True ),
StructField('accountid', StringType() , True ),
StructField('sbscrpn_id', LongType() , True ),
StructField('paytype', StringType() , True ),
StructField('billcycleid', StringType() , True ),
StructField('accounttype1', LongType() , True ),
StructField('accounttype2', LongType() , True ),
StructField('accounttype3', LongType() , True ),
StructField('accounttype4', LongType() , True ),
StructField('accounttype5', LongType() , True ),
StructField('accounttype6', LongType() , True ),
StructField('accounttype7', LongType() , True ),
StructField('accounttype8', LongType() , True ),
StructField('accounttype9', LongType() , True ),
StructField('accounttype10', LongType() , True ),
StructField('timestampx', StringType() , True ),
StructField('process_name', StringType() , True ),
StructField('callinghomenetworkcode', LongType() , True ),
StructField('callingroamnetworkcode', LongType() , True ),
StructField('accountkey', LongType() , True ),
StructField('callingcellid', StringType() , True ),
StructField('resultcode', LongType() , True ),
StructField('roamstate', StringType() , True ),
StructField('callingpartynumber', StringType() , True ),
StructField('callingpartyimsi', StringType() , True ),
StructField('imei', StringType() , True ),
StructField('callinghomecountrycode', LongType() , True ),
StructField('callinghomeareanumber', LongType() , True ),
StructField('chargetariffinfo', StringType() , True ),
StructField('onlinetype', StringType() , True ),
StructField('callingroamcountrycode', LongType() , True ),
StructField('callingroamareanumber', LongType() , True ),
StructField('discountamount', LongType() , True ),
StructField('postpaidbalance', LongType() , True ),
StructField('secondpostpaidaccountbalance', LongType() , True ),
StructField('secondchargingpartypaytype', StringType() , True ),
StructField('secondchargingpartybillcycleid', StringType() , True ),
StructField('secondaccountkey', StringType() , True ),
StructField('homezoneid', StringType() , True ),
StructField('chargeduration', LongType() , True ),
StructField('chargefromprepaid', LongType() , True ),
StructField('chargefrompostpaid', LongType() , True ),
StructField('chargeofdurationaccounts', LongType() , True ),
StructField('chargeoffundaccounts', LongType() , True ),
StructField('chargefromsecondprepaidaccount', LongType() , True ),
StructField('chargeofdurationsecondaccounts', LongType() , True ),
StructField('chargeoffundsecondaccounts', LongType() , True ),
StructField('chargeamount1', LongType() , True ),
StructField('chargeamount2', LongType() , True ),
StructField('chargeamount3', LongType() , True ),
StructField('chargeamount4', LongType() , True ),
StructField('chargeamount5', LongType() , True ),
StructField('chargeamount6', LongType() , True ),
StructField('chargeamount7', LongType() , True ),
StructField('chargeamount8', LongType() , True ),
StructField('chargeamount9', LongType() , True ),
StructField('chargeamount10', LongType() , True ),
StructField('comp_cd', StringType() , True ),
StructField('CALLEDHOMENETWORKCODE', LongType() , True ),
StructField('CALLEDROAMNETWORKCODE', LongType() , True ),
StructField('CALLEDPARTYNUMBER', StringType() , True ),
StructField('calltype', StringType() , True ),
StructField('callduration', LongType() , True ),
StructField('chargebyroamingpartner', LongType() , True ),
StructField('serviceflow', StringType() , True ),
StructField('ONNETINDICATOR', LongType() , True ),
StructField('terminationreason', LongType() , True ),
StructField('CALLEDCELLID', StringType() , True ),
StructField('calledpartyimsi', StringType() , True ),
StructField('CALLEDHOMECOUNTRYCODE', LongType() , True ),
StructField('CALLEDHOMEAREANUMBER', LongType() , True ),
StructField('chargepartyindicator', StringType() , True ),
StructField('prepaidbalance', LongType() , True ),
StructField('secondprepaidaccountbalance', LongType() , True ),
StructField('chargeofitemsaccounts', LongType() , True ),
StructField('chargefromsecondpostpaidaccoun', LongType() , True ),
StructField('chargeofitemssecondaccounts', LongType() , True ),
StructField('callforwardindicator', StringType() , True ),
StructField('calledroamcountrycode', LongType() , True ),
StructField('calledroamareanumber', LongType() , True ),
StructField('accessprefix', StringType() , True ),
StructField('originalcalledparty', StringType() , True ),
StructField('file_date', StringType() , True )
])


rdd_voice = df_voice.rdd.flatMap(lambda x: [(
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
x['callingcellid'],
x['resultcode'],
x['roamstate'],
x['callingpartynumber'],
x['callingpartyimsi'],
str(x['imei']),
x['callinghomecountrycode'],
x['callinghomeareanumber'],
x['chargetariffinfo'],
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
x['chargeduration'],
x['chargefromprepaid'],
x['chargefrompostpaid'],
x['chargeofdurationaccounts'],
x['chargeoffundaccounts'],
x['chargefromsecondprepaidaccount'],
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
x['comp_cd'],
x['CALLEDHOMENETWORKCODE'],
x['CALLEDROAMNETWORKCODE'],
x['CALLEDPARTYNUMBER'],
x['calltype'],
x['callduration'],
x['chargebyroamingpartner'],
x['serviceflow'],
x['ONNETINDICATOR'],
x['terminationreason'],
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
x['callforwardindicator'],
x['calledroamcountrycode'],
x['calledroamareanumber'],
str(x['accessprefix']),
x['originalcalledparty'],
x['file_date']\
) for w in split_tariff(x['chargetariffinfo'])])\
.map(lambda x: (x[0].split(','),x[1],x[2],x[3],x[4],x[5],x[6],x[7],x[8],x[9],x[10],
x[11],x[12],x[13],x[14],x[15],x[16],x[17],x[18],x[19],x[20],
x[21],x[22],x[23],x[24],x[25],x[26],x[27],x[28],x[29],x[30],
x[31],x[32],x[33],x[34],x[35],x[36],x[37],x[38],x[39],x[40],
x[41],x[42],x[43],x[44],x[45],x[46],x[47],x[48],x[49],x[50],
x[51],x[52],x[53],x[54],x[55],x[56],x[57],x[58],x[59],x[60],
x[61],x[62],x[63],x[64],x[65],x[66],x[67],x[68],x[69],x[70],
x[71],x[72],x[73],x[74],x[75],x[76],x[77],x[78],x[79],x[80],
x[81],x[82],x[83],x[84],x[85],x[86],x[87],x[88],x[89],x[90],
x[91],x[92]))\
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
x[71],x[72],x[73],x[74],x[75],x[76],x[77],x[78],x[79],x[80],
x[81],x[82],x[83],x[84],x[85],x[86],x[87],x[88],x[89],x[90],
x[91],x[92]\
))


spark.createDataFrame(rdd_voice, schema = dfSchema).replace('None',None).registerTempTable('DWO_PHX_CBS_CDR_REC')


spark.sql('''
select         
     concat(
    cast(((11 *1000000000000000000000000000000000000) + (ccr.serialno *10000000000000000000) +  (ccr.subsequence *10000000000000)) as string),
  ccr.chargingpartynumber)
              as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int) as HR_KEY,
  cast(substr(ccr.chargingtime,7,2) as int) as DY_KEY,
  cast(substr(ccr.chargingtime,1,4) as int) as year_key,             
  ccr.serialno            as NTWRK_ACTY_SRL_REF_NM,
  ccr.subsequence         as NTWRK_ACTY_SUB_SEQ_REF_NM,   
  case when ccr.SOURCESERIALNO IS NOT NULL AND ccr.SOURCESERIALNO !=0 then 1 
    else 0
  end             as ntwk_acty_rerated_ind,
  case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id
	else ccr.sbscrpn_id          
  end 				   as sbscrptn_id,
  ccr.calltype         as CVRG_AREA_TYP_CD,
  case  when ccr.calltype = '0' then 'Local call'
    when ccr.calltype = '1' then 'Toll call within charging area'
    when ccr.calltype = '2' then 'Toll call between charging area'
    when ccr.calltype = '3' then 'International call'
    when ccr.calltype = '4' then 'Toll call between neighboring areas'
    when ccr.calltype = '5' then 'Toll call between non-neighboring areas'
   else null
  end            as CVRG_AREA_TYP_DSC,
  ccr.chargingpartynumber       as chrgd_msisdn, 
  from_unixtime(unix_timestamp(ccr.timestampx,'yyyyMMddHHmmss'))        as actvty_tmstmp,
  ccr.accountkey         as ACCT_ID,
  ccr.callduration        as actvty_drtn,
  'Second'          as actvty_drtn_uom_cd,
  1             as actvty_typ_cd,
  'Rated Usage'         as ACTVTY_TYP_DSC,
  ccr.chargebyroamingpartner      as ntwk_acty_roamg_prtnr_chrg_amt,
  'VOICE'            as usg_typ_cd,
  ccr.serviceflow         as call_drctn_typ_cd,
  case  
   when  ccr.serviceflow = '1'   then  'MO'
   when  ccr.serviceflow = '2'  then 'MT'
   when  ccr.serviceflow = '3'   then 'MF flow'
   when  ccr.serviceflow = '4' then 'Read Reply'
   when  ccr.serviceflow = '5'   then 'Delivery Report'
   else 'NA'
  end            as CALL_DRCTN_TYP_DSC,
  case when shrt.OPERATORCODE = '1303' THEN '0'
	else cast(ccr.ONNETINDICATOR as string)
 end as USG_SB_TYP_CD,        
CASE WHEN shrt.OPERATORCODE = '1303' THEN 'Onnet'
	ELSE CASE WHEN ccr.ONNETINDICATOR = 0 THEN 'Onnet'
              WHEN ccr.ONNETINDICATOR = 1 THEN 'Offnet'
			  ELSE 'NA' 
		END		  
END AS usg_sb_typ_dsc,
  substr(trim(ccr.callingcellid),6,5)    as CLLNG_LAC,
  substr(trim(ccr.callingcellid),11,5)   as CLLNG_CI,
  ccr.resultcode         as call_cmpltn_typ_cd,
  ccr.paytype          as chrgd_subs_typ,
  ccr.roamstate         as rmng_typ_cd,
  case 
   when ccr.roamstate='0' then 'No roaming'
   when ccr.roamstate='1' then 'Roaming within charging area'
   when ccr.roamstate='2' then 'Roaming out of charging area'
   when ccr.roamstate='3' then 'International roaming'
  when ccr.roamstate='4'  then \"Other subscriber roaming on DTAC's network\"
   when ccr.roamstate='5' then 'DTAC subscriber roaming on another network'
   else 'NA'
  end            as WRLS_RMR_TYP_DSC,
  ccr.terminationreason       as trmntn_rsn_cd,
  ccr.callingpartynumber as orgntng_nm,
  ccr.callingcellid        as orgntng_cellid,
  ccr.CALLEDCELLID         as trmntng_cellid,
  ccr.calledpartynumber as trmntng_nm,
  ccr.callingpartyimsi       as orgntng_imsi_nm,
  ccr.calledpartyimsi       as trmntng_imsi_nm,
  case 
   when trim(ccr.chargingpartynumber)= ccr.CALLINGPARTYNUMBER then ccr.imei
   end            as orgntng_imei_nm,
  case 
   when trim(ccr.chargingpartynumber)= ccr.CALLEDPARTYNUMBER then ccr.imei
   end            as trmntng_imei_nm,
  case 
   when ccr.callinghomecountrycode = 1 and ccr.callinghomeareanumber = 999 then 'PRM1USA'
   when upper (NETWORKCODE_CALLING_H.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLING_H.COUNTRY_NAME)
   when ccr.callinghomecountrycode = 1 then 'PRM1USA'
   when ccr.callinghomecountrycode = 7 and ccr.callinghomeareanumber = 999 then 'PRM7RUSSIA'
   when upper(NETWORKCODE_CALLING_H.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLING_H.COUNTRY_NAME)
   when ccr.callinghomecountrycode = 7 then 'PRM7RUSSIA' 
   else cast(ccr.callinghomecountrycode as string)
  END             as orgntng_hme_cntry_cd,
  case 
   when ccr.CALLEDHOMECOUNTRYCODE = 1 and ccr.CALLEDHOMEAREANUMBER = 999 then 'PRM1USA'
   when upper (NETWORKCODE_CALLED_H.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLED_H.COUNTRY_NAME)
   when ccr.CALLEDHOMECOUNTRYCODE = 1 then 'PRM1USA'
   when ccr.CALLEDHOMECOUNTRYCODE = 7 and ccr.CALLEDHOMEAREANUMBER = 999 then 'PRM7RUSSIA'
   when upper(NETWORKCODE_CALLED_H.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLED_H.COUNTRY_NAME)
   when ccr.CALLEDHOMECOUNTRYCODE = 7 then 'PRM7RUSSIA' 
  else cast(ccr.CALLEDHOMECOUNTRYCODE as string)
  end                as trmntng_hme_cntry_cd,
  ccr.callinghomenetworkcode       as orgntng_hme_ntwrk_oprtr_cd,
case when  shrt.USAGESERVICETYPE = '1133'  THEN 1300
when  shrt.USAGESERVICETYPE = '1112' THEN 1302
when  shrt.USAGESERVICETYPE = '1134'  THEN 1301
else 
COALESCE(cast(shrt.OPERATORCODE as smallint), ccr.CALLEDHOMENETWORKCODE)
end as trmntng_hme_ntwrk_oprtr_cd,
  from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss'))         
               as rated_tmstmp,
case  when ccr.primaryoffercode is not null then ccr.primaryoffercode
 else concat('02',pcn.pack_code) 
 end as prmry_offr_id  ,        
case when cast(substring(ccr.offercode_1,1,1) as int)<>1
     then concat(split(ccr.offercode_1,'_')[1],split(ccr.offercode_1,'_')[0])
     else case when cast(substring(split(ccr.offercodelist,'_')[0],-8,1) as int)<>1
               then concat(split(ccr.offercodelist,'_')[1], substring(split(ccr.offercodelist,'_')[0],-8))
          end
end as spplmntry_offr_id,             
  ccr.onlinetype          as rtng_md_ind,
  cast(ccr.accountid as bigint)          as chrgd_account_id,
  ccr.billcycleid          as BLL_CYCL_ID,
  ccr.chargepartyindicator       as chrg_typ_cd,
  ccr.sbscrpn_id          as subscriberid_src,
  ccr.callingroamnetworkcode       as orgntng_roam_ntwrk_oprtr_cd,
      case 
   when ccr.CALLINGROAMCOUNTRYCODE = 1 and ccr.CALLINGROAMAREANUMBER = 999 then 'PRM1USA'
   when upper (NETWORKCODE_CALLING_R.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLING_R.COUNTRY_NAME)
   when ccr.CALLINGROAMCOUNTRYCODE = 1 then 'PRM1USA'
   when ccr.CALLINGROAMCOUNTRYCODE = 7 and ccr.CALLINGROAMAREANUMBER = 999 then 'PRM7RUSSIA'
   when upper(NETWORKCODE_CALLING_R.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLING_R.COUNTRY_NAME)
   when ccr.CALLINGROAMCOUNTRYCODE = 7 then 'PRM7RUSSIA' 
   else cast(ccr.CALLINGROAMCOUNTRYCODE as string)
  end            as orgntng_roam_cntry_cd,
  cast((ccr.discountamount/10000)   as decimal(18,6))    as dscnt_amt,
  case 
   when ccr.paytype= '0' then ccr.prepaidbalance
   when ccr.paytype= '1' then ccr.postpaidbalance
        else -99
  end             as prmry_sbscrbr_blnc,
    case 
   when ccr.secondchargingpartypaytype= '0' then ccr.secondprepaidaccountbalance
   when ccr.secondchargingpartypaytype= '1' then ccr.secondpostpaidaccountbalance
        else -99
  end             as scndry_sbscrbr_blnc,
  ccr.secondchargingpartypaytype      as SCNDRY_SUBS_TYP,
  ccr.secondchargingpartybillcycleid      as SCNDRY_SUBS_BLL_CYCL_ID,
  ccr.secondaccountkey         as SCNDRY_ACCT_ID,
  ccr.homezoneid           as prcng_zn_id,
  ccr.chargeduration         as chrg_drtn,
  'Second'           as chrg_dur_uom_cd,
  ccr.chargeduration         as chrg_qty,
  'Second'           as chrg_qty_uom_cd,
  ccr.chargefromprepaid        as prmry_acct_prepd_chrg,
  ccr.chargefrompostpaid        as prmry_acct_pstpd_chrg,
  ccr.chargeofitemsaccounts       as prmry_acct_qty_chrg,
  ccr.chargeofdurationaccounts      as prmry_acct_drtn_chrg,
  ccr.chargeoffundaccounts       as prmry_acct_mntry_chrg,
  ccr.chargefromsecondpostpaidaccoun     as scndry_acct_prepd_chrg,
  ccr.chargeofitemssecondaccounts      as scndry_acct_qty_chrg,
  ccr.chargeofdurationsecondaccounts     as scndry_acct_drtn_chrg,
  ccr.chargeoffundsecondaccounts      as scndry_acct_mntry_chrg,
  ccr.callforwardindicator       as call_frwd_ind,
  case 
   when ccr.calledroamcountrycode  = 1 and ccr.calledroamareanumber = 999 then 'PRM1USA'
   when upper (NETWORKCODE_CALLED_R.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLED_R.COUNTRY_NAME)
   when ccr.calledroamcountrycode = 1 then 'PRM1USA'
   when ccr.calledroamcountrycode = 7 and ccr.calledroamareanumber = 999 then 'PRM7RUSSIA'
   when upper(NETWORKCODE_CALLED_R.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLED_R.COUNTRY_NAME)
   when ccr.calledroamcountrycode = 7 then 'PRM7RUSSIA' 
   else cast(ccr.calledroamcountrycode as string)
  end             as trmntng_roam_cntry_cd,
  ccr.calledroamnetworkcode       as trmntng_roam_ntwrk_oprtr_cd,
  ccr.callingroamareanumber       as orgntng_roam_area_cd,
  ccr.calledroamareanumber       as trmntng_roam_area_cd,
  spcl.CALLPARTYNUMBER            as spcl_nmbr,
  split(replace(ccr.chargetariffinfo,';',','),',')[3] as prmry_sub_acct_id,
  ccr.usageservicetype        as usg_srvc_typ_cd,
  ccr.accessprefix         as DIALD_SRVC_PREFX_NM_VAL,
  ccr.originalcalledparty        as dialld_nm,
   cast(( case when ccr.accounttype1  in (2000, 2200)  then  (ccr.chargeamount1/10000.0000) else 0 end +
    case when ccr.accounttype2  in (2000, 2200)  then  (ccr.chargeamount2/10000.0000) else 0 end +
    case when ccr.accounttype3  in (2000, 2200)  then  (ccr.chargeamount3/10000.0000) else 0 end +
    case when ccr.accounttype4  in (2000, 2200)  then  (ccr.chargeamount4/10000.0000) else 0 end +
    case when ccr.accounttype5  in (2000, 2200)  then  (ccr.chargeamount5/10000.0000) else 0 end +
    case when ccr.accounttype6  in (2000, 2200)  then  (ccr.chargeamount6/10000.0000) else 0 end +
    case when ccr.accounttype7  in (2000, 2200)  then  (ccr.chargeamount7/10000.0000) else 0 end +
    case when ccr.accounttype8  in (2000, 2200)  then  (ccr.chargeamount8/10000.0000) else 0 end +
    case when ccr.accounttype9  in (2000, 2200)  then  (ccr.chargeamount9/10000.0000) else 0 end +
    case when ccr.accounttype10 in (2000, 2200)  then  (ccr.chargeamount10/10000.0000) else 0 end)
       as decimal(18,6)  )       as rvnue_amt,      
  ccr.comp_cd           as src_systm_cd,
  ccr.process_name            as process_name,
  case when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 1  else 0 end              as NTWRK_ACTY_RERATED_IND,
 (CASE WHEN serviceflow = '2'      -- Incoming
  	    THEN   case 
                when ccr.calledroamcountrycode  = 1 and ccr.calledroamareanumber = 999 then 'PRM1USA'
                when upper (NETWORKCODE_CALLED_R.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLED_R.COUNTRY_NAME)
                when ccr.calledroamcountrycode = 1 then 'PRM1USA'
                when ccr.calledroamcountrycode = 7 and ccr.calledroamareanumber = 999 then 'PRM7RUSSIA'
                when upper(NETWORKCODE_CALLED_R.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLED_R.COUNTRY_NAME)
                when ccr.calledroamcountrycode = 7 then 'PRM7RUSSIA' 
                else coalesce(ccr.calledroamcountrycode,'-1') end
        ELSE 
                case 
                when ccr.CALLINGROAMCOUNTRYCODE = 1 and ccr.CALLINGROAMAREANUMBER = 999 then 'PRM1USA'
                when upper (NETWORKCODE_CALLING_R.COUNTRY_NAME) = 'CANADA' then concat('PRM1',NETWORKCODE_CALLING_R.COUNTRY_NAME)
                when ccr.CALLINGROAMCOUNTRYCODE = 1 then 'PRM1USA'
                when ccr.CALLINGROAMCOUNTRYCODE = 7 and ccr.CALLINGROAMAREANUMBER = 999 then 'PRM7RUSSIA'
                when upper(NETWORKCODE_CALLING_R.COUNTRY_NAME) = 'KAZAKHSTAN' then concat('PRM7',NETWORKCODE_CALLING_R.COUNTRY_NAME)
                when ccr.CALLINGROAMCOUNTRYCODE = 7 then 'PRM7RUSSIA' 
                else coalesce(ccr.CALLINGROAMCOUNTRYCODE , '-1')
                end   
     
         END)   AS DESC_CD,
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
 when cat.measureid = 101 then (cast(ccr.chargeamt as decimal(38,6))/10000) 
 else cast(ccr.chargeamt as decimal(38,6)) 
 end as sub_acct_chrg_amt ,
  defnd_val_chrg_dur_meas ,
 -- ccr.file_id            as FLE_ID,
 ccr.file_date          as FLE_DT

from DWO_PHX_CBS_CDR_REC ccr 
LEFT OUTER JOIN 
(
	SELECT DISTINCT 
		UPPER(TRIM(SPLIT(NAME_LANG1,',')[-1])) AS COUNTRY_NAME,
		NETWORKCODE
	FROM ${DB_BASE}.DIM_CBS_TB_NETWORKCDDEF
)NETWORKCODE_CALLING_H
ON NETWORKCODE_CALLING_H.NETWORKCODE =ccr.CALLINGHOMENETWORKCODE AND ccr.CALLINGHOMENETWORKCODE IS NOT NULL
LEFT OUTER JOIN 
(
	SELECT DISTINCT 
		UPPER(TRIM(SPLIT(NAME_LANG1,',')[-1])) AS COUNTRY_NAME,
		NETWORKCODE
	FROM ${DB_BASE}.DIM_CBS_TB_NETWORKCDDEF
)NETWORKCODE_CALLED_H
ON NETWORKCODE_CALLED_H.NETWORKCODE =ccr.CALLEDHOMENETWORKCODE AND ccr.CALLEDHOMENETWORKCODE IS NOT NULL
LEFT OUTER JOIN 
(
	SELECT DISTINCT 
		UPPER(TRIM(SPLIT(NAME_LANG1,',')[-1])) AS COUNTRY_NAME,
		NETWORKCODE
	FROM ${DB_BASE}.DIM_CBS_TB_NETWORKCDDEF
)NETWORKCODE_CALLING_R
ON NETWORKCODE_CALLING_R.NETWORKCODE =ccr.CALLINGROAMNETWORKCODE AND ccr.CALLINGROAMNETWORKCODE IS NOT NULL
LEFT OUTER JOIN 
(
	SELECT DISTINCT 
		UPPER(TRIM(SPLIT(NAME_LANG1,',')[-1])) AS COUNTRY_NAME,
		NETWORKCODE
	FROM  ${DB_BASE}.DIM_CBS_TB_NETWORKCDDEF
)NETWORKCODE_CALLED_R
ON NETWORKCODE_CALLED_R.NETWORKCODE =ccr.CALLEDROAMNETWORKCODE AND ccr.CALLEDROAMNETWORKCODE IS NOT NULL
left outer join (select pack_code ,max(effc_date),max(expr_date) from ${DB_BASE}.dim_ccb_cs_pkpl_pcn
WHERE pack_code is not NULL 
group by pack_code)pcn
on ccr.primaryofferid = pcn.pack_code 
left outer join (select distinct USAGESERVICETYPE,DIALDIGIT,OPERATORCODE from ${DB_BASE}.dim_def_cbs_mast_shortnum_optr)shrt 
on cast(ccr.USAGESERVICETYPE as string) = SHRT.USAGESERVICETYPE
and cast(ccr.CALLEDPARTYNUMBER as string)= SHRT.DIALDIGIT
left outer join ( select distinct callpartynumber66,CALLPARTYNUMBER from ${DB_BASE}.dim_prm_servicelv_specialnumber where file_date = (select max(file_date) from ${DB_BASE}.dim_prm_servicelv_specialnumber) ) spcl on ccr.CALLEDPARTYNUMBER=spcl.callpartynumber66
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
left outer join (select distinct 0 as feeid , BALANCE_TYPE_ID as accounttype,101 as measureid 
                 from ${DB_BASE}.DIM_PHX_CBS_CM_BALANCE_TYPE
                 where file_date = '${DATE_DATE}'
                 union all
                 select distinct 0 as feeid , FREE_UNIT_TYPE_ID as accounttype,MEASUREMENT_UNIT_ID as measureid 
                 from ${DB_BASE}.DIM_PHX_CBS_PE_FREE_UNIT_TYPE
                 where file_date = '${DATE_DATE}') cat
on ccr.defnd_val_id = cat.accounttype 
''' ).registerTempTable('DWB_NTWRK_VCE_USG')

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
''').registerTempTable('DWR_DIM_USG_SVC_TYPE_VCE_PRE')


spark.sql('''
 SELECT CAST(COUNTRYCODE AS INT) AS COUNTRYCODE,
	NAME_LANG1,
	NAME_LANG2,
	NAME_LANG3,
	CAST(COUNTRYCODE AS STRING) AS COUNTRYCODE_VAR
 FROM ${DB_COMMON}.DIM_CBS_TB_COUNTRYDEF
''').registerTempTable('DIM_COUNTRYDEF_TMP1_VCE_PRE')

spark.sql('''
 SELECT CAST(DEFND_VAL_SRC_CD_VAL AS STRING) AS DEFND_VAL_SRC_CD_VAL,
        DEFND_VAL_CLASS_TYPE_GRP_NM
 FROM ${DB_AGG}.MAPP_POCKET
 GROUP BY 1,2
''').registerTempTable('IUSAGE_VCE_USG_TMP3_PRE')


spark.sql('''
INSERT INTO TABLE ${DB_COMMON}.USG_A_VCE_USAGE_DAILY_PRE
SELECT  /*+ BROADCAST(B,C,D,E,F) */
    RATED_TMSTMP                AS NTWK_ACTY_START_DTTM,
    (CASE WHEN COALESCE(CALL_NATION,'N/A') = 'International' Then 'IDD'
          WHEN COALESCE(CALL_NATION,'N/A') = 'Roaming'       Then 'IR'
          ELSE 'Domestic'
     END)                       AS CALL_SRVC_TYPE_CD,
    USG_SRVC_PROD_NM          AS USG_SRVC_PROD_NM,
    CALL_TYPE_CAT             AS CALL_TYPE_CAT,
    CALL_TYPE_GRP             AS CALL_TYPE_GRP,
    CALL_TYPE_SUB_GRP         AS CALL_TYPE_SUB_GRP,
    DATA_CHRG_METH            AS DATA_CHRG_METH,
    NTWRK_ACTY_RERATED_IND      AS NTWRK_ACTY_RERATED_IND,
    SBSCRPTN_ID                 AS CHRGD_SBSCRPN_ID,
    CVRG_AREA_TYP_CD            AS CVRG_AREA_TYPE_CD,
    CVRG_AREA_TYP_DSC           AS CVRG_AREA_TYPE_DSC,
    CHRGD_MSISDN                AS CHRGD_ACCS_METH_ID,
    CALL_DRCTN_TYP_CD           AS NTWK_ACTY_DIRCTN_CD,
    CALL_DRCTN_TYP_DSC          AS NTWK_ACTY_DIRCTN_DSC,
    USG_SB_TYP_CD               AS NTWK_ACTY_PATH_TYPE_CD,
    USG_SB_TYP_DSC              AS NTWK_ACTY_PATH_TYPE_DSC,
    CLLNG_LAC                   AS CLLNG_LAC,
    CLLNG_CI                    AS CLLNG_CI,
    CHRGD_SUBS_TYP              AS PRE_PST_NOW_PMT_CD,
    RMNG_TYP_CD                 AS WRLS_RMR_TYPE_CD,
    WRLS_RMR_TYP_DSC            AS WRLS_RMR_TYPE_DSC,
    TRMNTN_RSN_CD               AS TRMNTN_RSN_CD,
    ORGNTNG_NM                  AS ORIGNG_SRVC_NUM_VAL,
    ORGNTNG_CELLID              AS ORIGNG_CELL_SITE_ID,
    TRMNTNG_CELLID              AS TRMNG_CELL_SITE_ID,
    ORGNTNG_IMSI_NM             AS ORIGNG_IMSI_NUM,
    TRMNTNG_IMSI_NM             AS TRMNG_IMSI_NUM,
    ORGNTNG_IMEI_NM             AS ORIGNG_IMEI_NUM,
    TRMNTNG_IMEI_NM             AS TRMNG_IMEI_NUM,
    ORGNTNG_HME_CNTRY_CD        AS CALLD_FROM_HM_CNTRY_ID,
    TRMNTNG_HME_CNTRY_CD        AS CALLD_TO_HM_CNTRY_ID,
    ORGNTNG_HME_NTWRK_OPRTR_CD  AS ORIGNG_HM_NTWK_OPR_ID,
    TRMNTNG_HME_NTWRK_OPRTR_CD  AS TRMNG_HM_NTWK_OPR_ID,
    PRMRY_OFFR_ID               AS PRIM_OFFER_ID,
    SPPLMNTRY_OFFR_ID           AS PRIM_PROD_ID,
    RTNG_MD_IND                 AS RTNG_ONLINE_OFFLINE_IND,
    CHRGD_ACCOUNT_ID            AS CHRGD_ACCT_ID,
    BLL_CYCL_ID                 AS BLL_CYCL_ID,
    CHRG_TYP_CD                 AS CHRG_PARTY_IND,
    ORGNTNG_ROAM_NTWRK_OPRTR_CD AS ORIGNG_ROAMG_NTWK_OPR_ID,
    (CASE WHEN COALESCE(CALL_NATION,'N/A') = 'Roaming'  THEN
            CASE WHEN CALL_DRCTN_TYP_CD = '2'      -- Incoming
                 THEN COALESCE(TRMNTNG_ROAM_NTWRK_OPRTR_CD,-1)
                 ELSE COALESCE(ORGNTNG_ROAM_NTWRK_OPRTR_CD,-1)
            END
     END)                         AS RMNG_OPTR_ID,
    (CASE WHEN COALESCE(CALL_NATION, 'N/A') = 'Roaming'  THEN 
               COALESCE(E.COUNTRYCODE_var, 'N/A')
     END)                         AS RMNG_CNTRY_CD,
    (CASE WHEN COALESCE(CALL_NATION, 'N/A') = 'Roaming'  THEN 
        COALESCE(E.NAME_LANG1, 'N/A')
     END)                         AS RMNG_CNTRY_NM,
    ORGNTNG_ROAM_CNTRY_CD         AS CALLD_FROM_ROAMG_CNTRY_ID,
    COALESCE(C.NAME_LANG1, 'N/A') AS CALLD_FROM_ROAMG_CNTRY_NM,
    CAST(COALESCE(PRMRY_SBSCRBR_BLNC,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_SBSCRBR_BLNC,
    CAST(COALESCE(SCNDRY_SBSCRBR_BLNC,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_SBSCRBR_BLNC,
    SCNDRY_SUBS_TYP               AS SCNDRY_SUBS_TYP,
    SCNDRY_SUBS_BLL_CYCL_ID       AS SCNDRY_SUBS_BLL_CYCL_ID,
    SCNDRY_ACCT_ID                AS SCNDRY_ACCT_ID,
    PRCNG_ZN_ID                   AS PRCNG_ZN_ID,
    CASE WHEN SPCL_NMBR IS NOT NULL THEN 2 END AS CALL_TYPE_CD, 
    1                             AS NCALL,
    COALESCE(ACTVTY_DRTN,0)       AS DUR_MEAS,
    ACTVTY_DRTN_UOM_CD            AS DUR_UOM_CD,
    (case when ceil(CHRG_DRTN/60)  <= 1  then '1'
          when ceil(CHRG_DRTN/60)  <= 3  then '2-3'
          when ceil(CHRG_DRTN/60)  <= 5  then '4-5'
          when ceil(CHRG_DRTN/60)  <= 10 then '6-10'
          else '10+' 
     end)                         AS CHRG_DUR_RANGE,
    COALESCE(CHRG_DRTN,0)         AS CHRG_DUR_MEAS,
    CHRG_DUR_UOM_CD               AS CHRG_DUR_UOM_CD,
    SUM(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501') AND SUB_ACCT_CHRG_UOM_CD <> 'Baht'  THEN 1 ELSE 0 END)  AS VAS_IND_POCK,
    0                AS NTWK_ACTY_CHRG_DEBT_AMT,
    SUM(CAST(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_MAIN ,
    SUM(CAST(CASE WHEN DEFND_VAL_ID = '2500' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_BONUS,  
    SUM(CAST(CASE WHEN DEFND_VAL_CLASS_TYPE_GRP_NM = 'B' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_ALL_BONUS, 
    SUM(CAST(CASE WHEN DEFND_VAL_ID = '2501' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_BONUS_HAPPY, 
    SUM(CAST(CASE WHEN DEFND_VAL_ID not in ('2000','2200','2500','2501','3000') And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_OTHER	,
    SUM(CAST(CASE WHEN DEFND_VAL_ID = '2200' And SUB_ACCT_CHRG_UOM_CD = 'Baht' THEN COALESCE(SUB_ACCT_CHRG_AMT,0) ELSE 0 END AS DECIMAL(38,6))) AS NTWK_ACTY_CHRG_AMT_LOAN,
    CAST(COALESCE(DSCNT_AMT,0)/10000.00 AS DECIMAL(18,4)) AS NTWK_ACTY_TTL_DISC_AMT,
    CAST((COALESCE(PRMRY_ACCT_PREPD_CHRG,0) + COALESCE(PRMRY_ACCT_PSTPD_CHRG,0))/10000.00 AS DECIMAL(18,4)) AS PRMRY_ACCT_TTL_CHRG_AMT,
    CAST(COALESCE(PRMRY_ACCT_PREPD_CHRG,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_ACCT_PREPD_CHRG_AMT,
    CAST(COALESCE(PRMRY_ACCT_PSTPD_CHRG,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_ACCT_PSTPD_CHRG_AMT,
    COALESCE(PRMRY_ACCT_QTY_CHRG,0)                       AS PRMRY_ACCT_FREE_CALL_QTY,
    COALESCE(PRMRY_ACCT_DRTN_CHRG,0)                      AS PRMRY_ACCT_FREE_DUR_SEC,
    CAST(COALESCE(PRMRY_ACCT_MNTRY_CHRG,0)/10000.00 AS DECIMAL(18,4))  AS PRMRY_ACCT_FUND_CHRG_AMT,
    CAST(COALESCE(SCNDRY_ACCT_PREPD_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_ACCT_PREPD_CHRG_AMT,
    COALESCE(SCNDRY_ACCT_QTY_CHRG,0)                      AS SCNDRY_ACCT_FREE_CALL_QTY,
    COALESCE(SCNDRY_ACCT_DRTN_CHRG,0)                     AS SCNDRY_ACCT_FREE_DUR_SEC,
    CAST(COALESCE(SCNDRY_ACCT_MNTRY_CHRG,0)/10000.00 AS DECIMAL(18,4)) AS SCNDRY_ACCT_FUND_CHRG_AMT,
    CALL_FRWD_IND                 AS CALL_FRWD_IND,
    TRMNTNG_ROAM_CNTRY_CD         AS CALLD_TO_ROAMG_CNTRY_ID,
    COALESCE(D.NAME_LANG1, 'N/A') AS CALLD_TO_ROAMG_CNTRY_NM,
    TRMNTNG_ROAM_NTWRK_OPRTR_CD   AS TRMNG_ROAMG_NTWK_OPR_ID,
    SPCL_NMBR                     AS ATX_PROD_ID,
    PRMRY_SUB_ACCT_ID             AS PRIM_DEFND_VAL_ID,
    USG_SRVC_TYP_CD               AS USG_SRVC_PROD_ID,
    CASE WHEN COALESCE(B.CALL_NATION,'N/A') = 'International' Then
        CASE WHEN USG_SRVC_TYP_CD IN ('1134-00400','1157')      THEN '00400'
             WHEN USG_SRVC_TYP_CD IN ('1134-004','1317','1134') THEN '004'
             WHEN USG_SRVC_TYP_CD IN ('1134-000','1158')        THEN '+'
             WHEN USG_SRVC_TYP_CD IN ('1112-007','1112')        THEN '007'
             WHEN USG_SRVC_TYP_CD IN ('1112-008','1154')        THEN '008'
             WHEN USG_SRVC_TYP_CD IN ('1133-009','1156')        THEN '009'
             WHEN USG_SRVC_TYP_CD IN ('1133-001','1315','1133') THEN '001'
             ELSE 'N/A'
        END
    END                           AS IDD_PREFIX,
    DIALD_SRVC_PREFX_NM_VAL       AS DIALD_SRVC_PREFX_NUM_VAL,
    DIALLD_NM                     AS DIALLD_NM,
    COALESCE(RVNUE_AMT,0)         AS NTWK_ACTY_CHRG_AMT,
    SRC_SYSTM_CD                  AS COMP_CD,
    FLE_DT                        AS FILE_DT,
    PROCESS_NAME              ,
    ${EXECUTION_ID} AS EXECUTION_ID, 
    0 AS CHRG_BYTE_OTHER,
	0 AS CHRG_BYTE,
	SUM(CASE WHEN DEFND_VAL_ID NOT IN ('2000','2200','2500','2501','3000')  THEN COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0)  ELSE 0 END ) AS CHRG_TIME_OTHER,
	SUM(COALESCE(DEFND_VAL_CHRG_DUR_MEAS,0) ) AS CHRG_TIME ,
    TRMNTNG_NM                    AS TRMNG_ACCS_METH_ID,
    'VOICE'                    AS USG_TYPE_CD,
    A.NTWRK_ACTVTY_ID             AS NTWRK_ACTVTY_ID,
    B.CALL_NATION                 AS CALL_NATION,
    B.DATA_CONNECTIVITY           AS DATA_CONNECTIVITY,
    G.SKEY_SUB_ID                 AS TRMNG_SBSCRPN_ID,
    ACTVTY_TMSTMP,
    HR_KEY,
    NTWK_ACTY_ROAMG_PRTNR_CHRG_AMT, -- add new
    NTWRK_ACTY_SUB_SEQ_REF_NM,       -- add new
    '${DATE_DATE}' AS DATA_DT
FROM DWB_NTWRK_VCE_USG A
LEFT JOIN DWR_DIM_USG_SVC_TYPE_VCE_PRE AS B
   ON USG_SRVC_TYP_CD = B.USG_SRVC_PROD_ID
 AND B.USG_SRVC_PROD_ID IS NOT NULL
LEFT JOIN DIM_COUNTRYDEF_TMP1_VCE_PRE AS C
  ON A.ORGNTNG_ROAM_CNTRY_CD = C.COUNTRYCODE_VAR
 AND C.COUNTRYCODE_VAR IS NOT NULL
LEFT JOIN DIM_COUNTRYDEF_TMP1_VCE_PRE AS D
  ON A.TRMNTNG_ROAM_CNTRY_CD = D.COUNTRYCODE_VAR
 AND D.COUNTRYCODE_VAR IS NOT NULL
LEFT JOIN DIM_COUNTRYDEF_TMP1_VCE_PRE AS E
  ON A.DESC_CD = E.COUNTRYCODE_VAR
 AND E.COUNTRYCODE_VAR IS NOT NULL
LEFT JOIN IUSAGE_VCE_USG_TMP3_PRE AS F
   ON A.DEFND_VAL_ID = F.DEFND_VAL_SRC_CD_VAL
LEFT JOIN ${DB_BASE}.DWL_PRIMARY_MSISDN_LKP AS G
   ON A.TRMNTNG_NM = G.MSISDN_ENCR
  AND A.RATED_TMSTMP BETWEEN (G.START_DATE  - interval 7 hours ) AND (G.END_DATE  - interval 7 hours )
group by 
1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,
51,52,53,54,55,56,57,58,60,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,97,98,99,100,101,102,103,104,105,106
''')

