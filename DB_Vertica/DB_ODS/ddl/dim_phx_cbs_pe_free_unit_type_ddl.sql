-- ${DB_ODS}.dim_phx_cbs_pe_free_unit_type definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_pe_free_unit_type
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    free_unit_type_id numeric(20,0) NOT NULL,
    free_unit_type_code varchar(64) NOT NULL,
    free_unit_type_name varchar(64) NOT NULL,
    measurement_unit_id numeric(10,0) NOT NULL,
    charge_code_group_id numeric(20,0),
    status_time timestamp,
    effective_time timestamp NOT NULL,
    expiration_time timestamp NOT NULL,
    priority numeric(10,0),
    creation_time timestamp,
    description varchar(4000),
    status varchar(1) NOT NULL,
    lowest_level_home_be_code varchar(256),
    lowest_level_home_be_id numeric(10,0),
    usage_type varchar(1) NOT NULL,
    instance_priority varchar(1),
    default_validity_days_for_adjustment numeric(10,0),
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_pe_free_unit_type.file_date);