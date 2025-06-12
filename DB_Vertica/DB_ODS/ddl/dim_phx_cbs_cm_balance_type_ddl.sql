-- ${DB_ODS}.dim_phx_cbs_cm_balance_type definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_cm_balance_type
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    balance_type_id numeric(20,0) NOT NULL,
    currency_type_id numeric(5,0) NOT NULL,
    interest_rate_id numeric(20,0),
    fee_restriction_scenario_id numeric(20,0),
    balance_type_name varchar(64),
    balance_type varchar(1),
    control_flag varchar(24),
    upper_limit_on_prepayment numeric(20,0),
    priority numeric(5,0),
    description varchar(4000),
    effective_time timestamp,
    expiration_time timestamp,
    creation_operator_id numeric(20,0),
    creation_department_id numeric(20,0),
    creation_time timestamp,
    modification_operator_id numeric(20,0),
    modification_department_id numeric(20,0),
    modification_time timestamp,
    status varchar(1) NOT NULL,
    lowest_level_home_be_id numeric(10,0),
    lowest_level_home_be_code varchar(256),
    balance_type_code varchar(64) NOT NULL,
    instance_priority varchar(1),
    default_validity_days_for_adjustment numeric(10,0),
    payment_limit_type varchar(1),
    payment_limit_value numeric(20,0),
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_cm_balance_type.file_date);