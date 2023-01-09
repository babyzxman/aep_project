-- DTTVTO.dwo_omr_ext_campaign_outbound definition
-- DTTVTO.dwo_omr_ext_campaign_outbound definition

CREATE TABLE DTPVTO.dwo_omr_ext_campaign_outbound
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    id varchar(250),
    task_start_date timestamp,
    campaign_type varchar(100),
    campaign_name varchar(250),
    task_end_date timestamp,
    status varchar(50),
    no_of_attempt numeric(18,2),
    result varchar(100),
    reason varchar(200),
    owner varchar(50),
    description varchar(500),
    customer_no varchar(100),
    subscriber_no varchar(100),
    dom_arpu_avg_3m numeric(18,2),
    product_type varchar(50),
    campaign_detail varchar(250),
    offer_detail varchar(250),
    created_by varchar(50),
    created_date timestamp,
    last_changed_by varchar(100),
    last_changed_time timestamp,
    sbscrpn_id int,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
);
