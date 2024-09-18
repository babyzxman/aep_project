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
,'REMARK';


select COALESCE(tm_key_day,'')  as tm_key_day
,COALESCE(metric_cd,'') as metric_cd
,COALESCE(metric_name,'') as metric_name
,COALESCE(TO_CHAR(ZEROIFNULL(metric_value),'FM99999999999990.0000'),'') as metric_value
,COALESCE(comp_cd,'') as comp_cd
,COALESCE(version,'') as version
,COALESCE(area_cd,'') as area_cd
,COALESCE(area_desc,'') as area_desc
,COALESCE(area_type,'') as area_type
,COALESCE(load_date,'') as load_date
,COALESCE(remark,'') as remark
from(
(
   select
   to_char(SNP.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010601' as metric_cd,
   'Postpaid 60DPD B2C : DTAC' as metric_name,
   count(case when SNP.ACTV_CITRINE_FLG = 'N' and SNP.CCB_STAT_CD in ('A','S') and SNP.SBSCRPN_CLASS_CD = 'N' then SNP.CURR_SBSCRPN_ID end) as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   'P' as area_cd,
   null as area_desc,
   'P' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   null as remark
   from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
   where 1=1
   and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
   and to_char(SNP.DT,'YYYYMMDD') = to_char((select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1),'YYYYMMDD')
   group by SNP.DT
)
UNION ALL
(
   select
   to_char(SNP.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010601' as metric_cd,
   'Postpaid 60DPD B2C : DTAC' as metric_name,
   count(case when SNP.ACTV_CITRINE_FLG = 'N' and SNP.CCB_STAT_CD in ('A','S') and SNP.SBSCRPN_CLASS_CD = 'N' then SNP.CURR_SBSCRPN_ID end) as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   CLSTR.T_ZONE_CD as area_cd,
   null as area_desc,
   'G' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   null as remark
   from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
   left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
   where 1=1
   and (CLSTR.T_ZONE_CD is not null and CLSTR.T_ZONE_CD <> '-1')
   and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
   and to_char(SNP.DT,'YYYYMMDD') = to_char((select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1),'YYYYMMDD')
   group by CLSTR.T_ZONE_CD, SNP.DT
)
UNION ALL
(
   select
   to_char(SNP.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010601' as metric_cd,
   'Postpaid 60DPD B2C : DTAC' as metric_name,
   count(case when SNP.ACTV_CITRINE_FLG = 'N' and SNP.CCB_STAT_CD in ('A','S') and SNP.SBSCRPN_CLASS_CD = 'N' then SNP.CURR_SBSCRPN_ID end) as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   CLSTR.T_HOP_CD as area_cd,
   null as area_desc,
   'H' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   null as remark
   from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
   left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
   where 1=1
   and (CLSTR.T_HOP_CD is not null and CLSTR.T_HOP_CD <> '-1')
   and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
   and to_char(SNP.DT,'YYYYMMDD') = to_char((select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1),'YYYYMMDD')
   group by CLSTR.T_HOP_CD, SNP.DT
)
UNION ALL
(
   select
   to_char(SNP.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010601' as metric_cd,
   'Postpaid 60DPD B2C : DTAC' as metric_name,
   count(case when SNP.ACTV_CITRINE_FLG = 'N' and SNP.CCB_STAT_CD in ('A','S') and SNP.SBSCRPN_CLASS_CD = 'N' then SNP.CURR_SBSCRPN_ID end) as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   CLSTR.T_CLSTR_CD as area_cd,
   null as area_desc,
   'HH' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   null as remark
   from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
   left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
   where 1=1
   and (CLSTR.T_CLSTR_CD is not null and CLSTR.T_CLSTR_CD <> '-1')
   and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
   and to_char(SNP.DT,'YYYYMMDD') = to_char((select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1),'YYYYMMDD')
   group by CLSTR.T_CLSTR_CD, SNP.DT
)
UNION ALL
(
   select
   to_char(SNP.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010601' as metric_cd,
   'Postpaid 60DPD B2C : DTAC' as metric_name,
   count(case when SNP.ACTV_CITRINE_FLG = 'N' and SNP.CCB_STAT_CD in ('A','S') and SNP.SBSCRPN_CLASS_CD = 'N' then SNP.CURR_SBSCRPN_ID end) as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD as area_cd,
   null as area_desc,
   'CCAA' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   null as remark
   from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
   left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
   where 1=1
   and substr(SNP.MOST_USED_PROVNC_CD,1,1) in ('0','1','2','3','4','5','6','7','8','9')
   and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
   and to_char(SNP.DT,'YYYYMMDD') = to_char((select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1),'YYYYMMDD')
   group by SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD, SNP.DT
)
UNION ALL
(
   select
   to_char(SNP.DT,'YYYYMMDD') as tm_key_day,
   'DB2S010601' as metric_cd,
   'Postpaid 60DPD B2C : DTAC' as metric_name,
   count(case when SNP.ACTV_CITRINE_FLG = 'N' and SNP.CCB_STAT_CD in ('A','S') and SNP.SBSCRPN_CLASS_CD = 'N' then SNP.CURR_SBSCRPN_ID end) as metric_value,
   'DTAC' as comp_cd,
   'A' as version,
   SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD||SNP.MOST_USED_TMBN_CD as area_cd,
   null as area_desc,
   'CCAATT' as area_type,
   to_char(sysdate,'YYYY-MM-DD HH24:MI:SS') as load_date,
   null as remark
   from DTPVTA.SNP_DAIL_SUBR_PROFL SNP
   left join DTPVTA.CLSTR_MAST CLSTR ON SNP.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD AND SNP.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD AND SNP.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
   where 1=1
   and substr(SNP.MOST_USED_PROVNC_CD,1,1) in ('0','1','2','3','4','5','6','7','8','9')
   and SNP.ACCT_TYPE_CD = 1 and SNP.ACCT_CLASS_CD = 'I'
   and to_char(SNP.DT,'YYYYMMDD') = to_char((select max(DT) from DTPVTA.SNP_DAIL_SUBR_PROFL where DT between sysdate-3 and sysdate-1),'YYYYMMDD')
   group by SNP.MOST_USED_PROVNC_CD||SNP.MOST_USED_AMPHUR_CD||SNP.MOST_USED_TMBN_CD, SNP.DT
))F
 ;