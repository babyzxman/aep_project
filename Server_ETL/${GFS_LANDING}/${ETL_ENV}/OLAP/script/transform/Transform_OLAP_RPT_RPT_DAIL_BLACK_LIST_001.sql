/*#######################################################################
# Script Name           : Transform_OLAP_RPT_RPT_DAIL_BLACK_LIST_001.sql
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

TRUNCATE TABLE ${DB_TRG}.BLACK_LIST_RPT_BEJ;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
select
	date                                                       ,
	sum(no_of_req_to_true_and_ais) as no_of_req_to_true_and_ais,
	sum(ais_red)                   as ais_red                  ,
	sum(true_red)                  as true_red                 ,
	sum(req_frm_ais)               as req_frm_ais              ,
	sum(dtac_red_ais)              as dtac_red_ais             ,
	sum(req_frm_true)              as req_frm_true             ,
	sum(dtac_red_true)             as dtac_red_true            ,
	'AEPPROD'                      as load_user                ,
	CURRENT_DATE                   as load_date
from
(
	select
			date                                                                      ,
			cast(sum(no_of_req_to_true_and_ais)/2 as int) as no_of_req_to_true_and_ais,
			sum(ZEROIFNULL(ais_red))                      as ais_red                  ,
			sum(ZEROIFNULL(true_red))                     as true_red                 ,
			0                                             as req_frm_ais              ,
			0                                             as dtac_red_ais             ,
			0                                             as req_frm_true             ,
			0                                             as dtac_red_true
	from
			(
					select
							SUBSTRING(respdttm,1,10)as date                 ,
							count(distinct tranid) no_of_req_to_true_and_ais,
							case
							when
									endpoint   like '%ais%'
									and result = 1
							then
									count(thaiid)
							end ais_red,
							case
							when
									endpoint   like '%true%'
									and result = 1
							then
									count(thaiid)
							end as true_red
					FROM
							${DB_ODS}.dwo_blacklist_log
					where
							file_name              like '%internal%'
					and     substring(respdttm,1,7)=substring(to_char(current_date()),1,7)
					GROUP by
							thaiid                  ,
							endpoint                ,
							result                  ,
							SUBSTRING(respdttm,1,10),
							status                  ,
							respdttm )y
	GROUP by
			date
	union all
	select
			date                          ,
			0                              as no_of_req_to_true_and_ais,
			0                              as ais_red                  ,
			0                              as true_red                 ,
			sum(ZEROIFNULL(req_frm_ais))   as req_frm_ais              ,
			sum(ZEROIFNULL(dtac_red_ais))  as dtac_red_ais             ,
			sum(ZEROIFNULL(req_frm_true))  as req_frm_true             ,
			sum(ZEROIFNULL(dtac_red_true)) as dtac_red_true
	from
			(
					select
							SUBSTRING(respdttm,1,10)as date,
							case
							when
									caller like '%AIS%%'
							then
									count(distinct tranid)
							end as req_frm_ais,
							case
							when
									caller     like '%AIS%'
									and result =1
							then
									count(thaiid)
							end as dtac_red_ais,
							case
							when
									caller like '%True%'
							then
									count(distinct tranid)
							end as req_frm_true,
							case
							when
									caller     like '%True%'
									and result = 1
							then
									count(thaiid)
							end as dtac_red_true
					FROM
							${DB_ODS}.dwo_blacklist_log
					where
							file_name not          like '%internal%'
					and     substring(respdttm,1,7)=substring(to_char(current_date()),1,7)
					GROUP by
							thaiid                  ,
							endpoint                ,
							result                  ,
							SUBSTRING(respdttm,1,10),
							caller                  ,
							respdttm )y
	GROUP by
			date )sub
group by
	date