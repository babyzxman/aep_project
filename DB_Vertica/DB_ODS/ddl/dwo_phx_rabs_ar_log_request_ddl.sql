-- ${DB_ODS}.dwo_phx_rabs_ar_log_request definition

CREATE TABLE ${DB_ODS}.dwo_phx_rabs_ar_log_request
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    request_id varchar(255) NOT NULL,
    customer_no varchar(23) NOT NULL,
    pri_identity varchar(64),
    channel_id varchar(24),
    reason_code varchar(16),
    trans_type varchar(8) NOT NULL,
    request_amt numeric(20,0) NOT NULL DEFAULT 0,
    status varchar(1),
    entry_date timestamp NOT NULL,
    oper_id varchar(64) NOT NULL,
    dept_id varchar(64) NOT NULL,
    last_updated_date timestamp,
    last_updated_oper_id varchar(64),
    last_updated_dept_id varchar(64),
    request_date timestamp,
    reversal_trans_id varchar(255),
    receipt_no varchar(64),
    trans_id varchar(255),
    document_no varchar(64),
    ext_property varchar(4000),
    src_trans_date timestamp,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_phx_rabs_ar_log_request.file_date);