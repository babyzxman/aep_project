#########################################################
# Global parameter for script under this Teradata project
#########################################################

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

CONFIG_PATH=${HOME_PATH}/EDW/CONF/TD
CONFIG_NAME="Database_Configuration.cfg"

# If Database is null set to default database (edw)
if ! [ ${DB} ]; then
  DB=edw
fi

#########################################################
# Variable for Connect to Teradata
#########################################################
TPID=`grep ^TPID\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f2 -d'|'`
TGDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f2 -d'|'`
TGTVWDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f3 -d'|'`
UTLDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f4 -d'|'`
STGDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f5 -d'|'`
STGVWDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f6 -d'|'`
TGTVDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f7 -d'|'`
TMPDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f8 -d'|'`
ODSVWDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f9 -d'|'`
TXVDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f10 -d'|'`
SRPCDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f12 -d'|'`   
TODSDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f11 -d'|'`
GCFRDB=`grep ^gcfr\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f3 -d'|'`
OPSVRDB=`grep ^${DB}\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f2 -d'|'`

# Add by G-Able
# 2021-01-15
TGTDB=${TGDB}

# Add by G-Able
# 2020-10-15
# investigate find area of table
# where's tier? (tier1, tier2, tier2)
if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -eq 2 ]; then

TPID="${TPID}_A_TPID_A"
TGDB="${TGDB}_A_TGDB_A"
TGTVWDB="${TGTVWDB}_A_TGTVWDB_A"
UTLDB="${UTLDB}_A_UTLDB_A"
STGDB="${STGDB}_A_STGDB_A"
STGVWDB="${STGVWDB}_A_STGVWDB_A"
TGTVDB="${TGTVDB}_A_TGTVDB_A"
TMPDB="${TMPDB}_A_TMPDB_A"
ODSVWDB="${ODSVWDB}_A_ODSVWDB_A"
TXVDB="${TXVDB}_A_TXVDB_A"
SRPCDB="${SRPCDB}_A_SRPCDB_A"
TODSDB="${TODSDB}_A_TODSDB_A"
GCFRDB="${GCFRDB}_A_GCFRDB_A"

fi

# Add by G-Able support sub script Export_OB_SUM_NUMBER.sh
# 2020-09-22
# new Clerify


#*****************************************************************************************
#  Database configuration
#*****************************************************************************************
DB_STAGE="DTDVTT"
DB_ODS="DTDVTO"
DB_AGG="DTDVTA"
DB_OPR="DTDVTA_OPR"
DB_TRG="DTDVTC"
DB_COMMON="DTDVTC"
DB_BASE="DTDVTB"
DB_MN="DTDVTA_MN"
DB_CONTROL="DTDVTL"
DB_CI="DTDVTT_CI"
DB_DASH="DTDVTA_DASH"

