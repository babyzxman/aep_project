#######################################################################
#  Script               :  Transform_OLAP_SUSAGE_SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_002.py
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
#  2.0     Nattavee T.       2025-05-15         R24 Project: Change data source to DWO_PHX_CBS_CDR_VOICE, DWO_PHX_CBS_CDR_DATA, DWO_PHX_CBS_CDR_MMS, DWO_PHX_CBS_CDR_SMS, DWO_PHX_CBS_CDR_COM, DWO_PHX_CBS_CDR_ADJ, DIM_PHX_CBS_PE_FREE_UNIT_TYPE, DIM_PHX_CBS_CM_BALANCE_TYPE
#                                               Exclude  FILFEE 1600 (Content Debt)  SUBSTR(TRANSACTIONID,1,3) = 'BML' AND SUBSTR(TRANSACTIONID,4,1) <> '1' from COM, Convert format of CUST_LOCAL_START_DATE, CREATE_DATE, ENTRY_DATE to 'yyyyMMddHHmmss'
#  3.0     Phonphailin N.    2025-08-13         Change INSERT OVERWRITE to INSERT INTO
#  4.0     Nantana S.        2025-09-16         Adjust BML Condition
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
		output=[',,,,,,,']
	return(output)

def split_vas(account_list):
	output=[]
	for i in range(len(account_list)):
		if account_list[i][1] > 0 :
			output.append(account_list[i])
	return(output)

df = spark.sql('''
select CDR_ID                         as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as subsequence
,SRC_CDR_NO                     as sourcesubsequence
,chargingpartynumber
,chargingtime
,cast(null as string)           as offercodelist
,CAST(MAINOFFERINGID   AS STRING) as primaryoffercode
,CAST(MAINOFFERINGID   AS STRING) as primaryofferid
,CAST(USAGE_SERVICE_TYPE AS BIGINT)             as usageservicetype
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
,date_format(CREATE_DATE,'yyyyMMddHHmmss')                    as timestampx
,process_name
,result_code                    as resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_phx_cbs_cdr_voice
where file_date_p = '${DATE_DATE}'
and paytype = '0'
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
None,None,x[37][3],None,None,x[37][5],x[37][6],None,x[37][7]))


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
0   as sb_acct_fee_clss_cd,
from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss'))     as rated_tmstmp,
case when ccr.offercodelist is null and ccr.offerid is null then 1             
      when ccr.offercodelist <> ccr.primaryoffercode_1 and  ccr.offercode_1 <> ccr.primaryoffercode_1 then 200+ccr.row_num       
else 100 + ccr.row_num 
end as NTWRK_ACTVTY_CHRG_SEQ_NM,
 cast(case when ca.measureid =101 then (cast(ccr.chargeamt as decimal(30,5))/10000) else cast(ccr.chargeamt as decimal(30,5)) end as decimal(18,6))as SB_ACCT_CHRG,  
   case 
    when ca.measureid = 1003   then 'Second'
    when ca.measureid = 101  	then 'Baht'
    when ca.measureid = 1106   then 'Byte'
    when ca.measureid = 1006   then 'Times'
    when ca.measureid = 1101   then 'Items'
	when ca.measureid = 1004 	then 'Minute'
	when ca.measureid = 1107 	then 'KB'
	when ca.measureid = 1108 	then 'MB'
	when ca.measureid = 1009 	then 'GB'
    when ca.measureid = 1    then 'Second'
    when ca.measureid = 2    then 'Byte'
    when ca.measureid = 4    then 'Points'
    when ca.measureid = 5    then 'Entries'
    when ca.measureid = 3    then 'Times'
    when ca.measureid = 6    then 'Items'
    when ca.measureid = 7    then 'Day'
    when ca.measureid = 502  then 'Days'
    when ca.measureid = 508  then 'Points'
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
case 
    when ca.measureid = 1003   then 'Second'
    when ca.measureid = 101  	then 'Baht'
    when ca.measureid = 1106   then 'Byte'
    when ca.measureid = 1006   then 'Times'
    when ca.measureid = 1101   then 'Items'
	when ca.measureid = 1004 	then 'Minute'
	when ca.measureid = 1107 	then 'KB'
	when ca.measureid = 1108 	then 'MB'
	when ca.measureid = 1009 	then 'GB'
    when ca.measureid = 1    then 'Second'
    when ca.measureid = 2    then 'Byte'
    when ca.measureid = 4    then 'Points'
    when ca.measureid = 5    then 'Entries'
    when ca.measureid = 3    then 'Times'
    when ca.measureid = 6    then 'Items'
    when ca.measureid = 7    then 'Day'
    when ca.measureid = 502  then 'Days'
    when ca.measureid = 508  then 'Points'
    else cast(ca.measureid as string)
   end as  SB_ACCT_BLNC_UOM_CD,
from_unixtime(unix_timestamp(ccr.timestampx,'yyyyMMddHHmmss')) as actvty_tmstmp,
ccr.process_name as PROCESS_NAME
from DWO_CBS_CDR_REC  ccr
left outer join (select distinct 0 as feeid, BALANCE_TYPE_ID as accounttype, 101 as measureid from ${DB_BASE}.dim_phx_cbs_cm_balance_type where FILE_DATE = DATE'${DATE_DATE}' union all select distinct 0 as feeid, FREE_UNIT_TYPE_ID as accounttype, MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.dim_phx_cbs_pe_free_unit_type where FILE_DATE = DATE'${DATE_DATE}') as ca
on cast(ccr.subaccttype as string) = cast(ca.accounttype as string)
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as  start_date ,end_date  - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp) as lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
left outer join (select pack_code ,max(effc_date),max(expr_date) from ${DB_BASE}.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          ) pcn 
on ccr.primaryofferid  = pcn.pack_code
where  ccr.resultcode = 0
''')

df_vce_usg_sb_acct_pre.registerTempTable('DWB_NTWRK_VCE_USG_SB_ACCT')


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
select CDR_ID                         as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as subsequence
,SRC_CDR_NO                     as sourcesubsequence
,chargingpartynumber
,chargingtime
,cast(null as string)           as offercodelist
,CAST(MAINOFFERINGID   AS STRING) as primaryoffercode
,CAST(MAINOFFERINGID   AS STRING) as primaryofferid
,CAST(USAGE_SERVICE_TYPE AS BIGINT)             as usageservicetype
,ACCOUNT_KEY                    as accountid
,sbscrpn_id
,paytype
,CHARGINGTYPE 					as datachargingtype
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
,DATE_FORMAT(CREATE_DATE,'yyyyMMddHHmmss')                    as timestampx
,process_name
,result_code                    as resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_phx_cbs_cdr_data
where file_date_p =  '${DATE_DATE}'
and paytype = '0'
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
None,None,x[39][3],None,None,x[39][5],x[39][6],None,x[39][7]))


spark.createDataFrame(rdd_data, schema = dataSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_DATA')


df_dta_usg_sb_acct_pre = spark.sql('''
select
 concat(cast(((31*1000000000000000000000000000000000000)+(dat.serialno*10000000000000000000)+(dat.subsequence*10000000000000)) as string),substr(dat.chargingpartynumber,1,14)) as ntwrk_actvty_id   
 ,cast(substr(dat.chargingtime,9,2) as int) as hr_key
 ,cast(substr(dat.chargingtime,7,2) as int) as dy_key
 ,cast(substr(dat.chargingtime,1,4) as int) as year_key
 ,dat.subaccttype as sb_acct_id 
 ,0 as sb_acct_fee_typ_cd
 ,0 as sb_acct_fee_clss_cd   				    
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
 end as sb_acct_blnc_uom_cd				
 ,from_unixtime(unix_timestamp(dat.timestampx,'yyyyMMddHHmmss')) as actvty_tmstmp   
 ,dat.process_name as process_name
from DWO_CBS_CDR_data as dat
left outer join (select distinct 0 as feeid, BALANCE_TYPE_ID as accounttype, 101 as measureid from ${DB_BASE}.dim_phx_cbs_cm_balance_type where FILE_DATE = DATE'${DATE_DATE}' union all select distinct 0 as feeid, FREE_UNIT_TYPE_ID as accounttype, MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.dim_phx_cbs_pe_free_unit_type where FILE_DATE = DATE'${DATE_DATE}') cat
on cast(dat.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select pack_code ,max(effc_date),max(expr_date) from ${DB_BASE}.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on dat.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = dat.chargingpartynumber 
and from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where dat.resultcode = 0
''')

df_dta_usg_sb_acct_pre.registerTempTable('DWB_NTWRK_DTA_USG_SB_ACCT')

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
select CDR_ID                   as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as subsequence
,SRC_CDR_NO                     as sourcesubsequence
,chargingpartynumber
,chargingtime
,cast(null as string)           as offercodelist
,CAST(MAINOFFERINGID   AS STRING) as primaryoffercode
,CAST(MAINOFFERINGID   AS STRING) as primaryofferid
,CAST(USAGE_SERVICE_TYPE AS BIGINT)             as usageservicetype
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
,date_format(CREATE_DATE,'yyyyMMddHHmmss')                    as timestampx
,process_name
,result_code                    as resultcode
,chargetariffinfo
from ${DB_ODS}.dwo_phx_cbs_cdr_sms
where file_date_p =  '${DATE_DATE}'
and paytype = '0'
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
None,None,x[38][3],None,None,x[38][5],x[38][6],None,x[38][7]))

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
0 as sb_acct_fee_clss_cd,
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
end as sb_acct_blnc_uom_cd,
from_unixtime(unix_timestamp(ccr.timestampx,'yyyyMMddHHmmss'))            as actvty_tmstmp,
ccr.process_name as process_name
from DWO_CBS_CDR_SMS as ccr
left outer join (select distinct 0 as feeid, BALANCE_TYPE_ID as accounttype, 101 as measureid from ${DB_BASE}.dim_phx_cbs_cm_balance_type where FILE_DATE = DATE'${DATE_DATE}' union all select distinct 0 as feeid, FREE_UNIT_TYPE_ID as accounttype, MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.dim_phx_cbs_pe_free_unit_type where FILE_DATE = DATE'${DATE_DATE}') cat
on cast(ccr.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select pack_code ,max(effc_date),max(expr_date) from ${DB_BASE}.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where  ccr.resultcode = 0
''')


df_sms_usg_sb_acct_pre.registerTempTable('DWB_NTWRK_SMS_USG_SB_ACCT')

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
select CDR_ID                   as serialno
,SRC_CDR_ID                     as sourceserialno
,CDR_SUB_ID                     as subsequence
,SRC_CDR_NO                     as sourcesubsequence
,chargingpartynumber
,chargingtime
,cast(null as string)           as offercodelist
,CAST(MAINOFFERINGID   AS STRING) as primaryoffercode
,CAST(MAINOFFERINGID   AS STRING) as primaryofferid
,CAST(USAGE_SERVICE_TYPE AS BIGINT)             as usageservicetype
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
,date_format(CREATE_DATE,'yyyyMMddHHmmss')                    as timestampx
,process_name
,result_code                    as resultcode
,1                            as row_num
,CAST(MAINOFFERINGID   AS STRING) as offerid
,CAST(MAINOFFERINGID   AS STRING) as offercode_1
,CAST(null   AS STRING)           as offercode_2
,CAST(BALANCE_TYPE_01 AS STRING)    as subaccttype
,ACTUAL_USAGE                   as used
,CHG_BALANCE_01                 as chargeamt
from ${DB_ODS}.dwo_phx_cbs_cdr_mms
where file_date_p = '${DATE_DATE}'
and paytype = '0'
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
StructField('subaccttype', StringType() , True) ,
StructField('used', StringType() , True) , 
StructField('chargeamt', StringType() , True)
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
x['row_num'],
x['offerid'],
x['offercode_1'],
x['offercode_2'],
x['subaccttype'],
x['used'],
x['chargeamt'])])

spark.createDataFrame(rdd_mms, schema = mmsSchema).replace('None',None).registerTempTable('DWO_CBS_CDR_MMS')

df_mms_usg_sb_acct_pre = spark.sql('''
select concat( cast(((41 *1000000000000000000000000000000000000) + (ccr.serialno *10000000000000000000) + (ccr.subsequence *10000000000000)) as string) , substr(ccr.chargingpartynumber,1,14))  as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int)     as hr_key,
  cast(substr(ccr.chargingtime,7,2) as int)     as dy_key,
  cast(substr(ccr.chargingtime,1,4) as int)     as year_key,
  cast(case when cat.measureid = 101 then (cast(ccr.chargeamt as decimal(30,5))/10000) else cast(ccr.chargeamt as decimal(30,5)) end as decimal(30,5)) as ntwrk_acty_chrg_amt,
  ccr.subaccttype       as sb_acct_id,  
  0       as sb_acct_fee_typ_cd,  
  0        as sb_acct_fee_clss_cd,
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
   end            as sb_acct_blnc_uom_cd,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss')) as actvty_tmstmp,
  ccr.process_name            as process_name
from DWO_CBS_CDR_MMS as ccr
left outer join (select distinct 0 as feeid, BALANCE_TYPE_ID as accounttype, 101 as measureid from ${DB_BASE}.dim_phx_cbs_cm_balance_type where FILE_DATE = DATE'${DATE_DATE}' union all select distinct 0 as feeid, FREE_UNIT_TYPE_ID as accounttype, MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.dim_phx_cbs_pe_free_unit_type where FILE_DATE = DATE'${DATE_DATE}') cat
on cast(ccr.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select pack_code ,max(effc_date),max(expr_date) from ${DB_BASE}.dim_ccb_cs_pkpl_pcn
                           WHERE pack_code is not NULL 
                           group by pack_code
                          )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select skey_sub_id,msisdn_encr,start_date  - interval 7 hours as start_date,end_date - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp) lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where  ccr.resultcode = 0
''')


df_mms_usg_sb_acct_pre.registerTempTable('DWB_NTWRK_MMS_USG_SB_ACCT')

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
select 
CDR_ID                  as serialno
,SRC_CDR_ID                     as sourceserialno
,chargingpartynumber
,DATE_FORMAT(CUST_LOCAL_START_DATE,'yyyyMMddHHmmss')         as chargingtime
,MAINOFFERINGID                 as offercode
,cast(null as string)           as offercodelist
,CAST(NULL AS string)           as primaryoffercode
,MAINOFFERINGID                 as primaryofferid
,CAST(USAGE_SERVICE_TYPE AS BIGINT)             as usageservicetype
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
,0                              as feetype1
,0                              as feetype2
,0                              as feetype3
,0                              as feetype4
,0                              as feetype5
,0                              as feetype6
,0                              as feetype7
,0                              as feetype8
,0                              as feetype9
,0                              as feetype10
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
,DATE_FORMAT(CREATE_DATE,'yyyyMMddHHmmss')                    as timestampx
,process_name
,result_code                    as resultcode
/*,chargetariffinfo*/
from ${DB_ODS}.dwo_phx_cbs_cdr_com
where file_date_p =  '${DATE_DATE}'
and paytype = '0'
and NOT(REGEXP_EXTRACT(TRANSACTIONID, 'BML([0-9]+)_', 1) <> '1')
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
 ccr.new_feetype        as sb_acct_fee_clss_cd,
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
    when ca.measureid = 1003   then 'Second'
    when ca.measureid = 101  	then 'Baht'
    when ca.measureid = 1106   then 'Byte'
    when ca.measureid = 1006   then 'Times'
    when ca.measureid = 1101   then 'Items'
	when ca.measureid = 1004 	then 'Minute'
	when ca.measureid = 1107 	then 'KB'
	when ca.measureid = 1108 	then 'MB'
	when ca.measureid = 1009 	then 'GB'
    when ca.measureid = 1    then 'Second'
    when ca.measureid = 2    then 'Byte'
    when ca.measureid = 4    then 'Points'
    when ca.measureid = 5    then 'Entries'
    when ca.measureid = 3    then 'Times'
    when ca.measureid = 6    then 'Items'
    when ca.measureid = 7    then 'Day'
    when ca.measureid = 502  then 'Days'
    when ca.measureid = 508  then 'Points'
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
    when ca.measureid = 1003   then 'Second'
    when ca.measureid = 101  	then 'Baht'
    when ca.measureid = 1106   then 'Byte'
    when ca.measureid = 1006   then 'Times'
    when ca.measureid = 1101   then 'Items'
	when ca.measureid = 1004 	then 'Minute'
	when ca.measureid = 1107 	then 'KB'
	when ca.measureid = 1108 	then 'MB'
	when ca.measureid = 1009 	then 'GB'
    when ca.measureid = 1    then 'Second'
    when ca.measureid = 2    then 'Byte'
    when ca.measureid = 4    then 'Points'
    when ca.measureid = 5    then 'Entries'
    when ca.measureid = 3    then 'Times'
    when ca.measureid = 6    then 'Items'
    when ca.measureid = 7    then 'Day'
    when ca.measureid = 502  then 'Days'
    when ca.measureid = 508  then 'Points'
  /*--else ca.measureid*/
 end
              as sb_acct_blnc_uom_cd,
 from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss'))
              as actvty_tmstmp,
ccr.process_name           as process_name 
from DWO_CBS_CDR_CONTENT ccr
left outer join (select distinct BALANCE_TYPE_ID as accounttype, 101 as measureid from ${DB_BASE}.dim_phx_cbs_cm_balance_type where FILE_DATE = DATE'${DATE_DATE}' union all select distinct FREE_UNIT_TYPE_ID as accounttype, MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.dim_phx_cbs_pe_free_unit_type where FILE_DATE = DATE'${DATE_DATE}') ca 
ON ccr.new_accounttype = ca.accounttype 
left outer join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where ccr.resultcode=0
''')


df_mgr = spark.sql('''
select ADJUST_LOG_ID                    as serialno
,PRI_IDENTITY                           as chargingpartynumber
,date_format(ENTRY_DATE,'yyyyMMddHHmmss')                             as chargingtime
,CAST(null as string)                   as offercode
,MAINOFFERINGID                         as primaryoffercode
,MainOfferingID                 as offerid
,MAINOFFERINGID                         as primaryofferid
,CASE WHEN ADJUSTTYPE = '1' THEN 3907
		  WHEN CAST(REASON_CODE AS INT) >= 4000 THEN 3906
		  WHEN CAST(REASON_CODE AS INT) >= 1000 AND CAST(REASON_CODE AS INT) <= 3999 THEN 3911
		  ELSE 3919 END                 as usageservicetype
,ACCOUNT_KEY                            as accountid
,sbscrpn_id
,paytype
,CONCAT(SUBSTR(CAST(date_format(ENTRY_DATE,'yyyyMMddHHmmss') AS STRING), 1, 4), 
       SUBSTR(CAST(date_format(ENTRY_DATE,'yyyyMMddHHmmss') AS STRING), 6, 2), 
       '99')                            as billcycleid
,CAST(reason_code AS bigint)    as reasoncode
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
,date_format(ENTRY_DATE,'yyyyMMddHHmmss')                     as timestampx
,process_name
,result_code                    as resultcode
from ${DB_ODS}.dwo_phx_cbs_cdr_adj
where file_date_p =  '${DATE_DATE}'
and paytype = '0'
and result_code = 0
and ADJUSTTYPE <> '1' and cast(reason_code as int) >= 4000
and cast(reason_code as int) in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
--usageservicetype = 3906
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
  ccr.new_feetype          as sb_acct_fee_clss_cd,
 
  from_unixtime(unix_timestamp(ccr.chargingtime,'yyyyMMddHHmmss'))
               as rated_tmstmp,
  CASE
    WHEN ccr.new_accounttype is not null AND ccr.new_accounttype>0 THEN ccr.seq_nbr
  END
              as ntwrk_actvty_chrg_seq_nm,
  /*--FOR_MGR*/
  cast(case 
   when ca.measureid = 101 and ccr.new_feetype = 1 then (ccr.new_chargeamount/10000.0000) * (-1)
   when ca.measureid = 101 and ccr.new_feetype <> 1 then (ccr.new_chargeamount/10000.0000)
   else new_chargeamount
  end
   as decimal(30,5))            as sb_acct_chrg,
  case 
    when ca.measureid = 1003   then 'Second'
    when ca.measureid = 101  	then 'Baht'
    when ca.measureid = 1106   then 'Byte'
    when ca.measureid = 1006   then 'Times'
    when ca.measureid = 1101   then 'Items'
	when ca.measureid = 1004 	then 'Minute'
	when ca.measureid = 1107 	then 'KB'
	when ca.measureid = 1108 	then 'MB'
	when ca.measureid = 1009 	then 'GB'
    when ca.measureid = 1    then 'Second'
    when ca.measureid = 2    then 'Byte'
    when ca.measureid = 4    then 'Points'
    when ca.measureid = 5    then 'Entries'
    when ca.measureid = 3    then 'Times'
    when ca.measureid = 6    then 'Items'
    when ca.measureid = 7    then 'Day'
    when ca.measureid = 502  then 'Days'
    when ca.measureid = 508  then 'Points'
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
    when ca.measureid = 1003   then 'Second'
    when ca.measureid = 101  	then 'Baht'
    when ca.measureid = 1106   then 'Byte'
    when ca.measureid = 1006   then 'Times'
    when ca.measureid = 1101   then 'Items'
	when ca.measureid = 1004 	then 'Minute'
	when ca.measureid = 1107 	then 'KB'
	when ca.measureid = 1108 	then 'MB'
	when ca.measureid = 1009 	then 'GB'
    when ca.measureid = 1    then 'Second'
    when ca.measureid = 2    then 'Byte'
    when ca.measureid = 4    then 'Points'
    when ca.measureid = 5    then 'Entries'
    when ca.measureid = 3    then 'Times'
    when ca.measureid = 6    then 'Items'
    when ca.measureid = 7    then 'Day'
    when ca.measureid = 502  then 'Days'
    when ca.measureid = 508  then 'Points'
   /*--else ca.measureid*/
  end
               as sb_acct_blnc_uom_cd,
  from_unixtime(unix_timestamp(ccr.timestampx, 'yyyyMMddHHmmss'))
               as actvty_tmstmp,
  ccr.process_name            as process_name
 from  DWO_CBS_CDR_MGR ccr
 left outer join (select distinct BALANCE_TYPE_ID as accounttype, 101 as measureid from ${DB_BASE}.dim_phx_cbs_cm_balance_type where FILE_DATE = DATE'${DATE_DATE}' union all select FREE_UNIT_TYPE_ID as accounttype, MEASUREMENT_UNIT_ID as measureid from ${DB_BASE}.dim_phx_cbs_pe_free_unit_type where FILE_DATE = DATE'${DATE_DATE}') ca 
 ON ccr.new_accounttype=ca.accounttype
 LEFT OUTER JOIN (select offr_id, max(effc_date), pack_code, pack_type from ${DB_BASE}.dim_ccb_cs_pkpl_pcn where offr_id is not null and offr_id <> 0 group by offr_id, pack_code, pack_type) pcn
  ON cast(ccr.offerid as string) = cast(pcn.offr_id as string)
 left outer join (select distinct productofferkey,offertype from ${DB_BASE}.dim_cbs_ts_productoffer)pf
 on cast(ccr.offerid as string) = cast(pf.productofferkey as string)
left outer join (select skey_sub_id,msisdn_encr,start_date - interval 7 hours as start_date,end_date - interval 7 hours as end_date from ${DB_BASE}.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
''')


df_mgr_usg_sb_acct.union(df_vas_usg_sb_acct_pre).registerTempTable('DWB_NTWRK_VAS_USG_SB_ACCT')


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
INSERT INTO TABLE ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY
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
, '${DATE_DATE}' AS DATA_DT
, '0' AS PRE_PST_NOW_PMT_CD
FROM SUB_ACCT_USAGE_DAILY
where PRE_PST_NOW_PMT_CD = '0' /* 0: Prepaid */
 ''')



spark.sql('''
INSERT INTO TABLE ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY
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
,'${DATE_DATE}' AS DATA_DT
,'1' AS PRE_PST_NOW_PMT_CD
FROM SUB_ACCT_USAGE_DAILY
where PRE_PST_NOW_PMT_CD = '1'  /* 1: Postpaid */
 ''')
