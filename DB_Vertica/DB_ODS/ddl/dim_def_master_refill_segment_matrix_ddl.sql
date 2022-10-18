-- FEED: 	master_refill_segment_matrix

CREATE TABLE DTPVTO.dim_def_master_refill_segment_matrix
(
    FILE_ID int NOT NULL,
    FILE_NAME varchar(600) NOT NULL,
    SEGMENT_NAME varchar(100),
    SILENT_TIER varchar(100),
    SILENT_OUTGOING_DAY_MIN int,
    SILENT_OUTGOING_DAY_MAX int,
    REFILL_BASE_AMOUNT_MIN int,
    REFILL_BASE_AMOUNT_MAX int,
    SIM_SPECIAL_SEGMENT_FLAG varchar(50),
    REFILL_VOICE_SEGMENT_FLAG varchar(10),
    REFILL_READY_SIM_SEGMENT_FLAG varchar(10),
    ACTIVE_SUSPEND_PACK_300_FLAG varchar(10),
    FILE_DATE date,
    EXECUTION_ID int,
    LOAD_DATE timestamp,
    LOAD_USER varchar(20),
    PROCESS_NAME varchar(150)
)
PARTITION BY (FILE_DATE);
