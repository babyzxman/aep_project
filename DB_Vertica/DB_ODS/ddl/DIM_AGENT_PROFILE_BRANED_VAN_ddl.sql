CREATE TABLE dtpvto.dim_agent_profile_braned_van
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,	
	user_lan varchar(100),
    partner_code varchar(30),
    email varchar(100),
    location_code int,
    location_name varchar(600),
    agent_code int,
    seller_id int,
    first_name varchar(200),
    last_name varchar(200),
    local_id int,
    global_id int,
    agent_status varchar(150),
    start_date date,
    resign_date date,
    effective_date date,
    channel varchar(30),
    record_date date,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp NOT NULL,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_agent_profile_braned_van.file_date);