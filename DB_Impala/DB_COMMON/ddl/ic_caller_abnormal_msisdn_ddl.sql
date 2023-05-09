CREATE EXTERNAL TABLE dtphtc.ic_caller_abnormal_msisdn (
  msisdn STRING,
  start_date STRING,
  end_date STRING,
  process_name VARCHAR(600),
  execution_id BIGINT,
  dw_last_update_time TIMESTAMP
)
PARTITIONED BY (
  business_date VARCHAR(10)
)
STORED AS PARQUET
LOCATION 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtc.db/ic_caller_abnormal_msisdn'
TBLPROPERTIES ('OBJCAPABILITIES'='EXTREAD,EXTWRITE')