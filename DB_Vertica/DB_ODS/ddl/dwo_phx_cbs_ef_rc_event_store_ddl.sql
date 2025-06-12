-- ${DB_ODS}.dwo_phx_cbs_ef_rc_event_store definition

CREATE TABLE ${DB_ODS}.dwo_phx_cbs_ef_rc_event_store
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    event_instance_id numeric(20,0) NOT NULL,
    object_id numeric(20,0),
    object_type varchar(1),
    pricing_object_instance_type varchar(1),
    pricing_object_instance_id numeric(20,0),
    plan_policy_id numeric(20,0) NOT NULL,
    processed_cycle_quantity numeric(10,0),
    successful_cycle_quantity numeric(10,0),
    last_cycle_start_time timestamp,
    last_cycle_end_time timestamp,
    last_subcycle_start_time timestamp,
    last_subcycle_end_time timestamp,
    last_execution_time timestamp,
    reference_date_for_cycle_start_day numeric(10,0),
    execution_flag varchar(1),
    status varchar(1),
    cdr_id numeric(20,0),
    rental_currency_type_id numeric(5,0),
    rental_amount numeric(20,0),
    expiration_time timestamp,
    home_be_id numeric(10,0) NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_phx_cbs_ef_rc_event_store.file_date);