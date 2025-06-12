-- ${DB_ODS}.dim_phx_vrbt_content_tariff definition

CREATE TABLE ${DB_ODS}.dim_phx_vrbt_content_tariff
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    recid int,
    applytime timestamp,
    expiretime timestamp,
    spid varchar(50),
    serviceid varchar(50),
    servicetype varchar(30),
    syspkey int,
    price int,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_vrbt_content_tariff.file_date);