-- ${DB_ODS}.dwo_phx_rabs_ar_cust_abb2comp definition

CREATE TABLE ${DB_ODS}.dwo_phx_rabs_ar_cust_abb2comp
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    request_id varchar(255) NOT NULL,
    ori_serial_no varchar(255) NOT NULL,
    new_serial_no varchar(255) NOT NULL,
    ori_receipt_no varchar(32),
    new_receipt_no varchar(32),
    ori_receipt_table varchar(32),
    new_receipt_table varchar(32),
    ori_receipt_date timestamp NOT NULL,
    new_receipt_date timestamp NOT NULL,
    oper_type varchar(8) NOT NULL,
    acct_code varchar(64),
    pri_identity varchar(64),
    request_channel_id varchar(24),
    request_amt numeric(20,0) NOT NULL DEFAULT 0,
    request_tax_amt numeric(20,0) NOT NULL DEFAULT 0,
    entry_date timestamp NOT NULL,
    oper_id varchar(64) NOT NULL,
    dept_id varchar(64) NOT NULL,
    remark varchar(128),
    sbscrpn_id int,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_phx_rabs_ar_cust_abb2comp.file_date);