/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_MNTH_GA_PO_SURVIVAL
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_GA_PO_SURVIVAL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Watcharin KO.        2022-05-11       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-------------------------------------------------------------
-------------------- Merge data to target -------------------
-------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      SRC_MNTH_ID
     ,MNTH_ID
     ,DAY_ID
     ,SUBR_ID
     ,SBSCRPN_ID
     ,LAST_SBSCRPN_ID
     ,M01_ACTV_SUBR_FLG
     ,M02_ACTV_SUBR_FLG
     ,M03_ACTV_SUBR_FLG
     ,M04_ACTV_SUBR_FLG
     ,M05_ACTV_SUBR_FLG
     ,M06_ACTV_SUBR_FLG
     ,M07_ACTV_SUBR_FLG
     ,M08_ACTV_SUBR_FLG
     ,M09_ACTV_SUBR_FLG
     ,M10_ACTV_SUBR_FLG
     ,M11_ACTV_SUBR_FLG
     ,M12_ACTV_SUBR_FLG
     ,M01_SSPND_SUBR_FLG
     ,M02_SSPND_SUBR_FLG
     ,M03_SSPND_SUBR_FLG
     ,M04_SSPND_SUBR_FLG
     ,M05_SSPND_SUBR_FLG
     ,M06_SSPND_SUBR_FLG
     ,M07_SSPND_SUBR_FLG
     ,M08_SSPND_SUBR_FLG
     ,M09_SSPND_SUBR_FLG
     ,M10_SSPND_SUBR_FLG
     ,M11_SSPND_SUBR_FLG
     ,M12_SSPND_SUBR_FLG
     ,M01_REVN
     ,M02_REVN
     ,M03_REVN
     ,M04_REVN
     ,M05_REVN
     ,M06_REVN
     ,M07_REVN
     ,M08_REVN
     ,M09_REVN
     ,M10_REVN
     ,M11_REVN
     ,M12_REVN
     ,M01_CLT_PKG_FEE
     ,M01_PKG_FEE
     ,M02_PKG_FEE
     ,M03_PKG_FEE
     ,M04_PKG_FEE
     ,M05_PKG_FEE
     ,M06_PKG_FEE
     ,M07_PKG_FEE
     ,M08_PKG_FEE
     ,M09_PKG_FEE
     ,M10_PKG_FEE
     ,M11_PKG_FEE
     ,M12_PKG_FEE
     ,M04_PKG_GRP_CD
     ,M05_PKG_GRP_CD
     ,M04_PKG_GRP_NM
     ,M05_PKG_GRP_NM
     ,REC_START_DT
     ,REC_END_DT
     ,REC_DELETED_FLAG
     ,CTL_ID
     ,INS_PROC_NAME
     ,INS_TXF_BATCHID
     ,UPD_PROC_NAME
     ,UPD_TXF_BATCHID
     ,BUSINESS_DATE
)
SELECT
      CAST('${MONTH_ID}' AS INTEGER) AS SRC_MNTH_ID
     ,MNTH_ID
     ,DAY_ID
     ,SUBR_ID
     ,SBSCRPN_ID
     ,LAST_SBSCRPN_ID
     ,M01_ACTV_SUBR_FLG
     ,M02_ACTV_SUBR_FLG
     ,M03_ACTV_SUBR_FLG
     ,M04_ACTV_SUBR_FLG
     ,M05_ACTV_SUBR_FLG
     ,M06_ACTV_SUBR_FLG
     ,M07_ACTV_SUBR_FLG
     ,M08_ACTV_SUBR_FLG
     ,M09_ACTV_SUBR_FLG
     ,M10_ACTV_SUBR_FLG
     ,M11_ACTV_SUBR_FLG
     ,M12_ACTV_SUBR_FLG
     ,M01_SSPND_SUBR_FLG
     ,M02_SSPND_SUBR_FLG
     ,M03_SSPND_SUBR_FLG
     ,M04_SSPND_SUBR_FLG
     ,M05_SSPND_SUBR_FLG
     ,M06_SSPND_SUBR_FLG
     ,M07_SSPND_SUBR_FLG
     ,M08_SSPND_SUBR_FLG
     ,M09_SSPND_SUBR_FLG
     ,M10_SSPND_SUBR_FLG
     ,M11_SSPND_SUBR_FLG
     ,M12_SSPND_SUBR_FLG
     ,M01_REVN
     ,M02_REVN
     ,M03_REVN
     ,M04_REVN
     ,M05_REVN
     ,M06_REVN
     ,M07_REVN
     ,M08_REVN
     ,M09_REVN
     ,M10_REVN
     ,M11_REVN
     ,M12_REVN
     ,M01_CLT_PKG_FEE
     ,M01_PKG_FEE
     ,M02_PKG_FEE
     ,M03_PKG_FEE
     ,M04_PKG_FEE
     ,M05_PKG_FEE
     ,M06_PKG_FEE
     ,M07_PKG_FEE
     ,M08_PKG_FEE
     ,M09_PKG_FEE
     ,M10_PKG_FEE
     ,M11_PKG_FEE
     ,M12_PKG_FEE
     ,M04_PKG_GRP_CD
     ,M05_PKG_GRP_CD
     ,M04_PKG_GRP_NM
     ,M05_PKG_GRP_NM
     ,'${DATE_DATE} 00:00:00'::timestamp AS REC_START_DT
     ,'9999-12-31 23:59:59'::timestamp AS REC_END_DT
     ,'0'::INTEGER AS REC_DELETED_FLAG
     ,'0'::INTEGER AS CTL_ID
     ,'SUB_MNTH_GA_PO_SURVIVAL' AS INS_PROC_NAME
     ,NULL AS INS_TXF_BATCHID
     ,NULL AS UPD_PROC_NAME
     ,NULL AS UPD_TXF_BATCHID
     ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_AGG}.DAIL_GA_PO_SURVIVAL;

SELECT DROP_PARTITIONS('${DB_AGG}.MNTH_GA_PO_SURVIVAL',CAST('${MONTH_ID}' AS INTEGER),CAST('${MONTH_ID}' AS INTEGER),'true');
