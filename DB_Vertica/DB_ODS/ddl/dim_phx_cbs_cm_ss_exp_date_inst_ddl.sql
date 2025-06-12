-- ${DB_ODS}.dim_phx_cbs_cm_ss_exp_date_inst definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_cm_ss_exp_date_inst
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    subscriber_id numeric(20,0) NOT NULL,
    expiration_time_of_status_1 timestamp NOT NULL,
    expiration_time_of_status_2 timestamp NOT NULL,
    expiration_time_of_status_3 timestamp NOT NULL,
    expiration_time_of_status_4 timestamp NOT NULL,
    expiration_time_of_status_5 timestamp NOT NULL,
    expiration_time_of_status_6 timestamp NOT NULL,
    expiration_time_of_status_7 timestamp NOT NULL,
    expiration_time_of_status_8 timestamp NOT NULL,
    expiration_time_of_status_9 timestamp NOT NULL,
    home_be_id numeric(10,0) NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_cm_ss_exp_date_inst.file_date);