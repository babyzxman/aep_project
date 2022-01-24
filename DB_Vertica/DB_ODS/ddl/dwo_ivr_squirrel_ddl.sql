CREATE TABLE ${DB_ODS}.dwo_ivr_squirrel
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    mobile_number varchar(200) NOT NULL,
    campaign_code varchar(200) NOT NULL,
    offer_code varchar(200) NOT NULL,
    status varchar(100) NOT NULL,
    question_layer1 varchar(10),
    question_layer2 varchar(10),H10
    question_layer3 varchar(10),
    question_layer4 varchar(10),
    question_layer5 varchar(10),
    question_layer6 varchar(10),
    update_date_time timestamp NOT NULL,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (file_date);