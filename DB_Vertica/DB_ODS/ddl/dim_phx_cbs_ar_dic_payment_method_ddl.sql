-- ${DB_ODS}.dim_phx_cbs_ar_dic_payment_method definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_ar_dic_payment_method
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    payment_method_id varchar(6) NOT NULL,
    balance_type_id numeric(20,0),
    payment_method_type varchar(1) NOT NULL,
    payment_method_description varchar(64) NOT NULL,
    write_off_priority numeric(3,0) NOT NULL,
    gui_display_id numeric(3,0) NOT NULL,
    status varchar(1) NOT NULL,
    operator_id varchar(64) NOT NULL,
    department_id varchar(64) NOT NULL,
    creation_time timestamp NOT NULL,
    status_time timestamp NOT NULL,
    remarks varchar(128),
    lowest_level_home_be_id numeric(10,0) NOT NULL,
    lowest_level_home_be_code varchar(256),
    home_management_region_id numeric(20,0),
    home_management_region_code varchar(256),
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_ar_dic_payment_method.file_date);