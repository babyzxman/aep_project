-- ${DB_ODS}.dim_phx_cbs_deactivation definition

CREATE TABLE ${DB_ODS}.dim_phx_cbs_deactivation
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    tp_sub_key varchar(64),
    msisdn varchar(64),
    reason varchar(21),
    deactivationtime timestamp,
    activeenddate timestamp,
    barenddate timestamp,
    suspendenddate timestamp,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_phx_cbs_deactivation.file_date);
