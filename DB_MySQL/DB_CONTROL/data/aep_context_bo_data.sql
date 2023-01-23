UPDATE ${DB_CONTROL}.aep_context_bo
SET region='BKK', ctxarea='Business_Object', ctxjob='EDW_RTS_AFARI128', ctxkey='stgqry1', ctxval='
insert into ~SCHEMAVR~.EDW_RTS_AFARI128
SELECT
  ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.MNTH_ID AS MNTH_ID ,
  ~SCHEMAVA~.MAST_DMS_PROD.PROD_SKU_CD AS PROD_SKU_CD,
  ~SCHEMAVA~.MAST_DMS_PROD.PROD_SKU_NM AS PROD_SKU_NM,
  ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.OPEX_TYPE AS OPEX_TYPE ,
  ~SCHEMAVA~.MAST_SPCL_SIM_TYPE.FLAG AS FLAG,
  ~SCHEMAVA~.MAST_SPCL_SIM_TYPE.FLAG_TYPE AS FLAG_TYPE,
  ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.SIM_PRICE AS SIM_PRICE,
  ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.SELL_PRICE AS SELL_PRICE,
  ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.TAX_RATE AS TAX_RATE,
  ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.ORG_NM AS ORG_NM,
  sum(COALESCE(~SCHEMAVA~.MNTH_SPCL_SIM_SUM.NO_OF_SELL_SIM,0)-COALESCE(~SCHEMAVA~.MNTH_SPCL_SIM_SUM.NO_OF_CNCL_SIM,0)) AS no_of_sell_sim,
  sum(~SCHEMAVA~.MNTH_SPCL_SIM_SUM.NO_OF_ACTV_SIM)AS NO_OF_ACTV_SIM,
  sum(~SCHEMAVA~.MNTH_SPCL_SIM_SUM.NO_OF_EXPR_SIM)AS NO_OF_EXPR_SIM,
  sum(~SCHEMAVA~.MNTH_SPCL_SIM_SUM.PREV_BAL) AS PREV_BAL,
  sum(~SCHEMAVA~.MNTH_SPCL_SIM_SUM.CURR_BAL) AS CURR_BAL,
  CURRENT_DATE as load_date,
  ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.MNTH_ID as data_date
FROM
  ~SCHEMAVA~.MAST_DMS_PROD RIGHT JOIN ~SCHEMAVA~.MNTH_SPCL_SIM_SUM ON ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.PART_CODE=~SCHEMAVA~.MAST_DMS_PROD.PROD_SKU_CD
     LEFT JOIN ~SCHEMAVA~.MAST_SPCL_SIM_TYPE ON ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.SIM_TYPE=~SCHEMAVA~.MAST_SPCL_SIM_TYPE.FLAG
WHERE
   ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.ORG_NM  = ''DTN''
   AND ~SCHEMAVA~.MNTH_SPCL_SIM_SUM.MNTH_ID =to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
GROUP BY 
 1,2,3,4,5,6,7,8,9,10
', remarks='step 1'
WHERE id=21596;
UPDATE ${DB_CONTROL}.aep_context_bo
SET region='BKK', ctxarea='Business_Object', ctxjob='EDW_RTS_AFARI128', ctxkey='stgqry2', ctxval='
insert into ~SCHEMAVR~.EDW_RTS_AFARI128_INCL_VAT_RPT
select 
ROW_NUMBER() over (order by mnth_id,sim_type,SELL_ORD,decode(row_type,''T'',1,2),sell) as seq_no
,mnth_id,sim_type,part_code,sell
,case when tax_rate =0 and SOURCE_NM =''Opex'' then '' - Vat0''
	when tax_rate =0 and SOURCE_NM =''No Opex'' then '' - Vat0_no opex''
else '''' end as tax_desc	
,DISCOUNT,bf_Available,no_of_sell_sim,Activation
,Expire,CF_Available,row_type,SOURCE_NM,load_date,sim_type_desc,sell_ord,DATA_DATE
from (
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
sell_price as sell,
TAX_RATE,
SIM_PRICE - SELL_PRICE AS DISCOUNT,
prev_bal as bf_Available,
no_of_sell_sim,
NO_OF_ACTV_SIM as Activation,
NO_OF_EXPR_SIM as Expire,
CURR_BAL as CF_Available,
''D'' as row_type,
''Opex'' as SOURCE_NM,
CURRENT_DATE as load_date,
flag_type as sim_type_desc,
SIM_PRICE as sell_ord,
DATA_DATE
from ~SCHEMAVR~.EDW_RTS_AFARI128 
-- where prod_sku_cd  NOT IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
where OPEX_TYPE = ''Opex''
and flag is not null
AND mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
union all
select mnth_id,sim_type,part_code,sell,null as tax_rate,NULL AS DISCOUNT,
sum(bf_Available) as bf_Available,sum(no_of_sell_sim)as no_of_sell_sim,
sum(Activation),sum(Expire),sum(CF_Available),
''T'' as row_type,SOURCE_NM,load_date,sim_type_desc,sell_ord,DATA_DATE
from (
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
sim_price as sell,
prev_bal as bf_Available,
no_of_sell_sim,
NO_OF_ACTV_SIM as Activation,
NO_OF_EXPR_SIM as Expire,
CURR_BAL as CF_Available,
''Opex'' as SOURCE_NM,
CURRENT_DATE as load_date,
flag_type as sim_type_desc,
sim_price as sell_ord,
DATA_DATE
from ~SCHEMAVR~.EDW_RTS_AFARI128
-- where prod_sku_cd  NOT IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
where OPEX_TYPE = ''Opex''
and flag is not null
AND mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
)a
group by mnth_id,sim_type,part_code,SOURCE_NM,a.sell,a.load_date,a.sim_type_desc,a.sell_ord,a.DATA_DATE
union all
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
sell_price as sell,
tax_rate,
SIM_PRICE - SELL_PRICE AS DISCOUNT,
prev_bal as bf_Available,
no_of_sell_sim,
NO_OF_ACTV_SIM as Activation,
NO_OF_EXPR_SIM as Expire,
CURR_BAL as CF_Available,
''D'' as row_type,
''No Opex'' as SOURCE_NM,
CURRENT_DATE as load_date,
flag_type as sim_type_desc,
SIM_PRICE as sell_ord,
DATA_DATE
from ~SCHEMAVR~.EDW_RTS_AFARI128 
-- where prod_sku_cd  IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
-- and flag is not null
where OPEX_TYPE = ''No Opex''
AND  mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
union all
select mnth_id,sim_type,part_code,sell,null as tax_rate,NULL AS DISCOUNT,
sum(bf_Available) as bf_Available,sum(no_of_sell_sim)as no_of_sell_sim,
sum(Activation),sum(Expire),sum(CF_Available),
''T'' as row_type,SOURCE_NM,load_date,sim_type_desc,sell_ord,DATA_DATE
from (
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
sim_price as sell,
prev_bal as bf_Available,
no_of_sell_sim,
NO_OF_ACTV_SIM as Activation,
NO_OF_EXPR_SIM as Expire,
CURR_BAL as CF_Available,
''No Opex'' as SOURCE_NM,
CURRENT_DATE as load_date,
flag_type as sim_type_desc,
SIM_PRICE as sell_ord,
DATA_DATE
from ~SCHEMAVR~.EDW_RTS_AFARI128
-- where prod_sku_cd  IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
-- and flag is not null
where OPEX_TYPE = ''No Opex''
AND mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
)b
group by mnth_id,sim_type,part_code,SOURCE_NM,b.sell,b.load_date,b.sim_type_desc,b.sell_ord,B.DATA_DATE
)c
', remarks='step 2'
WHERE id=21597;
UPDATE ${DB_CONTROL}.aep_context_bo
SET region='BKK', ctxarea='Business_Object', ctxjob='EDW_RTS_AFARI128', ctxkey='stgqry3', ctxval='
insert into ~SCHEMAVR~.EDW_RTS_AFARI128_EXCL_VAT_RPT
select 
ROW_NUMBER() over ( order by mnth_id,sim_type,SELL_ORD,decode(row_type,''T'',1,2),sell_with_vat) as seq_no
,mnth_id,sim_type,part_code,sell
,case when tax_rate =0 and SOURCE_NM =''Opex'' then '' - Vat0''
	  when tax_rate =0 and SOURCE_NM =''No Opex'' then '' - Vat0_no opex''
else '''' end as tax_desc	
,DISCOUNT,rev_bf_available,rev_no_of_sell_sim,REV_Activation,REV_Expire
,REV_CF_Available,cost_bf_available,cost_no_of_sell_sim,cost_Activation,cost_Expire,cost_CF_Available,row_type,SOURCE_NM
,load_date,sim_type_desc,sell_ord,DATA_DATE
from 
(
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
CASE WHEN TAX_RATE=0 THEN sell_price ELSE round(SELL_PRICE*(100/107),2)
END as sell,
sell_price as sell_with_vat,
TAX_RATE,
CASE WHEN TAX_RATE=0 THEN round(SIM_PRICE*(100/107),4) - SELL_PRICE
ELSE round(SIM_PRICE*(100/107),2) - round(SELL_PRICE*(100/107),2)
END AS DISCOUNT,
prev_bal*round(SIM_PRICE*(100/107),2) as rev_bf_available,
no_of_sell_sim*round(SIM_PRICE*(100/107),2) AS rev_no_of_sell_sim,
NO_OF_ACTV_SIM*round(SIM_PRICE*(100/107),2)as REV_Activation,
NO_OF_EXPR_SIM*round(SIM_PRICE*(100/107),2) as REV_Expire,
CURR_BAL*round(SIM_PRICE*(100/107),2) as REV_CF_Available,
CASE WHEN TAX_RATE=0 THEN prev_bal * (round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else prev_bal * (round(SIM_PRICE*(100/107),2)- round(SELL_PRICE*(100/107),2)) end as cost_bf_available,
CASE WHEN TAX_RATE=0 THEN no_of_sell_sim * (round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else no_of_sell_sim * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_no_of_sell_sim,
CASE WHEN TAX_RATE=0 THEN NO_OF_ACTV_SIM * (round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_ACTV_SIM * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Activation,
CASE WHEN TAX_RATE=0 THEN NO_OF_EXPR_SIM * (round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_EXPR_SIM * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Expire,
CASE WHEN TAX_RATE=0 THEN CURR_BAL *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else CURR_BAL *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_CF_Available,
''D'' as row_type,
''Opex'' as SOURCE_NM,
CURRENT_DATE as load_date
,flag_type as sim_type_desc
,round(sim_price*(100/107),4) as sell_ord,
DATA_DATE
from ~SCHEMAVR~.EDW_RTS_AFARI128
-- where prod_sku_cd  NOT IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
where OPEX_TYPE = ''Opex''
and flag is not null
AND mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
union all
select mnth_id,sim_type,part_code,a.sell,null as sell_with_vat,
null as tax_rate,
null as DISCOUNT,
sum (rev_bf_available) as rev_bf_available,
sum(rev_no_of_sell_sim) as rev_no_of_sell_sim,
sum(REV_Activation) as REV_Activation,
sum(REV_Expire) as REV_Expire,
sum(REV_CF_Available) as REV_CF_Available,
sum(cost_bf_available) as cost_bf_available,
sum(cost_no_of_sell_sim) as cost_no_of_sell_sim,
sum(cost_Activation) as cost_Activation,
sum(cost_Expire) as cost_Expire,
sum(cost_cf_available) as cost_cf_available,
''T'' as row_type,
source_nm,load_date,sim_type_desc,sell_ord,DATA_DATE
from(
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
round(sim_price*(100/107),2) as sell,
prev_bal*round(SIM_PRICE*(100/107),2) as rev_bf_available,
no_of_sell_sim*round(SIM_PRICE*(100/107),2) AS rev_no_of_sell_sim,
NO_OF_ACTV_SIM*round(SIM_PRICE*(100/107),2)as REV_Activation,
NO_OF_EXPR_SIM*round(SIM_PRICE*(100/107),2) as REV_Expire,
CURR_BAL*round(SIM_PRICE*(100/107),2) as REV_CF_Available,
CASE WHEN TAX_RATE=0 THEN prev_bal *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else prev_bal * (round(SIM_PRICE*(100/107),2)- round(SELL_PRICE*(100/107),2)) end as cost_bf_available,
CASE WHEN TAX_RATE=0 THEN no_of_sell_sim * (round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else no_of_sell_sim * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_no_of_sell_sim,
CASE WHEN TAX_RATE=0 THEN NO_OF_ACTV_SIM *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_ACTV_SIM *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Activation,
CASE WHEN TAX_RATE=0 THEN NO_OF_EXPR_SIM *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_EXPR_SIM *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Expire,
CASE WHEN TAX_RATE=0 THEN CURR_BAL *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else CURR_BAL * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_CF_Available,
''Opex'' as SOURCE_NM,
CURRENT_DATE as load_date
,flag_type as sim_type_desc
,round(sim_price*(100/107),4) as sell_ord
,DATA_DATE
from ~SCHEMAVR~.EDW_RTS_AFARI128
-- where prod_sku_cd  NOT IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
where OPEX_TYPE = ''Opex''
and flag is not null
AND mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
)a
group by  mnth_id,sim_type,part_code,source_nm,a.sell,a.load_date,a.sim_type_desc,a.sell_ord,a.data_date
union all
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
CASE WHEN TAX_RATE=0 THEN sell_price ELSE round(SELL_PRICE*(100/107),2)
END as sell,sell_price as sell_with_vat,
tax_rate,
CASE WHEN TAX_RATE=0 THEN round(SIM_PRICE*(100/107),2) - SELL_PRICE
ELSE round(SIM_PRICE*(100/107),2) - round(SELL_PRICE*(100/107),2)
END AS DISCOUNT,
prev_bal*round(SIM_PRICE*(100/107),2) as rev_bf_available,
no_of_sell_sim*round(SIM_PRICE*(100/107),2) AS rev_no_of_sell_sim,
NO_OF_ACTV_SIM*round(SIM_PRICE*(100/107),2)as REV_Activation,
NO_OF_EXPR_SIM*round(SIM_PRICE*(100/107),2) as REV_Expire,
CURR_BAL*round(SIM_PRICE*(100/107),2) as REV_CF_Available,
CASE WHEN TAX_RATE=0 THEN prev_bal *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else prev_bal * (round(SIM_PRICE*(100/107),2)- round(SELL_PRICE*(100/107),2))end as cost_bf_available,
CASE WHEN TAX_RATE=0 THEN no_of_sell_sim *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else no_of_sell_sim * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_no_of_sell_sim,
CASE WHEN TAX_RATE=0 THEN NO_OF_ACTV_SIM * (round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_ACTV_SIM * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Activation,
CASE WHEN TAX_RATE=0 THEN NO_OF_EXPR_SIM *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_EXPR_SIM * (round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Expire,
CASE WHEN TAX_RATE=0 THEN CURR_BAL *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else CURR_BAL *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_CF_Available,
''D'' as row_type,
''No Opex'' as SOURCE_NM,
CURRENT_DATE as load_date
,flag_type as sim_type_desc
,trunc(sim_price*(100/107),4) as sell_ord
,data_date
from ~SCHEMAVR~.EDW_RTS_AFARI128
-- where prod_sku_cd IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
--and flag is not null
where OPEX_TYPE = ''No Opex''
AND mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
union all
select mnth_id,sim_type,part_code,c.sell,null as sell_with_vat,
null as tax_rate,
null as DISCOUNT,
sum (rev_bf_available) as rev_bf_available,
sum(rev_no_of_sell_sim) as rev_no_of_sell_sim,
sum(REV_Activation) as REV_Activation,
sum(REV_Expire) as REV_Expire,
sum(REV_CF_Available) as REV_CF_Available,
sum(cost_bf_available) as cost_bf_available,
sum(cost_no_of_sell_sim) as cost_no_of_sell_sim,
sum(cost_Activation) as cost_Activation,
sum(cost_Expire) as cost_Expire,
sum(cost_cf_available) as cost_cf_available,
''T'' as row_type,
source_nm,load_date,sim_type_desc,sell_ord,data_date
from(
select mnth_id,
flag as sim_type,
prod_sku_cd ||'' ''||PROD_SKU_NM as part_code,
round(sim_price*(100/107),2) as sell,
prev_bal*round(SIM_PRICE*(100/107),2) as rev_bf_available,
no_of_sell_sim*round(SIM_PRICE*(100/107),2) AS rev_no_of_sell_sim,
NO_OF_ACTV_SIM*round(SIM_PRICE*(100/107),2)as REV_Activation,
NO_OF_EXPR_SIM*round(SIM_PRICE*(100/107),2) as REV_Expire,
CURR_BAL*round(SIM_PRICE*(100/107),2) as REV_CF_Available,
CASE WHEN TAX_RATE=0 THEN prev_bal *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else prev_bal *(round(SIM_PRICE*(100/107),2)- round(SELL_PRICE*(100/107),2)) end as cost_bf_available,
CASE WHEN TAX_RATE=0 THEN no_of_sell_sim *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else no_of_sell_sim *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_no_of_sell_sim,
CASE WHEN TAX_RATE=0 THEN NO_OF_ACTV_SIM *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_ACTV_SIM *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Activation,
CASE WHEN TAX_RATE=0 THEN NO_OF_EXPR_SIM *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else NO_OF_EXPR_SIM *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_Expire,
CASE WHEN TAX_RATE=0 THEN CURR_BAL *(round(SIM_PRICE*(100/107),2) - SELL_PRICE)
else CURR_BAL *(round(SIM_PRICE*(100/107),2)-round(SELL_PRICE*(100/107),2)) end as cost_CF_Available,
''No Opex'' as SOURCE_NM
,CURRENT_DATE as load_date
,flag_type as sim_type_desc
,trunc(sim_price*(100/107),4) as sell_ord
,data_date
from ~SCHEMAVR~.EDW_RTS_AFARI128
-- where prod_sku_cd IN  
-- (''PRCO0001511'',''PRCO0001671'',''PRCO0001751'',''SSPR0000011'',''PRCO0001801'',''PRCO0001811'',''PRCO0001821'',''FOCS0000001 '',''PRCO0002011'',''PRCO0002251'',''PRCO0002301'',''SSPR0000031'',''PRCO0002071'',''PRCO0002081'',''ESPR0000001'',''PRCO0002581'',''PRCO0002631'',''PRCO0002601'',''PRCO0002591'',''PRCO0002711'',''ESPR0000003'',''FOCS0000001'',''FOCS0000008'',''FOCS0000009'',''FOCS0000002'',''FOCS0000005'',''FOCS0000006'',''FOCS0000007'',''PRCO0002761'',''ESPR0000007'',''SSFOC000001'')
-- and flag is not null
where OPEX_TYPE = ''No Opex''
AND mnth_id=to_char(TO_DATE(~DATEINTERVAL~,''YYYY-MM''),''YYYYMM'')
)c
group by  mnth_id,sim_type,part_code,source_nm,c.sell,c.load_date,c.sim_type_desc,c.sell_ord,c.data_date
)b
', remarks='step 3'
WHERE id=21598;
