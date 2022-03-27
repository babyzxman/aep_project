#!/bin/bash
. /usr/home/aepuser/setpath.sh

if [ "$1" == "" ]; then 
  echo "Missing parameter"
  exit 1
fi
DATE_DATE=$1
echo $DATE_DATE
f_script=/gfs_landing1/dtac/OLAP/log/POSTPAID_VCE_USG_SB_ACCT.sql
f_log=/gfs_landing1/dtac/OLAP/log/POSTPAID_VCE_USG_SB_ACCT_${DATE_DATE}.log
echo "
insert into dtphtt.tmp_dwb_ntwrk_vce_usg_sb_acct_new partition (fle_dt='${DATE_DATE}')
select
case when ccr.SOURCESERIALNO IS NOT NULL AND ccr.SOURCESERIALNO <> 0 
     then concat(cast(((10*1000000000000000000000000000000000000)+(ccr.SOURCESERIALNO*10000000000000000000)+(ccr.SOURCESUBSEQUENCE*10000000000000)) as string),ccr.chargingpartynumber)
     else concat(cast(((10*1000000000000000000000000000000000000)+(ccr.serialno*10000000000000000000)+(ccr.subsequence*10000000000000)) as string),ccr.chargingpartynumber)
end as ntwrk_actvty_id,
  cast(substr(ccr.chargingtime,9,2) as int) as HR_KEY,
  cast(substr(ccr.chargingtime,7,2) as int) as DY_KEY,
  cast(substr(ccr.chargingtime,1,4) as int) as year_key,
  cast(case when ca.measureid =101 then (cast(cti.chargeamt as decimal(30,5))/10000)
            else cast(cti.chargeamt as decimal(30,5)) end  as decimal(30,5))  as ntwrk_acty_chrg_amt,     
  cti.subaccttype          as sb_acct_id,
  0  as sb_acct_fee_typ_cd,    /* Consume */
 cfe.feeclass            as sb_acct_fee_clss_cd,
 from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp,
 case when ccr.offercodelist is null and ccr.chargetariffinfo is null then 1             
     when SUBSTRING(split_part(ccr.offercodelist,'_',1),-8) <> split_part(ccr.primaryoffercode,'_',1) 
	      and split_part(cti.offercode,'_',1)<> split_part(ccr.primaryoffercode,'_',1) then 200+cti.row_num         
    else 100+cti.row_num 
 end as NTWRK_ACTVTY_CHRG_SEQ_NM,
  cast(case when ca.measureid =101 then (cast(cti.chargeamt as decimal(30,5))/10000)
            else cast(cti.chargeamt as decimal(30,5))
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
case  when ccr.primaryoffercode is not null then concat(split_part(ccr.primaryoffercode,'_',2),split_part(ccr.primaryoffercode,'_',1)) end as prmry_offr_id ,
 ccr.accountid           as CHRGD_ACCT_ID,
 case when ccr.sbscrpn_id=9999999999 then lkp.skey_sub_id else ccr.sbscrpn_id end as chrgd_sbscrpn_id,
 ccr.chargingpartynumber     as CHRG_MSISDN,
 cast(cti.used as int) as CHRG_DUR_MEAS,
 'Second'            as chrg_dur_uom_cd,
 case when ccr.sourceserialno is not null and ccr.sourceserialno <> 0 then 1  else 0 end     as ntwrk_acty_rerated_ind,
 ccr.paytype            as chrgd_subs_typ,
 ccr.billcycleid           as BLL_CYCL_ID,
case when ccr.offercodelist is null and cti.offercode is null then null
	 when cti.offercode is null then concat('02',pcn.pack_code) 
     else concat(split_part(cti.offercode,'_',2),split_part(cti.offercode,'_',1))
 end as chrg_offr_id,                        
  cast(case when ca.measureid=101
            then (case when cast(ccr.accounttype1 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount10
                 end)/10000
            else case when cast(ccr.accounttype1 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount1 
                      when cast(ccr.accounttype2 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount2
                      when cast(ccr.accounttype3 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount3
                      when cast(ccr.accounttype4 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount4
                      when cast(ccr.accounttype5 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount5
                      when cast(ccr.accounttype6 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount6
                      when cast(ccr.accounttype7 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount7
                      when cast(ccr.accounttype8 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount8
                      when cast(ccr.accounttype9 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount9
                      when cast(ccr.accounttype10 as string) = cast(cti.subaccttype as string) then ccr.currentacctamount10
                  end
      end as decimal(38,4)) as sb_acct_blnc,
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
 ccr.process_name                                               as PROCESS_NAME,
 NULL          as execution_id,
 ccr.file_id                                                    as FLE_ID,
 NULL          as load_user,
 NULL          as load_date,
 NULL          as dw_last_update_time,
 '${DATE_DATE}'  as data_date_p,
 ccr.process_name                                               as PROCESS_NAME_P,
 NULL          as hour_key_p
 --ccr.file_date         as FLE_DT
from DTPHTO.DWO_CBS_CDR_OREC ccr
left outer join (select chargingpartynumber, serialno, subsequence, chargeamt, subaccttype, offercode, used,row_num
       			from DTPHTB.dwr_chrg_tariff_info_vce 
		    	where data_date_p in(select distinct file_date_p 
			                         from  DTPHTO.DWO_CBS_CDR_OREC 
       			                     where file_date_p = '${DATE_DATE}') 
			   ) cti
on cti.chargingpartynumber = ccr.chargingpartynumber
and ccr.serialno =cti.serialno 
and ccr.subsequence = cti.subsequence
left outer join (select distinct feeid,feeclass from DTPHTB.dim_cbs_feeid) cfe
on cfe.feeid = 0
left outer join (select distinct accounttype,measureid from DTPHTB.dim_cbs_account_type) ca
on cast(cti.subaccttype as string) = cast(ca.accounttype as string)
left outer join (select pack_code ,max(effc_date),max(expr_date) from DTPHTB.dim_ccb_cs_pkpl_pcn
                 WHERE pack_code is not NULL 
                 group by pack_code
                )pcn 
on ccr.primaryofferid  = pcn.pack_code
left join (select distinct skey_sub_id,msisdn_encr,start_date,end_date from DTPHTB.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = ccr.chargingpartynumber 
and from_unixtime(unix_timestamp(ccr.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where  ccr.file_date_p = '${DATE_DATE}'
and ccr.resultcode = 0
;
" > $f_script
impala -f $f_script > $f_log 2>&1
