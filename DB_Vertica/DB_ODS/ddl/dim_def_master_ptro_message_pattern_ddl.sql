-- FEED: 	message_pattern_master

CREATE TABLE DTPVTO.DIM_DEF_MASTER_PTRO_MESSAGE_PATTERN
(
    FILE_ID int NOT NULL,
    FILE_NAME varchar(600) NOT NULL,
    Pattern_ID Int,
    Name varchar(500),
	Actual_Name varchar(500),
    FILE_DATE date,
    EXECUTION_ID int,
    LOAD_DATE timestamp,
    LOAD_USER varchar(20),
    PROCESS_NAME varchar(150)
)
UNSEGMENTED ALL NODES
PARTITION BY (FILE_DATE);
