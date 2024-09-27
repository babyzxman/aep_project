/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_FCT_TRANS_POINT_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_FCT_TRANS_POINT_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_FCT_TRANS_POINT
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
(
#  ---------------------------------------------------------------------
#  1.0       Win W.             2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE PARTITION BEFORE INSERT DATA TO TABLE--
 SELECT DROP_PARTITIONS ('EDWACS.LY_FCT_TRANS_POINT','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_FCT_TRANS_POINT
(
    NOTIFICATION_ID ,
    EVENT_BEGIN_TIME ,
    EVENT_TYPE ,
    CUST_KEY ,
    IDNT_NBR ,
    LOYALTY_CUSTOMER_ID ,
    TRANSACTION_ID ,
    TRANSACTION_DATE ,
    TRANSACTION_TYPE ,
    POINTS_TYPE ,
    POINTS ,
    HD_LOADDATE ,
    SOURCE ,
    PAR_KEY ,
    VC_PAR_KEY ,
    VC_SYN_DATE 
)
SELECT    
    NOTIFICATION_ID ,
    EVENT_BEGIN_TIME ,
    EVENT_TYPE ,
    CUST_KEY ,
    IDNT_NBR ,
    LOYALTY_CUSTOMER_ID ,
    TRANSACTION_ID ,
    TRANSACTION_DATE ,
    TRANSACTION_TYPE ,
    POINTS_TYPE ,
    POINTS ,
    HD_LOADDATE ,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_FCT_TRUEYOU_TRANS_POINT

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






