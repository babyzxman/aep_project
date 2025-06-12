-- ${DB_ODS}.dim_phx_cbs_bc_offering_prop definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_bc_offering_prop
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    offering_additional_property_instance_id numeric(20,0) NOT NULL,
    owner_register_customer_id numeric(20,0) NOT NULL,
    offering_subscription_instance_id numeric(20,0) NOT NULL,
    offering_id numeric(20,0) NOT NULL,
    property_id numeric(20,0) NOT NULL,
    property_code varchar(32) NOT NULL,
    complex_attribute_flag varchar(1) NOT NULL,
    effective_date timestamp NOT NULL,
    expiration_date timestamp NOT NULL,
    property_value varchar(64),
    complex_property_of_offering_instance varchar(4000),
    creator_id numeric(20,0),
    department_of_creator numeric(20,0),
    creation_time timestamp,
    last_modification_operator_id numeric(20,0),
    department_of_modification_operator numeric(20,0),
    last_modification_time timestamp,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_bc_offering_prop.file_date);