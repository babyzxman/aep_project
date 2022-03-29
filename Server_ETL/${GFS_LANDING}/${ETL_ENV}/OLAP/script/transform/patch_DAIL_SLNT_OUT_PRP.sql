select count(*) total_records,
count(distinct A.SBSCRPN_ID) total_sub,
sum(case when coalesce(B.SBSCRPN_END_DT,'1999-12-31 23:59:59') = '9999-12-31 23:59:59'  then 1 else 0 end) active_sub,
sum(case when coalesce(B.SBSCRPN_END_DT,'1999-12-31 23:59:59') <> '9999-12-31 23:59:59'  then 1 else 0 end) terminated_sub,
min(B.SBSCRPN_END_DT) SBSCRPN_END_DT
from DTPVTA.DAIL_SLNT_OUT_PRP A
left join DTPVTA.SBSCRPN_LOGIC B
on A.SBSCRPN_ID = B.CURR_SBSCRPN_ID
and A.ACCT_ID = B.ACCT_ID 
where A.day_id = CAST('${data_dt}' AS date) 
and coalesce(B.SBSCRPN_END_DT,'1999-12-31 23:59:59') >= add_months(CAST('20200701' AS date), -15)
;
