TRUNCATE TABLE dtphtt.t_dim_root_lifestyle;

REFRESH analytics.dim_root_lifestyle;

INSERT INTO
        dtphtt.t_dim_root_lifestyle
SELECT
        key_mth,
        root_id,
        ref_prod_key,
        src,
        post_ind,
        app_nm,
        app_ctgry_cd,
        app_sub_ctgry_cd,
        no_of_day,
        cast(tot_data_mb as decimal(38,18)) as tot_data_mb,
        cast(tot_data_mou as decimal(38,18)) as tot_data_mou,
        cast(data_mb_score as decimal(38,18)) as data_mb_score,
        cast(data_mou_score as decimal(38,18)) as data_mou_score,
        cast(no_of_day_score as decimal(38,18)) as no_of_day_score,
        cast(app_score as decimal(38,18)) as app_score,
        app_ctgry_nm,
        app_sub_ctgry_nm,
        loaddate,
        par_key
FROM
        analytics.dim_root_lifestyle
WHERE
        par_key = ${DATE_YEAR}${DATE_MONTH};

REFRESH dtphtt.t_dim_root_lifestyle;