-- ${DB_ODS}.dwo_phx_cbs_pe_free_unit definition

CREATE TABLE ${DB_ODS}.dwo_phx_cbs_pe_free_unit
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    free_unit_id numeric(20,0) NOT NULL,
    customer_id numeric(20,0) NOT NULL,
    free_unit_owner_type varchar(1),
    free_unit_owner_id numeric(20,0),
    additional_free_unit_owner_type varchar(1),
    additional_free_unit_owner_id numeric(20,0),
    free_unit_type_id numeric(20,0) NOT NULL,
    renewal_policy_id numeric(20,0) NOT NULL,
    renewal_flag varchar(1),
    free_unit_source_type varchar(1) NOT NULL,
    free_unit_source_id numeric(20,0) NOT NULL,
    original_source_type varchar(1) NOT NULL,
    original_source_id numeric(20,0) NOT NULL,
    original_free_unit_id numeric(20,0),
    initial_free_unit_amount numeric(20,0),
    reserved_amount numeric(20,0),
    current_free_unit_amount numeric(20,0) NOT NULL,
    rollover_cycle_id numeric(20,0) NOT NULL,
    expiration_time timestamp NOT NULL,
    effective_time timestamp NOT NULL,
    offering_payment_relationship varchar(1),
    balance_in_last_bill_cycle numeric(20,0),
    creation_time timestamp NOT NULL,
    home_be_id numeric(10,0) NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_phx_cbs_pe_free_unit.file_date);