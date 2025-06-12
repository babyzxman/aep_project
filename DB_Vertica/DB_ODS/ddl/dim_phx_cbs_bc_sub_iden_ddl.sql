-- ${DB_ODS}.dim_phx_cbs_bc_sub_iden definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_bc_sub_iden
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    subscriber_identifier_id numeric(20,0) NOT NULL,
    subscriber_id numeric(20,0) NOT NULL,
    owner_register_customer_id numeric(20,0) NOT NULL,
    network_type varchar(1),
    identity_type varchar(4) NOT NULL,
    identity_number varchar(64) NOT NULL,
    primary_identity_flag varchar(1) NOT NULL,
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
PARTITION BY (dim_phx_cbs_bc_sub_iden.file_date);