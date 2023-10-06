/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_SLEEP_MODE_001.sql
# Project               : Qlik Report (T4)
# Area                  : RPT 
# Process Name          : RPT_SLEEP_MODE
# Team                  : BI
# Description           : 
# --------------------------------------------------------------------
# Source table          :  ${DB_AGG}.MAST_CORP_GRP
#                          ${DB_AGG}.MAST_CORP_GRP_CONTACT
#                          ${DB_AGG}.ODS_DEF_MAST_GRP_NM
#                          ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE
#                          ${DB_AGG}.CORP_CUST_PROF
#                          ${DB_AGG}.CURR_SBSCRPN_POP
# ---------------------------------------------------------------------
# Target Table          :  ${DB_TRG}.CNTCT_MSTR
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          CYCLE_NO      =  ${CYCLE_NO}
#          MONTH_ID      =  ${MONTH_ID}
#          PREV_MONTH_ID =  ${PREV_MONTH_ID}
#          DTPVTT        =  ${DB_STAGE}
#          DTPVTO        =  ${DB_ODS}
#          DTPVTA        =  ${DB_AGG}
#          DTPVTR        =  ${DB_TRG}
#          DTPVTR        =  ${DB_RPT}
#          DTPVTC        =  ${DB_COMMON}
#          DTPVTB        =  ${DB_BASE}
#          DTPVTA_OPR    =  ${DB_OPR}
#          DTPVTA_MN     =  ${DB_MN}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Naruebej H.           2023-10-05        Initial Version
# ---------------------------------------------------------------------
########################################################################*/


CREATE LOCAL TEMP TABLE TMP_MAST_CORP_GRP
ON COMMIT PRESERVE ROWS 
AS
SELECT DISTINCT
		MAST_CORP_GRP.SLMN_CD               ,
		MAST_CORP_GRP.SLMN_NM               ,
		ODS_DEF_MAST_SALE_HRCY.B2B_SUB_CHNL ,
		REPLACE(ODS_DEF_MAST_SALE_HRCY.B2B_CHNL ,'RSM-Branded','RSM Branded') AS B2B_CHNL
FROM
		${DB_AGG}.MAST_CORP_GRP
INNER JOIN
		${DB_AGG}.ODS_DEF_MAST_SALE_HRCY
ON
		MAST_CORP_GRP.SLMN_CD=ODS_DEF_MAST_SALE_HRCY.B2B_SLMN_CD
WHERE
		MAST_CORP_GRP.SLMN_CD <> 106 --and MAST_CORP_GRP.SLMN_CD = '28787' 
;

INSERT INTO TMP_MAST_CORP_GRP
SELECT DISTINCT
		MAST_CORP_GRP.SLMN_CD,MAST_CORP_GRP.SLMN_NM,ODS_DEF_MAST_SALE_HRCY.B2B_SUB_CHNL 
		,REPLACE(ODS_DEF_MAST_SALE_HRCY.B2B_CHNL ,'RSM-Branded','RSM Branded') AS B2B_CHNL
FROM ${DB_AGG}.MAST_CORP_GRP
INNER JOIN ${DB_AGG}.ODS_DEF_MAST_SALE_HRCY
	ON MAST_CORP_GRP.SLMN_CD = ODS_DEF_MAST_SALE_HRCY.SLMN_CD
WHERE MAST_CORP_GRP.SLMN_CD <> 106
and MAST_CORP_GRP.SLMN_CD not in (
				select b2b_slmn_cd
				from ${DB_AGG}.ODS_DEF_MAST_SALE_HRCY ) 
;

CREATE LOCAL TEMP TABLE TMP_DIM_PKG_SPLMNTRY
ON COMMIT PRESERVE ROWS 
AS
select 
 sbscrpn_id
,PKG_CD
,PKG_NM
,PKG_START_DT
,PKG_END_DT
,PKG_START_DT+60 as SLEEP_MODE_END_DT
from ${DB_AGG}.DIM_PKG_SPLMNTRY 
where PKG_START_DT >= cast(trim(cast(extract(year from current_date ) as varchar) ) || '-01-01' as DATE) 
and EXPR_FLAG = 'N'
and PKG_CD ='64000101'
;

TRUNCATE TABLE ${DB_TRG}.SLEEP_MODE_BEJ;

insert into ${DB_STAGE}.${RTG_TABLE_NAME}
select distinct
        m.corp_grp_cd as group_code
		, m.corp_grp_nm as group_name
		, m.mast_grp_cd as master_group_code
		, m.mast_grp_nm as master_group_name
		, m.GRP_OF_COMP as group_of_company
		, prof.acct_id as acct_id
		, ${DB_BASE}.SECUREACCESS('UNICODE',prof.SB_CUST_NM) as customer_name
		, ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.idfcn_num) as BRN
		, ${DB_BASE}.SECUREACCESS('Alphanumeric',prof.SUBR_NUMB) as MSISDN
		, dim_company.SLMN_CD, dim_company.SLMN_NM
		, dim_company.SLTM_NM
		, main.CURR_PKG_CD as MAIN_PKG_CD
		, main.CURR_PKG_NM as MAIN_PKG_NM
		, sp.PKG_CD
		, sp.PKG_NM
		, sp.PKG_START_DT
		, sp.PKG_END_DT
		, sp.SLEEP_MODE_END_DT
		, CURRENT_DATE, 'AEPDEV', CURRENT_TIMESTAMP
from
        ${DB_AGG}.CORP_CUST_PROF prof
join TMP_DIM_PKG_SPLMNTRY sp
on
        prof.SBSCRPN_ID = sp.sbscrpn_id
left join
        ${DB_AGG}.ODS_DEF_MAST_GRP_NM m
on
        prof.corp_grp_cd = m.corp_grp_cd		
left join
        ${DB_AGG}.MAST_CORP_GRP as dim_company
on
        dim_company.CORP_GRP_CD = prof.CORP_GRP_CD
left join
        ${DB_AGG}.CURR_SBSCRPN_POP main
on
        prof.sbscrpn_id = main.sbscrpn_id
LEFT JOIN TMP_MAST_CORP_GRP AS sales_master 
	on sales_master.slmn_cd=dim_company.slmn_cd
left join
        ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE pd
on
        main.curr_pkg_cd = pd.pack_cd
left join
        ${DB_AGG}.MAPP_PACK mp1
on
        mp1.PACK_CD = sp.pkg_cd
left join
        ${DB_AGG}.MAPP_PACK mp2
on
        mp2.PACK_CD = main.curr_pkg_cd
left join
        (
		select
				nadd.day_id,                        nadd.sbscrpn_id ,
				nadd.actvn      ,
				nadd.port_in    ,
				nadd.pp2po      ,
				msh.B2B_Sub_Chnl,
				msh.B2B_SLMN_NM
		from
				${DB_AGG}.CLSTR_DAIL_NET_ADD nadd
		left join
				${DB_AGG}.ODS_DEF_MAST_SALE_HRCY as msh
		on
				msh.b2b_id = nadd.b2b_chnl_id
		where
				nadd.acct_type_cd =1
		and     nadd.ACCT_CLASS_CD IN ('S', 'C') --only corp customer        
		and 	nadd.DAY_ID >= cast(trim(cast(extract(year from current_date ) as varchar) ) || '-01-01' as DATE) --from beginning of last year
		and		nadd.corp_grp_cd is not null
		and (nadd.actvn +nadd.port_in +nadd.pp2po) >0 
		) ga 
on ga.sbscrpn_id = prof.sbscrpn_id 
where prof.SBSCRPN_STAT_TYPE_CD in ('A','S')
