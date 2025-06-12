-- ${DB_ODS}.dwo_phx_cbs_rb_pps_loan_info definition

CREATE TABLE ${DB_ODS}.dwo_phx_cbs_rb_pps_loan_info
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    subscriber_id numeric(20,0) NOT NULL,
    subscribers_primary_identifier varchar(64),
    loan_account_book_type numeric(20,0) NOT NULL,
    initial_loan_amount numeric(20,0) NOT NULL,
    initial_loan_handling_fee numeric(20,0) NOT NULL,
    unpaid_loan_amount numeric(20,0) NOT NULL,
    unpaid_loan_handling_fee numeric(20,0) NOT NULL,
    latest_loan_payment_date timestamp NOT NULL,
    grace_period_before_forceful_collection timestamp NOT NULL,
    loan_transaction_end_time timestamp,
    record_insertion_time timestamp NOT NULL,
    penalty_for_overdue_unpaid_loan numeric(20,0),
    loan_transaction_id numeric(20,0),
    service_provider_id varchar(36),
    payment_priority numeric(10,0),
    loan_grade numeric(10,0),
    service_provider_id_1 varchar(32),
    handfee_free_date timestamp,
    repay_order varchar(1),
    repay_rule_ctrl varchar(6),
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_phx_cbs_rb_pps_loan_info.file_date);