-- DTPVTO.dim_phx_cbs_policy_attribute definition

CREATE TABLE DTPVTO.dim_phx_cbs_policy_attribute
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    plan_policy_id numeric(22,0) NOT NULL,
    id10_value varchar(512),
    policy_attribute_name varchar(256),
    policy_attribute_code varchar(128) NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_policy_attribute.file_date);