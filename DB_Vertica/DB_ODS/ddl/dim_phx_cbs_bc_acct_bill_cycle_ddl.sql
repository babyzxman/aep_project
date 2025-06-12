-- ${DB_ODS}.dim_phx_cbs_bc_acct_bill_cycle definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_bc_acct_bill_cycle
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    account_id numeric(20,0) NOT NULL,
    home_registrant_id numeric(20,0) NOT NULL,
    bill_cycle_type varchar(2) NOT NULL,
    effective_time timestamp NOT NULL,
    expiration_time timestamp,
    lowest_level_home_be_id numeric(10,0),
    lowest_level_home_be_code varchar(256),
    creation_operator_id numeric(20,0),
    creation_department_id numeric(20,0),
    creation_time timestamp,
    modification_operator_id numeric(20,0),
    modification_department_id numeric(20,0),
    modification_time timestamp,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_bc_acct_bill_cycle.file_date);