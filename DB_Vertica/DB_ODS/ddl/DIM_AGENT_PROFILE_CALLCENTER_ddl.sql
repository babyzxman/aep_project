CREATE TABLE dtpvto.dim_agent_profile_callcenter
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,	
	global_id varchar(50),
    emp_fname_eng varchar(200),
    emp_lname_eng varchar(200),
    user_uid varchar(100),
    email varchar(100),
    mobile varchar(256),
    team varchar(200),
    unit varchar(200),
    department varchar(200),
    update_datetime date, 
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp NOT NULL,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dim_agent_profile_callcenter.file_date);