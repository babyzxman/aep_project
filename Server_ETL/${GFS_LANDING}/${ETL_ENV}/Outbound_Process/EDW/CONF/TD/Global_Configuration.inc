#!/bin/ksh
#########################################################
# Global parameter for script under this Teradata project
#########################################################

HOME_PATH=${TDENV}
ScriptPath=${HOME_PATH}/EDW/Scripts/TD
TempPath=${HOME_PATH}/EDW/TEMP/TD
ConfigPath=${HOME_PATH}/EDW/CONF/TD

# For vertica
ConfigPathVC=${HOME_PATH}/EDW/CONF/VC
ConfigPathMySQL=${HOME_PATH}/EDW/CONF/MYSQL

BackupPath=/NFS_POOL/nfsedw106

################################################################
# Variable for master script use in Teradata Scripts
################################################################
MasterBteq=${ScriptPath}/Master_Bteq.sh
MasterMload=${ScriptPath}/Master_Mload.sh
MasterFxp=${ScriptPath}/Master_Fxp.sh
Master_Ncon=${ScriptPath}/Master_Ncon.sh
MasterFtp=${ScriptPath}/Mast_ftp.sh
CollectStat=${ScriptPath}/CollectStat.sh
CountData=${ScriptPath}/CountData.sh
MasterTransform=${ScriptPath}/Master_Transform.sh
MasterTransformPL=${ScriptPath}/Master_Transform_PL.sh
MasterCheckRI=${ScriptPath}/Master_CheckRI.sh
MasterReCheckRI=${ScriptPath}/Master_ReCheckRI.sh
MasterLoadTarget=${ScriptPath}/Master_Load_Target.sh
MasterAudit=${ScriptPath}/Master_Audit.sh
MasterMloadODS=${ScriptPath}/Master_Mload_To_ODS.ksh
MasterAuditODI=${ScriptPath}/Master_Audit_ODI.ksh

################################################################
# Variable for scripts path use in Teradata Scripts
################################################################
MloadPath=${ScriptPath}/Mload
MloadODSPath=${ScriptPath}/MloadODS
TransformPath=${ScriptPath}/Transform
CheckRIPath=${ScriptPath}/CheckRI
LoadTargetPath=${ScriptPath}/LoadToTarget
LoadSemanticPath=${ScriptPath}/LoadSemantic
OutboundPath=${ScriptPath}/Outbound
AuditPath=${ScriptPath}/Audit
Mining=${ScriptPath}/Mining
ReconcilePath=${ScriptPath}/Reconcile
LoadTblToStg=${ScriptPath}/LoadTblToStg
XMLPatternPath=${ScriptPath}/XML
ParamTempPath=${TempPath}/Param

################################################################
# Variable for log path use in Teradata Scripts
################################################################
ETL_DATE=${ETL_DATE:-`date '+%Y%m%d'`}
LogFilePath=${HOME_PATH}/EDW/LOG/TD
ControlMLogPath=${HOME_PATH}/EDW/LOG/CONTROLM
ProcessLogPath=${LogFilePath}/Process/${ETL_DATE}
MloadLogPath=${LogFilePath}/Mload/${ETL_DATE}
TransformLogPath=${LogFilePath}/Transform/${ETL_DATE}
CheckRILogPath=${LogFilePath}/CheckRI/${ETL_DATE}
LoadTargetLogPath=${LogFilePath}/LoadToTarget/${ETL_DATE}
LoadSemanticLogPath=${LogFilePath}/LoadSemantic/${ETL_DATE}
SurrogateKeyLogPath=${LogFilePath}/SurrogateKey/${ETL_DATE}
OutboundLogPath=${LogFilePath}/Outbound/${ETL_DATE}
AuditLogPath=${LogFilePath}/Audit/${ETL_DATE}
TmpPath=${HOME_PATH}/EDW/TEMP/TD
MiningLogPath=${LogFilePath}/Mining/${ETL_DATE}
PurgeLogPath=${LogFilePath}/Purge/${ETL_DATE}
UnloadLogPath=${LogFilePath}/Unload/${ETL_DATE}
ReconcileLogPath=${LogFilePath}/Reconcile/${ETL_DATE}
XMLLogPath=${LogFilePath}/XML/${ETL_DATE}
ODILogPath_T1=${LogFilePath}/ODILoad/${ETL_DATE}
ODILogPath_T2=${LogFilePath}/ODITransform/${ETL_DATE}
ODILogPath_T3=${LogFilePath}/ODISemantic/${ETL_DATE}
ODILogPath_AD=${LogFilePath}/ODIAudit/${ETL_DATE}
ODILogPath_OB=${LogFilePath}/ODIOutbound/${ETL_DATE}
LoadTPTLogPath=${LogFilePath}/TPT/${ETL_DATE}
TPTErrLogPath=${LogFilePath}/TPT_ERROR/${ETL_DATE}

################################################################
# Variable for remove spacial symbol character for FastExport Teradata utilities
################################################################

dlmtvchar=${ScriptPath}/dlmt_vchar.so
dlmtvcharlinux=${ScriptPath}/dlmt_vchar_linux.so

################################################################
# Variable for global parameter
################################################################
SKEY_CONFIG="SurrogateKey_Configuration.cfg"
SurogateKeySQL="${ScriptPath}/Gen_Surrogate_Key.sql"
SurogateKeySQLMin="${ScriptPath}/Gen_Surrogate_Key_Min.sql"
RiConfig="Table_CheckRI.cfg"
RiConfigFile="${ConfigPath}/${RiConfig}"
FTP_CONFIG="${ConfigPath}/File_Transfer_Configuration.cfg"
CDR_Delay_CONFIG="${ConfigPath}/Table_CDR_Delay.cfg"
STD_ErrorConfigFile="${ConfigPath}/Standard_Error_Group.cfg"

################################################################
# Sessions for Teradata utilities                              #
################################################################

# Number of Multiload sessions.
MAXMLOADSESSIONS=8
MINMLOADSESSIONS=4

# Number of BTEQ sessions.
BTQSESSIONS=4

# Number of FastLoad sessions.
MAXFLOADSESSIONS=4
MINFLOADSESSIONS=4

# Number of FastExport sessions.
MAXFEXPSESSIONS=8
MINFEXPSESSION=4

RETURN_CODE=0
ERROR_MSG=""

ETL_TIMESTAMP=`date +"%Y-%m-%d %H:%M:%S"`
MAX_TIMESTAMP="9999-12-31 23:59:59"

SMS_REMOTE_SERVER="ssh istuxsms@libra67.lb1.tac.co.th umessenger"

# Tier2 Check previous businessdate run complete flag
CHK_PREV_BUSINESSDATE_FLAG="Y"
#cat ~${LOGNAME}/EDW.cfg > ${TmpPath}/Tmp.${LOGNAME}

#########################################################
# Global Function for script under this Teradata project
#########################################################

. ${ConfigPath}/Function_Component.inc  # -- Global parameter file for Teradata
. ${ConfigPath}/OPER.cfg  							# -- Include email and telephone for operation team
. ${ConfigPath}/Group_User.cfg          # -- Include email and telephone for send to user.

#########################################################
# Variable for campaign outbound processes to Litium system
#########################################################
NO_OF_OB_CMPGN_HIST_FILE=2
NO_OF_OB_CMPGN_MASTER_FILE=2

Func_Create_Log_Path
Func_Get_CTLFW_Database
Func_Get_BKey_Database

################################################################
# Variable for master script use in Teradata Scripts
################################################################
MasterTPT=${ScriptPath}/Master_TPT.sh

################################################################
# Variable for log path use in Teradata Scripts
################################################################
TPTPath=/opt/teradata/client/14.00/tbuild
TPTLogPath=/opt/teradata/client/14.00/tbuild/logs

################################################################
# Sessions for Teradata utilities                              #
################################################################

# Number of TPT sessions.
MAXTPTSESSIONS=8
MINTPTSESSIONS=4

TPT_PARALLEL_SESSION=2

############################################################################
# Variable Waiting Time and Frequency Time for Control File Separate       #
############################################################################

# For Queue Name DTAC
WaitTimeDTAC_CBS=60
WaitTimeDTAC_CDR=0
WaitTimeDTAC_PRM=60
WaitTimeDTAC_SOF=60
WaitTimeDTAC_UVC=60
WaitTimeDTAC_OTHERS=0
FrequencyDTAC_CBS=2
FrequencyDTAC_CDR=0
FrequencyDTAC_PRM=2
FrequencyDTAC_SOF=2
FrequencyDTAC_UVC=2
FrequencyDTAC_OTHERS=0

# For Queue Name DTN
WaitTimeDTN_CBS=60
WaitTimeDTN_CDR=0
WaitTimeDTN_PRM=60
WaitTimeDTN_SOF=60
WaitTimeDTN_UVC=60
WaitTimeDTN_OTHERS=0
FrequencyDTN_CBS=2
FrequencyDTN_CDR=0
FrequencyDTN_PRM=2
FrequencyDTN_SOF=2
FrequencyDTN_UVC=2
FrequencyDTN_OTHERS=0



