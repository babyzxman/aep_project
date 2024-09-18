select 'CMPNY'
,'YR'
,'MTH'
,'WK'
,'DT'
,'MNP_TYPE'
,'OPERATOR'
,'NUMBER_TYPE'
,'STATUS'
,'QTY';

select 
COALESCE(CMPNY,'') as CMPNY
,COALESCE(YR,'')  as YR
,COALESCE(MTH,'')  as MTH
,COALESCE(WK,'')  as WK
,COALESCE(DT,'') as DT
,COALESCE(MNP_TYPE,'') as MNP_TYPE
,COALESCE(OPERATOR,'') as OPERATOR
,COALESCE(NUMBER_TYPE,'') as NUMBER_TYPE
,COALESCE(STATUS,'') as STATUS
, COALESCE(TO_CHAR(ZEROIFNULL(QTY),'FM99999999999990'),'')as QTY
from (
(
select
'DTAC' as CMPNY,
'Y_'||to_char(BUSINESS_DATE,'YY') as YR,
'M_'||to_char(BUSINESS_DATE,'MM') as MTH,
'W_'||to_char(BUSINESS_DATE,'IW') as WK,
'D_'||to_char(BUSINESS_DATE,'DD') as DT,
'PORT-IN' as MNP_TYPE,
decode(DONOR_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER') as OPERATOR,
decode(TELP_TYPE,'TEL','POST',TELP_TYPE) as NUMBER_TYPE,
decode(SUBR_STTS,10,'SUCCESS',44,'REJECT',43,'CANCEL',SUBR_STTS) as STATUS,
count(CRM_ORDER_ID) as QTY
from DTPVTA.DAIL_MNP_PORTIN_TRAN
where 1=1
and to_char(BUSINESS_DATE,'YYYYMMDD') between to_char(trunc(sysdate-1,'month'),'YYYYMMDD') and to_char(sysdate-1,'YYYYMMDD')
and SUBR_STTS in ('10','43','44')
group by 'Y_'||to_char(BUSINESS_DATE,'YY'), 'M_'||to_char(BUSINESS_DATE,'MM'), 'W_'||to_char(BUSINESS_DATE,'IW'), to_char(BUSINESS_DATE,'DD'),
decode(DONOR_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER'),
decode(TELP_TYPE,'TEL','POST',TELP_TYPE),
decode(SUBR_STTS,10,'SUCCESS',44,'REJECT',43,'CANCEL',SUBR_STTS)
)
UNION ALL
(
select
'DTAC' as CMPNY,
'Y_'||to_char(BUSINESS_DATE,'YY') as YR,
'M_'||to_char(BUSINESS_DATE,'MM') as MTH,
'W_'||to_char(BUSINESS_DATE,'IW') as WK,
'D_'||to_char(BUSINESS_DATE,'DD') as DT,
'PORT-OUT' as MNP_TYPE,
decode(RECP_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER') as OPERATOR,
decode(TELP_TYPE,'TEL','POST',TELP_TYPE) as NUMBER_TYPE,
decode(SUBR_STTS,17,'SUCCESS',44,'REJECT',43,'CANCEL',SUBR_STTS) as STATUS,
count(1) as QTY
from DTPVTA.DAIL_MNP_PORTOUT_TRAN
where 1=1
and to_char(BUSINESS_DATE,'YYYYMMDD') between to_char(trunc(sysdate-1,'month'),'YYYYMMDD') and to_char(sysdate-1,'YYYYMMDD')
and SUBR_STTS in ('17','43','44')
group by 'Y_'||to_char(BUSINESS_DATE,'YY'), 'M_'||to_char(BUSINESS_DATE,'MM'), 'W_'||to_char(BUSINESS_DATE,'IW'), to_char(BUSINESS_DATE,'DD'),
decode(RECP_OPTR_CODE,'06','TRUE','02','OTHER','03','AIS','07','OTHER','OTHER'),
decode(TELP_TYPE,'TEL','POST',TELP_TYPE),
decode(SUBR_STTS,17,'SUCCESS',44,'REJECT',43,'CANCEL',SUBR_STTS)
))F

;