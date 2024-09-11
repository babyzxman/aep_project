TRUNCATE TABLE dtphtt.t_all_app_idx_lifestyle;

REFRESH analytics.all_app_idx_lifestyle;

INSERT INTO
        dtphtt.t_all_app_idx_lifestyle
SELECT
        mnth_id,
        subr_id,
        source,
        acct_type_cd,
        app_nm,
        app_cate_id,
        app_subcate_id,
        ndays,
        cast(data_mb as decimal(38,18)) as data_mb,
        cast(data_mou as decimal(38,18)) as data_mou,
        cast(data_mb_idx as decimal(38,18)) as data_mb_idx,
        cast(data_mou_idx as decimal(38,18)) as data_mou_idx,
        cast(ndays_idx as decimal(38,18)) as ndays_idx,
        cast(idx as decimal(38,18)) as idx,
        app_cate,
        app_subcate,
        loaddate,
        par_key
FROM
        analytics.all_app_idx_lifestyle
WHERE
        par_key = ${DATE_YEAR}${DATE_MONTH};

REFRESH dtphtt.t_all_app_idx_lifestyle;