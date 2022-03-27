#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_IUSAGE_IUSAGE_USG_A_USAGE_DAILY_001.sh
# Parameter      :
# Project        : AEP
# Area           : IUsage
# Summary period :
# Author         : Thanyalak S.
# Date Created   : 2021-06-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IUSAGE_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PostValidate_OLAP_IUSAGE_IUSAGE_USG_A_USAGE_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

DATA_DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

## Check Source Ready
CheckFlag=""

SQL_STATE_CHECK_FILE=${PATH_LOG}/${AREA}/checkresult_${PROCESS_NAME}.out; > $SQL_STATE_CHECK_FILE

echo " 
TRUNCATE TABLE DTPHTT.USAGE_POST_VALIDATE_ODS_T3;

/*voice prepaid*/
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   select
	trg.data_dt
        ,'VOICE' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_VCE_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_CBS_CDR_REC' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_vce_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '0' --prepaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_REC dat  -- prepaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
		) src
	where trg.data_dt = src.data_dt;

/* voice postpaid */
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   select
	trg.data_dt
        ,'VOICE' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_VCE_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_CBS_CDR_OREC' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
    from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_vce_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '1' --postpaid
            group by 1
	) trg,
	(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_OREC dat  -- postpaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
	) src
     where trg.data_dt = src.data_dt;

/*sms prepaid*/
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   select
	trg.data_dt
        ,'SMS' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_SMS_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_CBS_CDR_SMS' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_sms_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '0' --prepaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_SMS dat  -- prepaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
		) src
      where trg.data_dt = src.data_dt;

/*sms postpaid*/
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   select
	trg.data_dt
        ,'SMS' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_SMS_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_CBS_CDR_OSMS' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
   from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_sms_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '1' --postpaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_OSMS dat  -- postpaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
		) src
		where trg.data_dt = src.data_dt;

/*mms prepaid*/
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   select
	trg.data_dt
        ,'MMS' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_MMS_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_CBS_CDR_MMS' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
    from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_mms_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '0' --prepaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_MMS dat  -- prepaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
		) src
    where trg.data_dt = src.data_dt;

/*mms postpaid*/
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   SELECT
	trg.data_dt
        ,'MMS' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_MMS_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_CBS_CDR_OMMS' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
    from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_mms_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '1' --postpaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_OMMS dat  -- postpaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
	) src
	where trg.data_dt = src.data_dt;

/*data prepaid*/
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   select
	trg.data_dt
        ,'DATA' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_DATA_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_CBS_CDR_DATA' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
    from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_data_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '0' --prepaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_DATA dat  -- prepaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
	) src
    where trg.data_dt = src.data_dt;

/*data postpaid*/
        INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
        SELECT
	trg.data_dt
        ,'DATA' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_DATA_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_CBS_CDR_ODATA' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
    from (
            select data_dt as data_dt
                ,   count(*)  AS  target_record
            from dtphtc.usg_a_data_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '1' --postpaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            FROM dtphto.DWO_CBS_CDR_ODATA dat  -- postpaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            group by 1
		) src
    where trg.data_dt = src.data_dt;

/*vas prepaid*/
   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
   select
	trg.data_dt
        ,'VAS' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_VAS_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_CBS_CDR_CONTENT, DWO_CBS_CDR_MGR' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
    from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_vas_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '0' --prepaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            from (
            SELECT
            file_date_p,paytype
            FROM dtphto.DWO_CBS_CDR_CONTENT dat  -- prepaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            union all
            SELECT
            file_date_p,paytype
            FROM dtphto.DWO_CBS_CDR_MGR ccr  -- prepaid, postpaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            and usageservicetype = 3906
            and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
            ) v
            where paytype = '0'  -- prepaid
            group by 1
    ) src
where trg.data_dt = src.data_dt;

/*vas postpaid*/
	   INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
       select
		trg.data_dt
        ,'VAS' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_VAS_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_CBS_CDR_OCONTENT' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_vas_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and pre_pst_now_pmt_cd = '1' --postpaid
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            from (
            SELECT
            file_date_p,paytype
            FROM dtphto.DWO_CBS_CDR_OCONTENT dat  -- postpaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            union all
            SELECT
            file_date_p,paytype
            FROM dtphto.DWO_CBS_CDR_MGR ccr  -- prepaid, postpaid
            WHERE file_date_p = '${DATA_DT}'
            and resultcode=0
            and usageservicetype = 3906
            and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
            ) v
            where paytype = '1'  -- postpaid
            group by 1
		) src
	where trg.data_dt = src.data_dt;

/*non chrge voice prepaid*/
        INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
        SELECT
	trg.data_dt
        ,'NON_CHRG - VOICE' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_NON_CHRG_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_MD_USAGE_FREE, DWO_MD_USAGE_IVR' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_non_chrg_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and PRE_PST_NOW_PMT_CD = 'Prepaid'
            and SRVC_TYPE_CD = 'VOICE'
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            from (
            select file_date_p
                    ,case when muf.el_file_prefix in ('120','121','125', '126', '991', '992', '035', '175', '176') then 'Prepaid' else 'Postpaid'
                    end     as chrgd_subs_typ
            from dtphto.dwo_md_usage_free muf
            where file_date_p='${DATA_DT}'
            and cast(el_file_prefix as string) not in ('125','126','120','121')
            union all
            select file_date_p
                ,'Postpaid'  as chrgd_subs_typ
            from dtphto.dwo_md_ousage_free muf
            where file_date_p='${DATA_DT}'
            and  cast(el_file_prefix as string) not in ('125','126','120','121')
            union all
            select file_date_p
            ,case when ivr.EL_FILE_PREFIX IN ('080','081') then 'Prepaid'
            else 'Postpaid' end as CHRGD_SUBS_TYP
            from dtphto.DWO_MD_USAGE_IVR ivr
            where file_date_p='${DATA_DT}'
            and cast(el_file_prefix as string) not in ('125','126','120','121')
            ) v
            where chrgd_subs_typ='Prepaid'
            group by 1
	) src
	where trg.data_dt = src.data_dt;

/*non chrge voice postpaid*/
        INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
        SELECT
	trg.data_dt
        ,'NON_CHRG - VOICE' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_NON_CHRG_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_MD_OUSAGE_FREE' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_non_chrg_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and PRE_PST_NOW_PMT_CD = 'Postpaid'
            and SRVC_TYPE_CD = 'VOICE'
            group by 1
		) trg,
         (SELECT  file_date_p as data_dt
           ,   count(*)  AS  source_record
        from
		(
            select file_date_p
                    ,case when muf.el_file_prefix in ('120','121','125', '126', '991', '992', '035', '175', '176') then 'Prepaid' else 'Postpaid'
                    end     as chrgd_subs_typ
            from dtphto.dwo_md_usage_free muf
            where file_date_p='${DATA_DT}'
            and cast(el_file_prefix as string) not in ('125','126','120','121')
            union all
            select file_date_p
                ,'Postpaid'  as chrgd_subs_typ
            from dtphto.dwo_md_ousage_free muf
            where file_date_p='${DATA_DT}'
            and  cast(el_file_prefix as string) not in ('125','126','120','121')
            union all
            select file_date_p
            ,case when ivr.EL_FILE_PREFIX IN ('080','081') then 'Prepaid'
            else 'Postpaid' end as CHRGD_SUBS_TYP
            from dtphto.DWO_MD_USAGE_IVR ivr
            where file_date_p='${DATA_DT}'
            and cast(el_file_prefix as string) not in ('125','126','120','121')
            ) v
            where chrgd_subs_typ='Postpaid'
            group by 1
	) src
	where trg.data_dt = src.data_dt;

/*non chrge sms prepaid*/
        INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
        SELECT
		trg.data_dt
        ,'NON_CHRG - SMS' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_NON_CHRG_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_MD_USAGE_FREE' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_non_chrg_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and PRE_PST_NOW_PMT_CD = 'Prepaid'
            and SRVC_TYPE_CD = 'SMS'
            group by 1
		) trg,
		(
            SELECT  data_dt as data_dt
                    ,   count(*)  AS  source_record
            from (
            select V.data_dt, V.chrgd_subs_typ
from (
select file_date_p as data_dt
       ,case when muf.el_file_prefix IN ('120','121','125', '126', '991', '992', '035', '175', '176')then 'Prepaid' else 'Postpaid'
        end as chrgd_subs_typ
       ,ROW_NUMBER() OVER(PARTITION BY EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGIT, CALL_STRT_DATE, CALL_STRT_TIME  ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_SWID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CALL_FRWD_RESN, CDR_CLSE_RESN, TERM_OPER, TERM_AREA, CDR_STTS, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
from dtphto.dwo_md_usage_free muf
WHERE file_date_p = '${DATA_DT}'
and cast(el_file_prefix as string) in ('125','126','120','121')
) V
where V.row_num = 1
union all
select file_date_p as data_dt
        ,'Postpaid'  as chrgd_subs_typ
from dtphto.dwo_md_ousage_free muf
WHERE file_date_p = '${DATA_DT}'
and  cast(el_file_prefix as string) in ('125','126','120','121')
            ) v
            where chrgd_subs_typ='Prepaid'
            group by 1
		) src
		where trg.data_dt = src.data_dt;

/*non chrge sms postpaid*/
        INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
        SELECT
	trg.data_dt
        ,'NON_CHRG - SMS' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_NON_CHRG_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_MD_OUSAGE_FREE' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_non_chrg_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and PRE_PST_NOW_PMT_CD = 'Postpaid'
            and SRVC_TYPE_CD = 'SMS'
            group by 1
		) trg,
         (SELECT  file_date_p as data_dt
           ,   count(*)  AS  source_record
        from
		(
            select file_date_p
                    ,case when muf.el_file_prefix IN ('120','121','125', '126', '991', '992', '035', '175', '176')then 'Prepaid' else 'Postpaid'
                    end as chrgd_subs_typ
            from dtphto.dwo_md_usage_free muf
            where file_date_p='${DATA_DT}'
            and cast(el_file_prefix as string) in ('125','126','120','121')
            union all
            select file_date_p
                    ,'Postpaid'  as chrgd_subs_typ
            from dtphto.dwo_md_ousage_free muf
            where file_date_p='${DATA_DT}'
            and  cast(el_file_prefix as string) in ('125','126','120','121')
            ) v
            where chrgd_subs_typ='Postpaid'
            group by 1
		) src
	where trg.data_dt = src.data_dt;

/*non chrge data prepaid*/
        INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
        SELECT
		trg.data_dt
        ,'NON_CHRG - DATA' AS CDR_TYPE	
        ,'PREPAID' AS ACCT_TYPE
        ,'USG_A_NON_CHRG_USAGE_DAILY_PRE' AS T3_TABLE
        ,'DWO_MD_USAGE_DATA' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_non_chrg_usage_daily_pre
            where data_dt = '${DATA_DT}'
            and PRE_PST_NOW_PMT_CD = 'Prepaid'
            and SRVC_TYPE_CD = 'DATA'
            group by 1
		) trg,
		(
            SELECT  file_date_p as data_dt
                    ,   count(*)  AS  source_record
            from (
            select
            ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
            ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
            ,file_date_p
            ,case when muf.el_file_prefix in ('134','139') then 'Prepaid'
                    else 'Postpaid'
                    end   as chrgd_subs_typ
            from dtphto.dwo_md_usage_data muf
            where file_date_p='${DATA_DT}'
            and muf.RATING_GROUP <> '2'
            AND (muf.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (muf.ARTM_TYPE = 0 AND muf.RATING_GROUP IN ('7','95')))
            union all
            select
            ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
            ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
            ,file_date_p
            ,'Postpaid'   as chrgd_subs_typ
            from dtphto.dwo_md_ousage_data mud
            where file_date_p='${DATA_DT}'
            and mud.RATING_GROUP <> '2'
            AND (mud.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (mud.ARTM_TYPE = 0 AND mud.RATING_GROUP IN ('7','95')))
            ) v
            where chrgd_subs_typ='Prepaid'
            and row_num=1
            group by 1
	) src
	where trg.data_dt = src.data_dt;

/*non chrge data postpaid*/
        INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
        SELECT
		trg.data_dt
        ,'NON_CHRG - DATA' AS CDR_TYPE	
        ,'POSTPAID' AS ACCT_TYPE
        ,'USG_A_NON_CHRG_USAGE_DAILY_POS' AS T3_TABLE
        ,'DWO_MD_OUSAGE_DATA' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
		from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.usg_a_non_chrg_usage_daily_pos
            where data_dt = '${DATA_DT}'
            and PRE_PST_NOW_PMT_CD = 'Postpaid'
            and SRVC_TYPE_CD = 'DATA'
            group by 1
		) trg,
         (SELECT  file_date_p as data_dt
           ,   count(*)  AS  source_record
        from
		(
            select
            ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
            ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
            ,file_date_p
            ,case when muf.el_file_prefix in ('134','139') then 'Prepaid'
                    else 'Postpaid'
                    end   as chrgd_subs_typ
            from dtphto.dwo_md_usage_data muf
            where file_date_p='${DATA_DT}'
            and muf.RATING_GROUP <> '2'
            AND (muf.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (muf.ARTM_TYPE = 0 AND muf.RATING_GROUP IN ('7','95')))
            union all
            select
            ROW_NUMBER() OVER(PARTITION BY file_date_p, EL_FILE_PREFIX, SUBR_NUMB, DIAL_DIGT, CALL_STRT_DATE, CALL_STRT_TIME
            ORDER BY RCRD_TYPE, IMSI_NUMB, IMEI_NUMB, ARTM_TYPE, APPL_ID, ORGT_SWID, ORGT_CELL_ID, TERM_CELL_ID, MD_DURN, DURN, DROP_CALL_FLAG, PIN_FLAG, DRTN, CDR_CLSE_RESN, CDR_STTS, RATTYPE, FILE_SEQUENCE, FILE_RCRD_SEQN ASC) as row_num
            ,file_date_p
            ,'Postpaid'   as chrgd_subs_typ
            from dtphto.dwo_md_ousage_data mud
            where file_date_p='${DATA_DT}'
            and mud.RATING_GROUP <> '2'
            AND (mud.ARTM_TYPE IN (18790,18792,20038,20040,16789,19302) OR (mud.ARTM_TYPE = 0 AND mud.RATING_GROUP IN ('7','95')))
            ) v
            where chrgd_subs_typ='Postpaid'
            and row_num=1
            group by 1
		) src
	where trg.data_dt = src.data_dt;

    /* voice sub account*/
INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
               select
        trg.data_dt
        ,'VOICE' AS CDR_TYPE   
        ,'PREPAID&POSTPAID' AS ACCT_TYPE
        ,'USG_T_SUB_ACCT_USAGE_DAILY' AS T3_TABLE
        ,'DWR_CHRG_TARIFF_INFO_VCE, DWO_CBS_CDR_OREC, DWO_CBS_CDR_REC' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
        from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
            where data_dt = '${DATA_DT}'
            and usg_type_cd = 'VOICE'
            group by 1
        ) trg,
        (
            SELECT  file_date_p as data_dt
                    ,count(*) as source_record
            from (
                select file_date_p
                from dtphto.DWO_CBS_CDR_orec dat
                left join dtphtb.dwr_chrg_tariff_info_vce cti
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                union all
                select file_date_p
                from dtphto.DWO_CBS_CDR_rec dat
                left join dtphtb.dwr_chrg_tariff_info_vce cti               
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                ) cti
                group by 1
        ) src
        where trg.data_dt = src.data_dt;

/* sms sub account*/
INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
select
        trg.data_dt
        ,'SMS' AS CDR_TYPE   
        ,'PREPAID&POSTPAID' AS ACCT_TYPE
        ,'USG_T_SUB_ACCT_USAGE_DAILY' AS T3_TABLE
        ,'DWR_CHRG_TARIFF_INFO_DTA, DWO_CBS_CDR_OSMS, DWO_CBS_CDR_SMS' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
        from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
            where data_dt = '${DATA_DT}'
            and usg_type_cd = 'SMS'
            group by 1
        ) trg,
        (
            SELECT  file_date_p as data_dt
                    --,   sum(used)  AS  source_record
                    ,count(*) as source_record
            from (
                select file_date_p
                from dtphto.DWO_CBS_CDR_osms dat
                left join dtphtb.dwr_chrg_tariff_info_sms cti
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                union all
                select file_date_p
                from dtphto.DWO_CBS_CDR_sms dat
                left join dtphtb.dwr_chrg_tariff_info_sms cti               
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                ) cti
                group by 1
        ) src
        where trg.data_dt = src.data_dt;

/* mms sub account*/
INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
select
        trg.data_dt
        ,'MMS' AS CDR_TYPE   
        ,'PREPAID&POSTPAID' AS ACCT_TYPE
        ,'USG_T_SUB_ACCT_USAGE_DAILY' AS T3_TABLE
        ,'DWR_CHRG_TARIFF_INFO_DTA, DWO_CBS_CDR_OMMS, DWO_CBS_CDR_MMS' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
        from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
            where data_dt = '${DATA_DT}'
            and usg_type_cd = 'MMS'
            group by 1
        ) trg,
        (
            SELECT  file_date_p as data_dt
                    --,   sum(used)  AS  source_record
                    ,count(*) as source_record
            from (
                select file_date_p
                from dtphto.DWO_CBS_CDR_oMMS dat
                left join dtphtb.dwr_chrg_tariff_info_MMS cti
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                union all
                select file_date_p
                from dtphto.DWO_CBS_CDR_MMS dat
                left join dtphtb.dwr_chrg_tariff_info_MMS cti               
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                ) cti
                group by 1
        ) src
        where trg.data_dt = src.data_dt;
        
/* data sub account*/
INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
select
        trg.data_dt
        ,'DATA' AS CDR_TYPE   
        ,'PREPAID&POSTPAID' AS ACCT_TYPE
        ,'USG_T_SUB_ACCT_USAGE_DAILY' AS T3_TABLE
        ,'DWR_CHRG_TARIFF_INFO_DTA, DWO_CBS_CDR_ODATA, DWO_CBS_CDR_DATA' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
        from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
            where data_dt = '${DATA_DT}'
            and usg_type_cd = 'DATA'
            group by 1
        ) trg,
        (
            SELECT  file_date_p as data_dt
                    --,   sum(used)  AS  source_record
                    ,count(*) as source_record
            from (
                select file_date_p
                from dtphto.DWO_CBS_CDR_oDATA dat
                left join dtphtb.dwr_chrg_tariff_info_DTA cti
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                union all
                select file_date_p
                from dtphto.DWO_CBS_CDR_DATA dat
                left join dtphtb.dwr_chrg_tariff_info_DTA cti               
                on dat.chargingpartynumber = cti.chargingpartynumber
                and dat.serialno =cti.serialno
                and dat.subsequence = cti.subsequence
                and cti.data_date_p = '${DATA_DT}'
                where dat.file_date_p = '${DATA_DT}'
                and dat.resultcode=0
                ) cti
                group by 1
        ) src
        where trg.data_dt = src.data_dt;

/* content sub account*/
INSERT INTO DTPHTT.USAGE_POST_VALIDATE_ODS_T3
select
        trg.data_dt
        ,'CONTENT' AS CDR_TYPE   
        ,'PREPAID&POSTPAID' AS ACCT_TYPE
        ,'USG_T_SUB_ACCT_USAGE_DAILY' AS T3_TABLE
        ,'DWO_CBS_CDR_CONTENT, DWO_CBS_CDR_OCONTENT, DWO_CBS_CDR_MGR' AS ODS_TABLE
        , CAST(trg.target_record AS INT) AS TRG_RECORD
        , CAST(src.source_record AS INT) AS SRC_RECORD
        , CAST(src.source_record - trg.target_record AS INT) AS DIFF_RECORD
        , (case when trg.target_record <> src.source_record then 'N' else 'Y' end) as DIFF_RECORD_FLAG
        from (
            select data_dt as data_dt
                    ,   count(*)  AS  target_record
            from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
            where data_dt = '${DATA_DT}'
            and usg_type_cd = 'CONTENT'
            group by 1
        ) trg,
        (
            SELECT  file_date_p as data_dt
                    --,   sum(used)  AS  source_record
                    ,count(*) as source_record
            from (
                select file_date_p
                from
(
select file_date_p , 'content' cdr_type , feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype1 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype2 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype3 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype4 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype5 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype6 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype7 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype8 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype9 >0
UNION ALL                 
select file_date_p , 'content' cdr_type , feetype10 new_feetype, chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount  from dtphto.dwo_cbs_cdr_content where file_date_p = '${DATA_DT}' and accounttype10 >0
UNION ALL
select file_date_p , 'ocontent' cdr_type, feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype1 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype2 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype3 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype4 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype5 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype6 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype7 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype8 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype9 >0
UNION ALL                 
select file_date_p , 'ocontent' cdr_type, feetype10 new_feetype, chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount from dtphto.dwo_cbs_cdr_ocontent where file_date_p = '${DATA_DT}' and accounttype10 >0
UNION ALL
select file_date_p , 'mgr' cdr_type, feetype1 new_feetype, chargingpartynumber,resultcode, accounttype1 new_accounttype, chargeamount1 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype1 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype2 new_feetype, chargingpartynumber,resultcode, accounttype2 new_accounttype, chargeamount2 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype2 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype3 new_feetype, chargingpartynumber,resultcode, accounttype3 new_accounttype, chargeamount3 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype3 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype4 new_feetype, chargingpartynumber,resultcode, accounttype4 new_accounttype, chargeamount4 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype4 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype5 new_feetype, chargingpartynumber,resultcode, accounttype5 new_accounttype, chargeamount5 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype5 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype6 new_feetype, chargingpartynumber,resultcode, accounttype6 new_accounttype, chargeamount6 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype6 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype7 new_feetype, chargingpartynumber,resultcode, accounttype7 new_accounttype, chargeamount7 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype7 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype8 new_feetype, chargingpartynumber,resultcode, accounttype8 new_accounttype, chargeamount8 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype8 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype9 new_feetype, chargingpartynumber,resultcode, accounttype9 new_accounttype, chargeamount9 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype9 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
UNION ALL                                    
select file_date_p , 'mgr' cdr_type, feetype10 new_feetype,chargingpartynumber,resultcode, accounttype10 new_accounttype, chargeamount10 new_chargeamount from dtphto.dwo_cbs_cdr_mgr where file_date_p = '${DATA_DT}' and accounttype10 >0 and usageservicetype = 3906 and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
)ccr
left outer join (select distinct accounttype, measureid from DTPHTB.dim_cbs_account_type) ca 
ON ccr.new_accounttype=ca.accounttype
left outer join (select distinct feeid, feeclass from DTPHTB.dim_cbs_feeid) cf 
ON cf.feeid = ccr.new_feetype
where ccr.resultcode=0
                ) cti
                group by 1
        ) src
        where trg.data_dt = src.data_dt;
" > ${SQL_STATE_CHECK_FILE} 

SQL_STATE_CHECK_FILE_ERR=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > ${SQL_STATE_CHECK_FILE_ERR}

echo "RunScript: ${SQL_STATE_CHECK_FILE} "
echo "RunScript: ${SQL_STATE_CHECK_FILE_ERR} "
echo "Running..."
RunScript=$(impala -f ${SQL_STATE_CHECK_FILE} > ${SQL_STATE_CHECK_FILE_ERR} 2>&1 )
result=$?

SQL_STATE_DIFF="select concat('|',T3_TABLE,'=',cast(TRG_RECORD as string),'|',ODS_TABLE,'=',cast(SRC_RECORD as string),'|','DIFF=',cast(DIFF_RECORD as string),'|')
            AS T3_ODS_DIFF
            from ${DB_STAGE}.USAGE_POST_VALIDATE_ODS_T3
            where DIFF_RECORD_FLAG = 'N';"

CheckResultDiff=$(impala --quiet -d "${DB_STAGE}" -q "${SQL_STATE_DIFF}" )


#CheckFlag=$(impala --quiet -d "${DB_COMMON}" -q "${SQL_STATE_CHECK}" |tail -2 |head -1|awk -F'|' '{print $1}')

QUERY_CHECK="select (case when A.cnt = 0 then 'Y' else 'N' end) AS diff_flg
        from (
            select count(*) as cnt
            from DTPHTT.USAGE_POST_VALIDATE_ODS_T3
            where DIFF_RECORD_FLAG = 'N'
        )AS A;"

CheckResult=$(impala --quiet -q "${QUERY_CHECK}" |tail -2 |head -1|awk -F'|' '{print $2}')

if [ "${CheckResult}" == "" ]
then
        #CheckResult="N"
        echo "### Failed to open HDFS ####"        
	QUERY_CHECK="select (case when A.cnt = 0 then 'Y' else 'N' end) AS diff_flg
        from (
            select count(*) as cnt
            from DTPHTT.USAGE_POST_VALIDATE_ODS_T3
            where DIFF_RECORD_FLAG = 'N'
        )AS A;"
	CheckResult=$(impala --quiet -q "${QUERY_CHECK}" |tail -2 |head -1|awk -F'|' '{print $2}')
fi

if [ "${CheckResult}" == "" ]
then
        CheckResult="N"
        echo "### ERR: Impala execute fail, please find log $err_impala ###"
fi


echo "### diff record flag : ${CheckResult} ###"

if [ "${CheckResult}" == "N" ];
then
echo "##########################################################################
ERROR: Please check different record table :
${CheckResultDiff}
##########################################################################"
exit 1
else
echo "### Validate completed ###"
fi

