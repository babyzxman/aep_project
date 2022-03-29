ALTER TABLE DTPHTC.T_IC_USAGE_DAILY DROP IF EXISTS PARTITION (data_date = '${DATE_DATE}');

INSERT INTO DTPHTC.T_IC_USAGE_DAILY PARTITION(data_date = CAST('${DATE_DATE}' AS VARCHAR(20)))
SELECT
	ntwk_acty_start_dttm,
        srvc_type_cd,
        airtm_type_cd,
        CAST(sbscrpn_id AS DECIMAL(38,0)),
        CAST(acct_id    AS DECIMAL(38,0)),
        onnet_offnet_ind,
        CAST(trnst_intrconn_ntwk_cd AS INT),
        CAST(trnst_geog_area_id     AS VARCHAR(20)),
        ntwk_acty_dirctn_cd,
        incmng_outgng_ind,
        peak_off_peak_period,
        CAST(origng_srvc_num_val AS VARCHAR(20)),
        CAST(origng_ntwk_cd AS INT),
        CAST(origng_optr_id AS INT),
        CAST(trmntng_nmbr   AS VARCHAR(20)),
        CAST(trmng_optr_id  AS VARCHAR(20)),
        CAST(poi_optr_id    AS INT),
        co_party_id,
        CAST(intrconn_party_id AS INT),
        net_acty_path_type_cd,
        ntwk_acty_intrconn_type_cd,
        ntwk_acty_cmpltn_class_cd,
        CAST(calld_from_geog_area_id AS VARCHAR(20)),
        CAST(calld_to_geog_area_id   AS VARCHAR(20)),
        no_of_events,
        net_acty_dur_tm,
        sum_of_actl_dur,
        sum_of_mou,
        ntwk_acty_raw_qty,
        ntwk_acty_actl_amt,
        cast(from_timestamp(ntwk_acty_start_dttm,'yyyy-MM-dd') as varchar(20)) as ntwk_acty_start_dt
FROM  DTPHTC.IC_USAGE_DAILY
WHERE data_date = '${DATE_DATE}'
  AND sbscrpn_id is not null;
