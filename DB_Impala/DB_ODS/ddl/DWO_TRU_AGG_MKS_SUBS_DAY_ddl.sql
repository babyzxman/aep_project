
CREATE TABLE dtphto.dwo_tru_agg_mks_subs_day (
  file_id INT,
  file_name VARCHAR(600),
  original_filename VARCHAR(600),
  call_st_tm_key_day VARCHAR(10),
  t_msisdn VARCHAR(60),
  optr VARCHAR(50),
  b_msisdn VARCHAR(60),
  location_cd VARCHAR(10),
  province_th VARCHAR(255),
  district_th VARCHAR(255),
  sub_district_th VARCHAR(255),
  vc_inout_sec BIGINT,
  vc_in_sec BIGINT,
  vc_out_sec BIGINT,
  vc_inout_calls BIGINT,
  vc_in_calls BIGINT,
  vc_out_calls BIGINT,
  sms_inout_calls BIGINT,
  sms_in_calls BIGINT,
  sms_out_calls BIGINT,
  prod_key INT,
  dwh_actv_tm_key_day VARCHAR(20),
  prod_ctgry VARCHAR(20),
  file_date STRING,
  execution_id BIGINT,
  load_date TIMESTAMP,
  load_user VARCHAR(80),
  process_name VARCHAR(600)
)
PARTITIONED BY (
  load_date_p STRING,
  file_date_p STRING,
  hour_key_p STRING
)
STORED AS PARQUET
