-- ${DB_ODS}.dim_phx_cbs_pe_accm_type definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_pe_accm_type
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    accumulator_type_id numeric(20,0) NOT NULL,
    accumulator_type_code varchar(64) NOT NULL,
    accumulator_type_name varchar(64) NOT NULL,
    accumulator_classification varchar(1),
    accumulator_owner_type varchar(1),
    accumulator_scope_type varchar(1),
    accumulator_scope_id numeric(20,0),
    measurement_major_category varchar(1),
    measurement_unit_id numeric(10,0) NOT NULL,
    accumulation_cycle_type_id numeric(20,0) NOT NULL,
    negative_flag varchar(1) NOT NULL,
    continue_accumulation_upon_associated_offering_expiration varchar(1) NOT NULL,
    accumulation_level varchar(1),
    accumulator_application_classification varchar(1),
    plan_id numeric(20,0),
    billing_incentive_accumulation_object long varchar(1048576),
    effective_time timestamp NOT NULL,
    expiration_time timestamp NOT NULL,
    status varchar(1) NOT NULL,
    lowest_level_home_be_code varchar(256),
    lowest_level_home_be_id numeric(10,0),
    creation_time timestamp,
    content_accumulator_flag varchar(1),
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_pe_accm_type.file_date);