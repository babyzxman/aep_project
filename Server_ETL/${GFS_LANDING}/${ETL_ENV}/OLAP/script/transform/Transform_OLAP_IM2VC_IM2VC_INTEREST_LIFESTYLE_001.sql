TRUNCATE TABLE dtphtt.t_interest_lifestyle;

REFRESH analytics.interest_lifestyle;

INSERT INTO
        dtphtt.t_interest_lifestyle
SELECT
        mnth_id,
        subr_id,
        source,
        interest1,
        interest2,
        interest3,
        interest4,
        interest5,
        loaddate,
        par_key
FROM
        analytics.interest_lifestyle
WHERE
        par_key = ${DATE_YEAR}${DATE_MONTH};

REFRESH dtphtt.t_interest_lifestyle;