select 'CMPNY'
,'YR'
,'MTH'
,'WK'
,'DT'
,'MNP_TYPE'
,'OPERATOR'
,'REJECT_CODE'
,'QTY';


select COALESCE(CMPNY,'')as CMPNY
,COALESCE(YR,'')as YR
,COALESCE(MTH,'')as MTH 
,COALESCE(WK,'')as WK
,COALESCE(DT,'')as DT
,COALESCE(MNP_TYPE,'')as MNP_TYPE
,COALESCE(OPERATOR,'')as OPERATOR
,COALESCE(REJECT_CODE,'')as REJECT_CODE
,COALESCE(TO_CHAR(ZEROIFNULL(QTY),'FM99999999999990'),'')as QTY 
from (
(
select
'DTAC' as CMPNY,
'Y_'||to_char(BUSINESS_DATE,'YY') as YR,
'M_'||to_char(BUSINESS_DATE,'MM') as MTH,
'W_'||to_char(BUSINESS_DATE,'IW') as WK,
'D_'||to_char(BUSINESS_DATE,'DD') as DT,
'PORT-IN' as MNP_TYPE,
decode(DONOR_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER')||' ('||decode(TELP_TYPE,'TEL','POST',TELP_TYPE)||')' as OPERATOR,
case when instr(CLH_RESN_CODE,',') > 1 then 'Multi' else CLH_RESN_CODE end as REJECT_CODE,
count(CRM_ORDER_ID) as QTY
from DTPVTA.DAIL_MNP_PORTIN_TRAN
where 1=1
and to_char(BUSINESS_DATE,'YYYYMMDD') between to_char(trunc(sysdate-1,'month'),'YYYYMMDD') and to_char(sysdate-1,'YYYYMMDD')
and SUBR_STTS = '44'
group by 'Y_'||to_char(BUSINESS_DATE,'YY'), 'M_'||to_char(BUSINESS_DATE,'MM'), 'W_'||to_char(BUSINESS_DATE,'IW'), to_char(BUSINESS_DATE,'DD'),
decode(DONOR_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER')||' ('||decode(TELP_TYPE,'TEL','POST',TELP_TYPE)||')',
case when instr(CLH_RESN_CODE,',') > 1 then 'Multi' else CLH_RESN_CODE end
)
UNION ALL
(
select
'DTAC' as CMPNY,
'Y_'||to_char(BUSINESS_DATE,'YY') as YR,
'M_'||to_char(BUSINESS_DATE,'MM') as MTH,
'W_'||to_char(BUSINESS_DATE,'IW') as WK,
'D_'||to_char(BUSINESS_DATE,'DD') as DT,'PORT-OUT' as MNP_TYPE,
decode(RECP_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER')||' ('||decode(TELP_TYPE,'TEL','POST',TELP_TYPE)||')' as OPERATOR,
case when instr(CLH_RESN_CODE,',') > 1 then 'Multi' else CLH_RESN_CODE end as REJECT_CODE,
count(1) as QTY
from DTPVTA.DAIL_MNP_PORTOUT_TRAN
where 1=1
and to_char(BUSINESS_DATE,'YYYYMMDD') between to_char(trunc(sysdate-1,'month'),'YYYYMMDD') and to_char(sysdate-1,'YYYYMMDD')
and SUBR_STTS = '44'
group by 'Y_'||to_char(BUSINESS_DATE,'YY'), 'M_'||to_char(BUSINESS_DATE,'MM'), 'W_'||to_char(BUSINESS_DATE,'IW'), to_char(BUSINESS_DATE,'DD'),
decode(RECP_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER')||' ('||decode(TELP_TYPE,'TEL','POST',TELP_TYPE)||')',
case when instr(CLH_RESN_CODE,',') > 1 then 'Multi' else CLH_RESN_CODE end
))F

;