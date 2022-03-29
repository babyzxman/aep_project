/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_CORP_CUST_CNTC_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_CORP_CUST_CNTC.sql
#  Team            :  BI
#  Developer       :  krailas S.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.CORP_CUST_CNTC
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Krailas S.	           16-12-2020	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
PARTY_ID
,CORP_GRP_CD
,ORG_NM
,PSTN_NM
,CNTC_TITL
,CNTC_NM
,CNTC_LAST_NM
,ADDR_LN_1
,ADDR_LN_2
,ADDR_LN_3
,TMBN_NM
,AMPHUR_NM
,PROVNC_NM
,REGION_NM
,CNTRY_NM
,PSTL_CD
,TEL_OFF
,FAX_OFF
,MOB
,EMAIL
,EDW_PARTY_ID
,REC_START_DT
,REC_END_DT
,REC_DELETED_FLAG
,CTL_ID
,INS_PROC_NAME
,INS_TXF_BATCHID
,UPD_PROC_NAME
,UPD_TXF_BATCHID
,BUSINESS_DATE
)
select
MCGC.CORP_GRP_PARTY_ID	as	PARTY_ID
,MCGC.CORP_GRP_PARTY_ID	as	CORP_GRP_CD
,MCGC.ORG_NM	as	ORG_NM
,MCGC.CORP_POSITION	as	PSTN_NM
,MCGC.CORP_CNTACT_PREFX	as	CNTC_TITL
,MCGC.CORP_CNTACT_FM	as	CNTC_NM
,MCGC.CORP_CNTACT_LM	as	CNTC_LAST_NM
,MCGC.ADDR_LN_1	as	ADDR_LN_1
,MCGC.ADDR_LN_2	as	ADDR_LN_2
,MCGC.ADDR_LN_3	as	ADDR_LN_3
,MCGC.CORP_TUMBOL_NAME	as	TMBN_NM
,MCGC.CORP_AMPHUR_NAME	as	AMPHUR_NM
,MCGC.CORP_PROVNC_NAME	as	PROVNC_NM
,null	as	REGION_NM
,MCGC.CORP_CNTRY_NAME	as	CNTRY_NM
,cast(MCGC.CORP_POST_CD as int) as	PSTL_CD
,MCGC.CORP_OFFC_NO	as	TEL_OFF
,null	as	FAX_OFF
,MCGC.CORP_MOBILE_NO	as	MOB
,MCGC.CORP_EMAIL_ADDR	as	EMAIL
,NULL as EDW_PARTY_ID
,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6))	as	REC_START_DT
,CAST('9999-12-31 23:59:59' as TIMESTAMP(6)) as	REC_END_DT
,'0'	as	REC_DELETED_FLAG
,'0'	as	CTL_ID
,null	as	INS_PROC_NAME
,null	as	INS_TXF_BATCHID
,null	as	UPD_PROC_NAME
,null	as	UPD_TXF_BATCHID
,'${DATE_DATE}'::DATE  as BUSINESS_DATE


FROM ${DB_TRG}.CORP_D_MAST_CORP_GROUP_CONTACT MCGC;