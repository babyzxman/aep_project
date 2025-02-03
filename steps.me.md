------------------------------------------------------------
How to config (OLAP -> AEP to AEP)
------------------------------------------------------------
Server_ETL\GFS_LANDING\config\
    - Ebiz_OLAP_USAGE_Loading.cfg    (add line config)
    - Ebiz_OLAP_USAGE_Transform.cfg  (add line config)
    - <Process Name>.cfg

Server_ETL\GFS_LANDING\config\script\
    - control\<Process Name>.sh
    - transform\Transform_OLAP_<Area>_<Process Name>_001.sql
                                                     ...
    - transform\Transform_OLAP_<Area>_<Process Name>_XXX.sql
    - validate\PreValidate_OLAP_<Area>_<Process Name>.sh
    - validate\PostValidate_OLAP_<Area>_<Process Name>.sh


add new data on control table
select * from DTDVTL.T_OLAP_VALIDATE_CFG where PROCESS_NAME = 'USAGE_FCT_MAU_DTAC_CHNL';
delete from DTDVTL.T_OLAP_VALIDATE_CFG where PROCESS_NAME = 'USAGE_FCT_MAU_DTAC_CHNL';
insert into DTDVTL.T_OLAP_VALIDATE_CFG (PROCESS_NAME, SOURCE_VALIDATE_FLAG, PRE_VALIDATE_FLAG, POST_VALIDATE_FLAG) values ('USAGE_FCT_MAU_DTAC_CHNL','Y','Y','Y');



------------------------------------------------------------
How to config (OLAP -> AEP to VC)
------------------------------------------------------------
Server_ETL\GFS_LANDING\config\
    - Ebiz_OLAP_VC2VCDM_Loading.cfg    (add line config)
        +
            #Marketing Data Platform - Report Automation
            VC2VCDM_FCT_MAU_DTAC_CHNL|DAILY_SUMMARY|EDWOACS|FCT_MAU_DTAC_CHNL|DTPVTA.FCT_MAU_DTAC_CHNL|BUSINESS_DATE

    - <Process Name>.cfg
        + Ebiz_OLAP_Loading_Jc.ksh VC2VCDM VC2VCDM_FCT_MAU_DTAC_CHNL

Server_ETL\GFS_LANDING\config\script\
    - control\<Process Name>.sh


------------------------------------------------------------
How to execute
------------------------------------------------------------
Server_ETL\GFS_LANDING\config\script\control
    - <Process Name>.sh


./USAGE_FCT_MAU_DTAC_CHNL.sh <Business_Date>

./VC2VCDM_FCT_MAU_DTAC_CHNL.sh <Business_Date>
