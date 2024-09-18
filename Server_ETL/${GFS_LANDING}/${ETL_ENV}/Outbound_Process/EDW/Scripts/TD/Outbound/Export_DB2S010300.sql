select 'TM_KEY_DAY'
,'METRIC_CD'
,'METRIC_NAME'
,'METRIC_VALUE'
,'COMP_CD'
,'VERSION'
,'AREA_CD'
,'AREA_DESC'
,'AREA_TYPE'
,'LOAD_DATE'
,'REMARK'
;


select COALESCE(tm_key_day,'')  as tm_key_day
,COALESCE(metric_cd,'') as metric_cd
,COALESCE(metric_name,'') as metric_name
,COALESCE(TO_CHAR(ZEROIFNULL(metric_value),'FM99999999999990.0000'),'')
,COALESCE(comp_cd,'') as comp_cd
,COALESCE(version,'') as version
,COALESCE(area_cd,'') as area_cd
,COALESCE(area_desc,'') as area_desc
,COALESCE(area_type,'') as area_type
,COALESCE(load_date,'') as load_date
,COALESCE(remark,'') as remark
FROM(
(
   select 
   to_char(A.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010300' as metric_cd,
   'Postpaid Churn Rate B2C : DTAC' as metric_name,
   case when nvl(A.SUBS,0)+nvl(B.SUBS,0) > 0 then round(((C.VOLUNTARY+C.INVOLUNTARY)/round((A.SUBS+B.SUBS)/2, 0))*100,4) end as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   A.ORGID as area_cd,
   null as area_desc,
   'P' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   '('||C.VOLUNTARY||' + '||C.INVOLUNTARY||') / (('||B.SUBS||' + '||A.SUBS||')/2)' as remark
   from
   (
      select
      'P' as ORGID, SNP.DT, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      where to_char(SNP.DT,'YYYYMMDD') = to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by SNP.DT
   ) A
   left join
   (
      select
      'P' as ORGID, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      where to_char(SNP.DT,'YYYYMMDD') = to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
   ) B
   on A.ORGID = B.ORGID
   left join
   (
      select 'P' as ORGID,
      sum(NET.CLSE_CHURN)+sum(NET.PORT_OUT)+sum(NET.PO2PP) as VOLUNTARY,
      sum(NET.FRC_CHURN) as INVOLUNTARY
      from DTPVTA.CLSTR_DAIL_NET_ADD NET
      where to_char(NET.DAY_ID,'YYYYMMDD') between to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD') and to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and NET.ACCT_TYPE_CD = 1 and NET.ACCT_CLASS_CD = 'I'
   ) C
   on A.ORGID = C.ORGID
)
UNION ALL
(
   select
   to_char(A.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010300' as metric_cd,
   'Postpaid Churn Rate B2C : DTAC' as metric_name,
   case when nvl(A.SUBS,0)+nvl(B.SUBS,0) > 0 then round(((C.VOLUNTARY+C.INVOLUNTARY)/round((A.SUBS+B.SUBS)/2, 0))*100,4) end as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   A.ORGID as area_cd,
   null as area_desc,
   'G' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   '('||C.VOLUNTARY||' + '||C.INVOLUNTARY||') / (('||B.SUBS||' + '||A.SUBS||')/2)' as remark
   from
   (
      select 
      CLSTR.T_ZONE_CD as ORGID, SNP.DT, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
      where to_char(SNP.DT,'YYYYMMDD') = to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_ZONE_CD, SNP.DT
   ) A
   left join
   (
      select 
      CLSTR.T_ZONE_CD as ORGID, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
      where to_char(SNP.DT,'YYYYMMDD') = to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_ZONE_CD
   ) B
   on A.ORGID = B.ORGID
   left join
   (
      select 
      CLSTR.T_ZONE_CD as ORGID,
      sum(NET.CLSE_CHURN)+sum(NET.PORT_OUT)+sum(NET.PO2PP) as VOLUNTARY,
      sum(NET.FRC_CHURN) as INVOLUNTARY
      from DTPVTA.CLSTR_DAIL_NET_ADD NET
      left join DTPVTA.CLSTR_MAST CLSTR ON NET.PROVNC_CD = CLSTR.PROVINCE_CD AND NET.AMPHUR_CD = CLSTR.AMPHUR_CD AND NET.TMBN_CD = CLSTR.TUMBON_CD
      where to_char(NET.DAY_ID,'YYYYMMDD') between to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD') and to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and NET.ACCT_TYPE_CD = 1 and NET.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_ZONE_CD
   ) C
   on A.ORGID = C.ORGID
   where A.ORGID is not null and A.ORGID <> '-1'
)
UNION ALL
(
   select 
   to_char(A.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010300' as metric_cd,
   'Postpaid Churn Rate B2C : DTAC' as metric_name,
   case when nvl(A.SUBS,0)+nvl(B.SUBS,0) > 0 then round(((C.VOLUNTARY+C.INVOLUNTARY)/round((A.SUBS+B.SUBS)/2, 0))*100,4) end as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   A.ORGID as area_cd,
   null as area_desc,
   'H' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   '('||C.VOLUNTARY||' + '||C.INVOLUNTARY||') / (('||B.SUBS||' + '||A.SUBS||')/2)' as remark
   from
   (
      select 
      CLSTR.T_HOP_CD as ORGID, SNP.DT, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
      where to_char(SNP.DT,'YYYYMMDD') = to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_HOP_CD, SNP.DT
   ) A
   left join
   (
      select 
      CLSTR.T_HOP_CD as ORGID, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
      where to_char(SNP.DT,'YYYYMMDD') = to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_HOP_CD
   ) B
   on A.ORGID = B.ORGID
   left join
   (
      select 
      CLSTR.T_HOP_CD as ORGID,
      sum(NET.CLSE_CHURN)+sum(NET.PORT_OUT)+sum(NET.PO2PP) as VOLUNTARY,
      sum(NET.FRC_CHURN) as INVOLUNTARY
      from DTPVTA.CLSTR_DAIL_NET_ADD NET
      left join DTPVTA.CLSTR_MAST CLSTR ON NET.PROVNC_CD = CLSTR.PROVINCE_CD AND NET.AMPHUR_CD = CLSTR.AMPHUR_CD AND NET.TMBN_CD = CLSTR.TUMBON_CD
      where to_char(NET.DAY_ID,'YYYYMMDD') between to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD') and to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and NET.ACCT_TYPE_CD = 1 and NET.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_HOP_CD
   ) C
   on A.ORGID = C.ORGID
   where A.ORGID is not null and A.ORGID <> '-1'
)
UNION ALL
(
   select 
   to_char(A.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010300' as metric_cd,
   'Postpaid Churn Rate B2C : DTAC' as metric_name,
   case when nvl(A.SUBS,0)+nvl(B.SUBS,0) > 0 then round(((C.VOLUNTARY+C.INVOLUNTARY)/round((A.SUBS+B.SUBS)/2, 0))*100,4) end as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   A.ORGID as area_cd,
   null as area_desc,
   'HH' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   '('||C.VOLUNTARY||' + '||C.INVOLUNTARY||') / (('||B.SUBS||' + '||A.SUBS||')/2)' as remark
   from
   (
      select 
      CLSTR.T_CLSTR_CD as ORGID, SNP.DT, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
      where to_char(SNP.DT,'YYYYMMDD') = to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_CLSTR_CD, SNP.DT
   ) A
   left join
   (
      select 
      CLSTR.T_CLSTR_CD as ORGID, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
      where to_char(SNP.DT,'YYYYMMDD') = to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_CLSTR_CD
   ) B
   on A.ORGID = B.ORGID
   left join
   (
      select 
      CLSTR.T_CLSTR_CD as ORGID,
      sum(NET.CLSE_CHURN)+sum(NET.PORT_OUT)+sum(NET.PO2PP) as VOLUNTARY,
      sum(NET.FRC_CHURN) as INVOLUNTARY
      from DTPVTA.CLSTR_DAIL_NET_ADD NET
      left join DTPVTA.CLSTR_MAST CLSTR ON NET.PROVNC_CD = CLSTR.PROVINCE_CD AND NET.AMPHUR_CD = CLSTR.AMPHUR_CD AND NET.TMBN_CD = CLSTR.TUMBON_CD
      where to_char(NET.DAY_ID,'YYYYMMDD') between to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD') and to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and NET.ACCT_TYPE_CD = 1 and NET.ACCT_CLASS_CD = 'I'
      group by CLSTR.T_CLSTR_CD
   ) C
   on A.ORGID = C.ORGID
   where A.ORGID is not null and A.ORGID <> '-1'
)
UNION ALL
(
   select 
   to_char(A.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010300' as metric_cd,
   'Postpaid Churn Rate B2C : DTAC' as metric_name,
   case when nvl(A.SUBS,0)+nvl(B.SUBS,0) > 0 then round(((C.VOLUNTARY+C.INVOLUNTARY)/round((A.SUBS+B.SUBS)/2, 0))*100,4) end as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   A.ORGID as area_cd,
   null as area_desc,
   'CCAA' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   '('||C.VOLUNTARY||' + '||C.INVOLUNTARY||') / (('||B.SUBS||' + '||A.SUBS||')/2)' as remark
   from
   (
      select 
      SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD as ORGID, SNP.DT, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      where to_char(SNP.DT,'YYYYMMDD') = to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD, SNP.DT
   ) A
   left join
   (
      select 
      SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD as ORGID, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      where to_char(SNP.DT,'YYYYMMDD') = to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD
   ) B
   on A.ORGID = B.ORGID
   left join
   (
      select 
      NET.PROVNC_CD||NET.AMPHUR_CD as ORGID,
      sum(NET.CLSE_CHURN)+sum(NET.PORT_OUT)+sum(NET.PO2PP) as VOLUNTARY,
      sum(NET.FRC_CHURN) as INVOLUNTARY
      from DTPVTA.CLSTR_DAIL_NET_ADD NET
      where to_char(NET.DAY_ID,'YYYYMMDD') between to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD') and to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and NET.ACCT_TYPE_CD = 1 and NET.ACCT_CLASS_CD = 'I'
      group by NET.PROVNC_CD||NET.AMPHUR_CD
   ) C
   on A.ORGID = C.ORGID
   where substr(A.ORGID,1,1) in ('0','1','2','3','4','5','6','7','8','9')
)
UNION ALL
(
   select 
   to_char(A.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010300' as metric_cd,
   'Postpaid Churn Rate B2C : DTAC' as metric_name,
   case when nvl(A.SUBS,0)+nvl(B.SUBS,0) > 0 then round(((C.VOLUNTARY+C.INVOLUNTARY)/round((A.SUBS+B.SUBS)/2, 0))*100,4) end as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   A.ORGID as area_cd,
   null as area_desc,
   'CCAATT' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   '('||C.VOLUNTARY||' + '||C.INVOLUNTARY||') / (('||B.SUBS||' + '||A.SUBS||')/2)' as remark
   from
   (
      select 
      SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD||SNP.MOST_USED_TMBN_CD as ORGID, SNP.DT, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      where to_char(SNP.DT,'YYYYMMDD') = to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD||SNP.MOST_USED_TMBN_CD, SNP.DT
   ) A
   left join
   (
      select 
      SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD||SNP.MOST_USED_TMBN_CD as ORGID, count(case when ACTV_CITRINE_FLG = 'Y' then CURR_SBSCRPN_ID end) as SUBS
      from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
      where to_char(SNP.DT,'YYYYMMDD') = to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD')
      and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
      group by SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD||SNP.MOST_USED_TMBN_CD
   ) B
   on A.ORGID = B.ORGID
   left join
   (
      select 
      NET.PROVNC_CD||NET.AMPHUR_CD||NET.TMBN_CD as ORGID,
      sum(NET.CLSE_CHURN)+sum(NET.PORT_OUT)+sum(NET.PO2PP) as VOLUNTARY,
      sum(NET.FRC_CHURN) as INVOLUNTARY
      from DTPVTA.CLSTR_DAIL_NET_ADD NET
      where to_char(NET.DAY_ID,'YYYYMMDD') between to_char(add_months((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),-1)+1,'YYYYMMDD') and to_char((select least((select max(DAY_ID) FROM DTPVTA.CLSTR_DAIL_NET_ADD where DAY_ID between sysdate-3 and sysdate-1),(select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1)) from DUAL),'YYYYMMDD')
      and NET.ACCT_TYPE_CD = 1 and NET.ACCT_CLASS_CD = 'I'
      group by NET.PROVNC_CD||NET.AMPHUR_CD||NET.TMBN_CD
   ) C
   on A.ORGID = C.ORGID
   where substr(A.ORGID,1,1) in ('0','1','2','3','4','5','6','7','8','9')
))F
 ;