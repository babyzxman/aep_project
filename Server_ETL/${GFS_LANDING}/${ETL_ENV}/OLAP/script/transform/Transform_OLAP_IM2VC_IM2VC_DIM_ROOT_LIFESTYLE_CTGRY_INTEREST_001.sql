TRUNCATE TABLE dtphtt.t_dim_root_lifestyle_ctgry_interest;

REFRESH analytics.dim_root_lifestyle_ctgry_interest;

INSERT INTO
        dtphtt.t_dim_root_lifestyle_ctgry_interest
SELECT
        key_mth,
        root_id,
        ref_prod_key,
        src,
        interest_rank1,
        interest_rank2,
        interest_rank3,
        interest_rank4,
        interest_rank5,
        loaddate,
        par_key
FROM
        analytics.dim_root_lifestyle_ctgry_interest
WHERE
        par_key = ${DATE_YEAR}${DATE_MONTH};

REFRESH dtphtt.t_dim_root_lifestyle_ctgry_interest;