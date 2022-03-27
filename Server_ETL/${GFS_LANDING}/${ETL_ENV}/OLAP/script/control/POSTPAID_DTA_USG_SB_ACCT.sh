#!/bin/bash
. /usr/home/aepuser/setpath.sh

if [ "$1" == "" ]; then 
  echo "Missing parameter"
  exit 1
fi
DATE_DATE=$1
echo $DATE_DATE
f_script=/gfs_landing1/dtac/OLAP/log/POSTPAID_DTA_USG_SB_ACCT.sql
f_log=/gfs_landing1/dtac/OLAP/log/POSTPAID_DTA_USG_SB_ACCT_${DATE_DATE}.log
echo "
insert into dtphtt.tmp_dwb_ntwrk_dta_usg_sb_acct_new partition (fle_dt='${DATE_DATE}')  
select
  case when dat.sourceserialno is not null and dat.sourceserialno <> 0
  then concat(cast(((30*1000000000000000000000000000000000000)+(dat.sourceserialno*10000000000000000000)+(dat.sourcesubsequence*10000000000000)) as string),substr(dat.chargingpartynumber,1,14))
  else concat(cast(((30*1000000000000000000000000000000000000)+(dat.serialno*10000000000000000000)+(dat.subsequence*10000000000000)) as string),substr(dat.chargingpartynumber,1,14))
  end as ntwrk_actvty_id	   
 ,cast(substr(dat.chargingtime,9,2) as int) as hr_key
 ,cast(substr(dat.chargingtime,7,2) as int) as dy_key
 ,cast(substr(dat.chargingtime,1,4) as int) as year_key
 ,cti.subaccttype as sb_acct_id
 ,0 as sb_acct_fee_typ_cd
 ,cfe.feeclass as sb_acct_fee_clss_cd				    
 ,from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) as rated_tmstmp
 ,case when dat.offercodelist is null and dat.chargetariffinfo is null then 1
	when SUBSTRING(split_part(dat.offercodelist,'_',1),-8) <> split_part(dat.primaryoffercode,'_',1) 
	and   split_part(cti.offercode,'_',1)<> split_part(dat.primaryoffercode,'_',1) then 200+cti.row_num
  else 100+cti.row_num
  end         as ntwrk_actvty_chrg_seq_nm  
 ,case when cat.measureid = 101 then (cast(cti.chargeamt as decimal(38,6))/10000) 
      else cast(cti.chargeamt as decimal(38,6)) 
 end as sb_acct_chrg 														
 ,case when cat.measureid = 1   then 'Second'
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
 ,case when dat.primaryoffercode is not null then concat(split_part(dat.primaryoffercode,'_',2),split_part(dat.primaryoffercode,'_',1)) end as prmry_offr_id
 ,dat.accountid as chrgd_acct_id
 ,case when dat.sbscrpn_id=9999999999 then lkp.skey_sub_id else dat.sbscrpn_id    end as chrgd_sbscrpn_id
 ,dat.chargingpartynumber as chrg_msisdn
 ,cast(cti.used as int) as chrg_dur_meas
 ,case dat.datachargingtype
       when '0' then 'Second' 
       when '1' then 'Byte'	   
 end as chrg_dur_uom_cd
 ,case when dat.sourceserialno is not null and dat.sourceserialno <> 0 then 1 else 0  end as ntwrk_acty_rerated_ind
 ,dat.paytype as chrgd_subs_typ
 ,dat.billcycleid as bll_cycl_id
 ,case when dat.offercodelist is null and cti.offercode is null then null
	 when cti.offercode is null then concat('02',pcn.pack_code) 
     else concat(split_part(cti.offercode,'_',2),split_part(cti.offercode,'_',1))
 end as chrg_offr_id                        
 ,case when cat.measureid=101
            then cast((case when cast(dat.accounttype1 as string) = cast(cti.subaccttype as string) then dat.currentacctamount1
                      when cast(dat.accounttype2 as string) = cast(cti.subaccttype as string) then dat.currentacctamount2
                      when cast(dat.accounttype3 as string) = cast(cti.subaccttype as string) then dat.currentacctamount3
                      when cast(dat.accounttype4 as string) = cast(cti.subaccttype as string) then dat.currentacctamount4
                      when cast(dat.accounttype5 as string) = cast(cti.subaccttype as string) then dat.currentacctamount5
                      when cast(dat.accounttype6 as string) = cast(cti.subaccttype as string) then dat.currentacctamount6
                      when cast(dat.accounttype7 as string) = cast(cti.subaccttype as string) then dat.currentacctamount7
                      when cast(dat.accounttype8 as string) = cast(cti.subaccttype as string) then dat.currentacctamount8
                      when cast(dat.accounttype9 as string) = cast(cti.subaccttype as string) then dat.currentacctamount9
                      when cast(dat.accounttype10 as string) = cast(cti.subaccttype as string) then dat.currentacctamount10
                 end)/10000 as decimal(38,4))
            else cast(case when cast(dat.accounttype1 as string) = cast(cti.subaccttype as string) then dat.currentacctamount1 
                      when cast(dat.accounttype2 as string) = cast(cti.subaccttype as string) then dat.currentacctamount2
                      when cast(dat.accounttype3 as string) = cast(cti.subaccttype as string) then dat.currentacctamount3
                      when cast(dat.accounttype4 as string) = cast(cti.subaccttype as string) then dat.currentacctamount4
                      when cast(dat.accounttype5 as string) = cast(cti.subaccttype as string) then dat.currentacctamount5
                      when cast(dat.accounttype6 as string) = cast(cti.subaccttype as string) then dat.currentacctamount6
                      when cast(dat.accounttype7 as string) = cast(cti.subaccttype as string) then dat.currentacctamount7
                      when cast(dat.accounttype8 as string) = cast(cti.subaccttype as string) then dat.currentacctamount8
                      when cast(dat.accounttype9 as string) = cast(cti.subaccttype as string) then dat.currentacctamount9
                      when cast(dat.accounttype10 as string) = cast(cti.subaccttype as string) then dat.currentacctamount10
                  end as decimal(38,4))
          end as sb_acct_blnc
 ,case when cat.measureid = 1   then 'Second'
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
 ,dat.file_id as fle_id
from DTPHTO.dwo_cbs_cdr_odata dat
left outer join (select distinct feeid, feeclass from DTPHTB.dim_cbs_feeid) cfe
on cfe.feeid = 0
left outer join(select subaccttype, offercode, chargeamt, used, chargingpartynumber, serialno, subsequence,row_num 
				from DTPHTB.dwr_chrg_tariff_info_dta 
				where data_date_p in(select distinct file_date_p
				                     from  DTPHTO.dwo_cbs_cdr_odata 
									 where file_date_p = '${DATE_DATE}') 
		    ) cti 
on dat.chargingpartynumber = cti.chargingpartynumber and 
     dat.serialno = cti.serialno and 
     dat.subsequence = cti.subsequence
left outer join (select distinct accounttype, measureid from DTPHTB.dim_cbs_account_type) cat
on cast(cti.subaccttype as string) = cast(cat.accounttype as string)
left outer join (select pack_code, max(effc_date), max(expr_date) from DTPHTB.dim_ccb_cs_pkpl_pcn where pack_code is not null group by pack_code) pcn 
on dat.primaryofferid = pcn.pack_code 
left join (select distinct skey_sub_id,msisdn_encr,start_date,end_date from DTPHTB.dwl_primary_msisdn_lkp)lkp 
on lkp.msisdn_encr = dat.chargingpartynumber 
and from_unixtime(unix_timestamp(dat.chargingtime, 'yyyyMMddHHmmss')) between lkp.start_date  and lkp.end_date
where dat.file_date_p = '${DATE_DATE}'
and dat.resultcode=0
;
" > $f_script
impala -f $f_script > $f_log 2>&1
