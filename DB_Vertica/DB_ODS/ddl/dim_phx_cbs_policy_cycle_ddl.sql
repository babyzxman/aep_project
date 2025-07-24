-- DTPVTO.dim_phx_cbs_policy_cycle definition

CREATE TABLE DTPVTO.dim_phx_cbs_policy_cycle
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    policy_cycle_id numeric(20,0) NOT NULL,
    policy_cycle_name varchar(64),
    duration_unit_type varchar(1),
    duration_unit_length numeric(5,0),
    cycle_class varchar(1),
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_policy_cycle.file_date);