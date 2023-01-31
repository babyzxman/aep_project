CREATE TABLE dtpvto.dwo_telesale_lead
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    pds_import_date timestamp,
    camp_group varchar(50),
    project_group varchar(50),
    project_sub_group varchar(50),
    campaign_name varchar(200),
    campaign_code varchar(50),
    campaign_trans_id varchar(50),
    dref_id int,
    dref_campaign_name varchar(400),
    full_name varchar(200),
    contact_no1 varchar(256), 
    contact_no2 varchar(256), 
    cust_grade varchar(200),
    propensity_buy varchar(200),
    lead_consent_status varchar(200),
    lead_sales varchar(100),
	interest_product varchar(200), 
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp NOT NULL,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_telesale_lead.file_date);