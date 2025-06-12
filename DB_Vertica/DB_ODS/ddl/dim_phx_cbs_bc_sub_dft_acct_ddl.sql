-- ${DB_ODS}.dim_phx_cbs_bc_sub_dft_acct definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_bc_sub_dft_acct
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    subscriber_id numeric(20,0) NOT NULL,
    payment_mode varchar(1) NOT NULL,
    prepaid_account_id numeric(20,0),
    postpaid_account_id numeric(20,0),
    default_account_id numeric(20,0) NOT NULL,
    effective_date timestamp NOT NULL,
    expiration_date timestamp NOT NULL,
    creator_id numeric(20,0),
    department_of_creator numeric(20,0),
    creation_time timestamp,
    last_modification_operator_id numeric(20,0),
    department_of_modification_operator numeric(20,0),
    last_modification_time timestamp,
    home_be_id numeric(10,0) NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_bc_sub_dft_acct.file_date);