-- ${DB_ODS}.dim_phx_cbs_pm_offering_lang definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_pm_offering_lang
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    offering_logo numeric(20,0) NOT NULL,
    language varchar(10) NOT NULL,
    name varchar(256) NOT NULL,
    offering varchar(128),
    offering_description varchar(4000),
    tenant_id numeric(5,0) NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_pm_offering_lang.file_date);