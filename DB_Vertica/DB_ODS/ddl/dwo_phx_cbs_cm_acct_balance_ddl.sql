-- ${DB_ODS}.dwo_phx_cbs_cm_acct_balance definition

CREATE TABLE ${DB_ODS}.dwo_phx_cbs_cm_acct_balance
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    balance_account_id numeric(20,0) NOT NULL,
    account_id numeric(20,0) NOT NULL,
    second_owner_type varchar(1),
    second_owner_id numeric(20,0),
    balance_type_id numeric(20,0) NOT NULL,
    balance numeric(20,0),
    initial_balance numeric(20,0),
    reserved_amount numeric(20,0),
    settled_amount numeric(20,0),
    balance_book_source_type varchar(1) NOT NULL,
    balance_book_source_id numeric(20,0) NOT NULL,
    original_balance_source_type varchar(1) NOT NULL,
    original_balance_source_id numeric(20,0) NOT NULL,
    initial_balance_account_id numeric(20,0),
    effective_time timestamp,
    expiration_time timestamp,
    creation_time timestamp NOT NULL,
    last_update_time timestamp,
    previous_bill_cycle_amount numeric(20,0),
    policy_cycle_id numeric(20,0) NOT NULL,
    subscriber_id numeric(20,0) NOT NULL,
    previous_previous_bill_cycle_amount numeric(20,0),
    renewal_policy_id numeric(20,0) NOT NULL,
    renewal_flag varchar(1),
    home_be_id numeric(10,0) NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_phx_cbs_cm_acct_balance.file_date);