-- ${DB_ODS}.dwo_phx_bml_subdebit definition

CREATE TABLE ${DB_ODS}.dwo_phx_bml_subdebit
(
    file_id int NOT NULL,
    file_name varchar(600) NOT NULL,
    subscriberkey varchar(63),
    oweddatetime timestamp,
    fillfee float,
    owedfee float,
    status int,
    actualprice float,
    curentowedfee float,
    transactionid varchar(60),
    cpid varchar(30),
    serviceid varchar(32),
    servicetype varchar(4),
    contentid varchar(32),
    contenttype varchar(4),
    productkey int,
    policykey int,
    renttype int,
    offerid varchar(24),
    offercode varchar(32),
    offerordercode varchar(32),
    lastfilltime timestamp,
    file_date date NOT NULL,
    execution_id int NOT NULL,
    load_date timestamp,
    load_user varchar(80) NOT NULL,
    process_name varchar(600) NOT NULL
)
PARTITION BY (dwo_phx_bml_subdebit.file_date);