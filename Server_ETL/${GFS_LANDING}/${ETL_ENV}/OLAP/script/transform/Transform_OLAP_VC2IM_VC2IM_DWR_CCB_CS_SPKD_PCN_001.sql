
DROP TABLE IF EXISTS DTPVTT.T_DWR_CCB_CS_SPKD_PCN;

CREATE TABLE DTPVTT.T_DWR_CCB_CS_SPKD_PCN AS
(
SELECT
    p.SEQN,
    p.CUST_NUMB,
    p.SUBR_NUMB,
    p.PKGP_CODE,
    p.PACK_CODE,
    p.PACK_TYPE,
    p.ARTM_CODE,
    p.DISC_CODE,
    p.PACK_STRT_DTTM,
    coalesce(p.PACK_END_DTTM, '9999-12-31 23:59:59')::timestamp as PACK_END_DTTM,
    p.SWOF_DTTM,
    p.EXPR_FLAG,
    p.CRTD_DTTM,
    p.CRTD_BY,
    p.LAST_CHNG_DTTM,
    p.LAST_CHNG_BY,
    p.PROV_STRT_DTTM,
    p.SBSCRPN_ID,
    p.FILE_NAME,
    p.FILE_DATE,
    p.BUSINESS_DATE,
    p.EXECUTION_ID,
    p.PROCESS_NAME,
    p.DW_LAST_UPDATE_TIME
from (
select
  a.*
from dtpvtb.dwr_ccb_cs_spkd_pcn a
where pack_type = '10' -- main package
and ( coalesce(a.pack_end_dttm,a.swof_dttm) is null or coalesce(a.pack_end_dttm ,a.swof_dttm)>= CURRENT_TIMESTAMP - 90 )
union all
select a.*
from dtpvtb.dwr_ccb_cs_spkd_pcn a
inner join DTPVTB.DWR_CCB_CS_PKPL_PCN b
 on a.pack_code = b.pack_code
where ( lower(b.pack_desc) like '%fb%' or lower(b.pack_desc) like '%facebook%')
 AND a.pack_type = '20' -- additional package.
 and ( coalesce(a.pack_end_dttm,a.swof_dttm) is null or coalesce(a.pack_end_dttm ,a.swof_dttm)>= CURRENT_TIMESTAMP - 90 )
 ) as p
);

select count(*) from DTPVTT.T_DWR_CCB_CS_SPKD_PCN;
