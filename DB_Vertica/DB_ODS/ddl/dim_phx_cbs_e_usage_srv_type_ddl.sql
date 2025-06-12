-- ${DB_ODS}.dim_phx_cbs_e_usage_srv_type definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_e_usage_srv_type
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    be_id numeric(10,0) NOT NULL,
    event_type numeric(10,0) NOT NULL,
    call_type numeric(10,0) NOT NULL,
    roaming_type numeric(10,0) NOT NULL,
    network_flag numeric(10,0) NOT NULL,
    condition_expression_id numeric(10,0) NOT NULL,
    service_type numeric(10,0),
    priority numeric(10,0),
    service_type_name varchar(32),
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_e_usage_srv_type.file_date);