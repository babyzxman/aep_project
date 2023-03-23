#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_DGT_DAIL_GA.sh
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-07-07 :                   Change .sql To .sh and Convert encoding
# 2023-03-07 : Watcharin KO.     SR115266 Summary Detail Project
#                                Add 7 columns in prepaid only 
#                                column 'DIST_CHNL','PRTNR_CD','PRTNR_NM','SIM_TYPE_GRP','SIM_TYPE_SUB'
#                                       'MONTH_ID','YEAR_ID'
##################################################################################################


#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

SCRIPT=`echo "
DROP TABLE IF EXISTS ${STGDB}.TEMP_MAST_SIM_TYPE;

CREATE TABLE ${STGDB}.TEMP_MAST_SIM_TYPE (
SPCL_TYPE_CD VARCHAR(5),
SIM_TYPE_GRP VARCHAR(25),
SIM_TYPE_SUB VARCHAR(40)
) SEGMENTED BY HASH(SPCL_TYPE_CD) ALL NODES;

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('12','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('13','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('18','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('21','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('27','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('32','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('42','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('45','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('51','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('53','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('55','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('68','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('71','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('76','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('77','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('80','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('81','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('82','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('92','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A01','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A03','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A06','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A12','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A13','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A14','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A15','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A19','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A29','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A34','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A39','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A41','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A42','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A47','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A48','Mass','Go Plern');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A49','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A50','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A52','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A53','Mass','Go Plern');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A54','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A55','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A57','Migrant','Myanmar');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A58','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A60','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A65','Mass','Go Plern');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A66','Mass Muffin','Muffin Thai');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A67','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A68','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A73','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A74','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A82','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A91','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A92','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A98','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A99','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B01','Mass','Simple');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B04','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B05','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B06','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B1','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B11','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B13','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B18','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B19','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B2','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B20','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B23','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B33','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B34','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B37','Migrant','Cambodia');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B38','Migrant','Cambodia');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B39','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B43','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B45','Mass','Social Hero');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B46','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B47','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B48','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B49','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B53','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B54','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B55','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B63','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B64','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B65','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B66','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B68','Mass Other','4G SIM');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B69','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B75','Mass Muffin','Muffin Cambodia');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B77','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B78','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B79','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B83','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B84','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B85','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B86','Mass Teen','Virus Van');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B88','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B90','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B91','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B92','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B95','Mass Free','Gift sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B96','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B97','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B98','Mass','Go Plern');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B99','Mass','Super 4G');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('C0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('C05','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('C7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D01','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D02','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D03','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D06','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D08','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D21','Migrant','Myanmar');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D22','Migrant','Myanmar');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D23','Migrant','Myanmar');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D24','Mass','Go Plern');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D25','Mass Free','Gift sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D26','Mass Finland','Finland');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D28','Mass Finland','Finland');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D29','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D32','Mass Other','NoLimit Sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D33','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D34','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D38','Mass Free','Device Bundle Wiko');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D45','Migrant','Myanmar ');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D46','Migrant','Myanmar ');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D47','Migrant','Cambodia');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D48','Migrant','Cambodia');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D49','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D50','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D51','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D52','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D53','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D54','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D55','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D56','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D58','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D59','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D60','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D62','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D63','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D64','Mass Free','Device Bundle OYA');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D65','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D66','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D67','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D68','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D69','Mass Free','Gift sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D75','Migrant','Myanmar');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D76','Mass Finland','Finland');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D77','Mass Other','Golden Dog');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D78','Mass Other','Golden Dog');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D79','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D80','Mass','Net Zing');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D81','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D82','Mass Teen','Sud Teen');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D83','Mass Muffin','Muffin Thai');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D84','Mass','Net zing');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D86','Migrant','Cambodia');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E01','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E02','Mass Free','Device Bundle RTR');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E03','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E06','Mass Finland','Finland');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E11','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E2','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E4','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E5','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('FF','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('G2','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('G5','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('G8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('G9','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('HH','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('I3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('II','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('J0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('J2','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('J3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('J5','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('J6','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('J7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('K3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('K4','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('K5','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('K7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('K8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('K9','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('KK','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('L0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('L5','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('L6','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('L7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('M2','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N1','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N5','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N6','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('N9','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('O4','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('O5','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('Q0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('R2','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('R3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('S3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('S4','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('S6','Migrant','Cambodia');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('S9','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('T7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('U8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('W3','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('W8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('X4','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('Y1','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('Y2','Mass Muffin ','Muffin Myanmar');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('Y7','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('Y8','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('Z0','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('35','Migrant','Migrant');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E21','Mass Free','Device Bundle Wiko');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D97','Mass Teen','Gamer Sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E05','Mass','HappyNet');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E22','Mass','HappyCall');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D94','Mass Free','Device Bundle Beyond');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A75','Tourist','Tourist 49B Fix');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A76','Tourist','Tourist 49B Push');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A77','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A78','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A97','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B02','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B21','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B51','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B57','Tourist','Easy Holiday');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B71','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B72','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B94','Tourist','Toursit Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D04','Tourist','Tourist FOC');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D07','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D18','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D19','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D20','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D31','Go Inter','Sim Go Inter'); 
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D35','Go Inter','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D36','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D39','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D40','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D41','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D57','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D61','Tourist','Tourist 299B OTA');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E07','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E08','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E09','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E10','Tourist','Tourist 599B OTA');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E12','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E13','Tourist','Tourist FOC');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E15','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E25','Tourist','Tourist');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E28','Go Inter','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E29','Go Inter','Sim Go Inter'); 
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E14','Tourist','Tourist FOC');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E16','Tourist','DataToGo');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E17','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E47','Go Inter','Sim Go Inter'); 
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E48','Go Inter','Sim Go Inter'); 
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E49','Go Inter','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E50','Go Inter','Sim Go Inter'); 
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E51','Go Inter','Sim Go Inter'); 
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E23','Tourist','Tourist 299B OTA');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D42','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D43','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B58','Tourist','Tourist FOC');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E19','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E20','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D71','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D70','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D72','Tourist','Tourist 299B OTA');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E67','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E71','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E72','Tourist','Tourist FOC');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D73','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E68','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E69','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E70','Tourist','Tourist 599B OTA');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('74','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B09','Migrant','Myanmar');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B35','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B36','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B80','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D27','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D74','Mass Free','Device Bundle Wiko');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D85','Mass Other','Super 4G');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E24','Mass Other','Mass Other');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E59','Tourist','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E61','Tourist','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('R0','Mass Other','Mass Other');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E83','Mass Long Validity','Long Validity90 (10Mbps Net+Call)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E84','Mass Long Validity','Long Validity180 (10Mbps Net+Call)');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E86','Mass Other','3BB');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('D98','Mass Other','Ready Sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E90','Mass Other','Ready Sim');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E73','Mass Long Validity','Long Validity365 (10Mbps Net+Call)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E79','Mass Long Validity','Long Validity90 (4Mbps)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E81','Mass Long Validity','Long Validity180 (4Mbps)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E80','Mass Long Validity','Long Validity90 (10Mbps)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E82','Mass Long Validity','Long Validity180 (10Mbps)');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E92','Mass Other','University90D');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E94','Mass Other','University30D');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F05','Mass Long Validity','Long Validity90 (10Mbps Net+Onnet call)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F06','Mass Long Validity','Long Validity180 (10Mbps Net+Onnet call)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F09','Mass Finland','Finland2');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F07','Mass Other','Partner_NonBank');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F08','Mass Other','Partner_Bank');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F11','Mass Long Validity','Long Validity90 (10MbpsULM)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F12','Mass Long Validity','Long Validity180 (10MbpsULM)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F13','Mass Long Validity','Long Validity365(10Mbps+Onnet Call1890)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E95','Mass Other','Thong Fah');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E96','Migrant','Promptsuk_CM120');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E97','Migrant','Promptsuk_MM120');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E98','Mass Free','Promptsuk_TH120');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E99','Mass Free','Promptsuk_TH200');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F03','Mass Long Validity','WS_Long Validity90');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F01','Mass Long Validity','WS_Long Validity365D Fix');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F02','Mass Long Validity','WS_Long Validity365D Fup');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F19','Mass Teen','Gamer Sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F22','Mass Other','MOT Combo Sim 99B');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F10','Migrant','Migrant_Chinese');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F23','Mass Long Validity','Long Validity LV90(4MbpsULM)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F24','Mass Long Validity','Long Validity LV180(4MbpsULM)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F25','Mass Long Validity','Long Validity LV365(4Mbps+Onnet)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F26','Mass Free','Promptsuk_150');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F27','Mass Free','Promptsuk_HiShield');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F28','Mass Free','Ready1M(4Mbps+Any)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F29','Mass Free','Ready1M(10Mbps+Any)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F30','Mass Long Validity','Long Validity LV365(8Mbps+Any)');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F31','Mass Other','MOT Combo Sim 49B');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F32','Mass Other','MOT Combo Sim 199B');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F39','Mass','300Happy Net');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F40','Mass','300Happy Call');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F41','Migrant','300Happy MM');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F42','Migrant','300Happy CD');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F43','Mass Long Validity','WS_Long Validity365D100GB');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E85','Tourist','Tourist Export ');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E91','Tourist','Tourist Export ');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E87','Tourist','Tourist Local ');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F21','Mass Free','Promptsuk_WS50');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F45','Mass','OTP sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F44','Mass','GPSAsia sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F17','Mass','TermMongkhon349');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F18','Mass','TermMongkhon449');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F47','Mass','SIM49Branded');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F51','Mass','TermMongkhon349 365D');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F52','Mass Long Validity','WS_LV6Mbps_Anynet_365D');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F53','Mass Long Validity','LV90(20Mbps+Onnet)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F54','Mass Long Validity','LV365(20Mbps+Onnet)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F55','Mass Long Validity','LV365(100GB+Anynet)');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F20','Mass Long Validity','LV730(4Mbps+Any15min');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F48','Mass','Happy Marine Sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F56','Mass Free','JDCentral Sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E52','Go Inter','Sim Go Inter 1599');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F49','Mass Free','WS_Bundle Melon');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F59','Mass','Net Zing Combo');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F60','Mass Teen','Gaming Sim 399');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F61','Mass Teen','Gaming Sim 2999');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F34','Mass Long Validity','WSOP_LV15Mbps_Any60min_365D');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F35','Mass Long Validity','WSOP_LV30Mbps_Any60min_365D');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F36','Mass Long Validity','WSOP_LV10Mbps+Any_365D');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F62','Mass Teen','FreeFire Sim');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F63','Tourist','Tourist 49B eSIM');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F65','Tourist','Tourist 49B eSIM');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F64','Tourist','Tourist 49B Fix');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F66','Tourist','Tourist 49B Push');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F68','Tourist','Eco Travel');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F70','Mass','WS_HappyJoy');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F37','Migrant','Cambodia Border');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F67','Tourist','Tourist 49B Airport partner');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F69','Tourist','Tourist 49B Local RTR');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E62','Tourist','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E63','Tourist','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E64','Tourist','Sim Go Inter');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E60','Tourist','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F14','Migrant','Promptsuk_CM150');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F15','Migrant','Promptsuk_MM150');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E77','Tourist','Tourist Export');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E76','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E78','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E74','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F57','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A11','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('A36','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('B52','Tourist','Tourist Local');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E30','Tourist','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E31','Tourist','Sim Go Inter');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E18','Tourist','Tourist Local');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F71','Tourist','Sim Go Inter zone1');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F72','Tourist','Sim Go Inter zone1');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F73','Tourist','Sim Go Inter zone1');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F74','Tourist','Sim Go Inter zone2');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F75','Tourist','Sim Go Inter zone2');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F76','Tourist','Sim World2');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E26','Tourist','Sim World_CH');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E27','Tourist','Sim World_EN');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E32','Tourist','Sim World');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E33','Tourist','Sim World_CH FOC');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E34','Tourist','Sim World_EN FOC');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('E53','Tourist','Sim Go Inter zone5');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F77','Mass','LuckyNo 1999B');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F78','Mass','LuckyNo 3390B');

INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F79','Tourist','Tourist Export 199B');
INSERT INTO ${STGDB}.TEMP_MAST_SIM_TYPE VALUES ('F80','Tourist','Tourist Export 299B');

"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FileTempA}" -lf "${LOG_FILE_EXPORT}"

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Prepare data FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

# ================================================================================== #
# Export Path Name: /gfs_landing1/OUTPUT/DGT/                                        #
# Export File Name: GA_YYYYMMDD.csv                                                  #
# ================================================================================== #

    ExpQry="
            --# Header #--
            SELECT
             'DTAC_ID'
            ,'DAY_ID'
            ,'SBSCRPN_ID'
            ,'ACCT_TYPE'
            ,'ACCT_CLASS_CD'
            ,'CHNL'
            ,'SUB_CHNL'
            ,'SWON_BY'
            ,'TType'
            ,'PACK_CODE'
            ,'PACK_NAME'
            ,'SIM_SPCL_TYPE'
            ,'N_SUBR'
            ,'REVN_AMNT'
            ,'DIST_CHNL'
            ,'PRTNR_CD'
            ,'PRTNR_NM'
            ,'SIM_TYPE_GRP'
            ,'SIM_TYPE_SUB'
            ,'MONTH_ID'
            ,'YEAR_ID'
            ;

            --# GA Postpaid #--
            SELECT 
                 COALESCE(TO_CHAR(NULL),'') AS DTAC_ID
                ,COALESCE(TO_CHAR(NTAD.DAY_ID,'YYYY-MM-DD'),'') AS DAY_ID
                ,COALESCE(TO_CHAR(NTAD.SBSCRPN_ID),'') AS SBSCRPN_ID
                ,COALESCE(TO_CHAR(CASE  
                    WHEN NTAD.ACCT_TYPE_CD = '1' THEN 'Postpaid' 
                    WHEN NTAD.ACCT_TYPE_CD = '0' THEN  'Prepaid' 
                    ELSE 'N/A'  
                END),'') AS ACCT_TYPE
                ,COALESCE(TO_CHAR(NTAD.ACCT_CLASS_CD),'') AS ACCT_CLASS_CD
                ,COALESCE(TO_CHAR(CASE 
                    WHEN NTAD.CHNL IN ('OnlineMedia' , 'OnlineStore' , 'Online') THEN 'DIGITAL' ELSE 'OTHER' 
                END),'') AS CHNL
                ,COALESCE(TO_CHAR(CASE WHEN NTAD.CHNL = 'Call center' THEN 'l) Call center'
                          WHEN NTAD.CHNL = 'OnlineMedia' THEN 'm) OnlineMedia'
                          WHEN NTAD.CHNL = 'OnlineStore' THEN 'n) OnlineStore'
                          WHEN NTAD.CHNL = 'Online' THEN 'z) Online'
                          WHEN NTAD.CHNL = 'SelfService' THEN 'o) SelfService'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND PTNR.MAP_RTR_SUB_TYPE = 'Blue shop' THEN 'e) Blue Shop'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade' 
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Telesales' THEN 'i) Telesale'
                          WHEN NTAD.SGMT_CD = '3000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0' THEN 'i) Telesale'
                          WHEN NTAD.SGMT_CD = '1000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0'  THEN 'j) Corp'
                          WHEN NTAD.SGMT_CD IN ('1000', '3000') AND COALESCE(NTAD.CORP_M2M,'-1') = 1 THEN 'k) Corp M2M'
                          ELSE 'p) Others' 
                    END),'') AS SUB_CHNL
                    ,COALESCE(TO_CHAR(NTAD.SWON_BY),'') AS SWON_BY
                    ,COALESCE(TO_CHAR(CASE WHEN NTAD.ACTVN = 1 THEN 'Newsim' 
                          WHEN NTAD.PORT_IN = 1 THEN 'MNP'  
                          WHEN NTAD.PP2PO= 1 THEN 'PP2PO' 
                          ELSE '0' 
                     End),'') AS TTYPE 
                    ,COALESCE(TO_CHAR(COALESCE(CMP.PACK_CD, MP.PACK_CD)),'') AS PACK_CODE
                    ,COALESCE(TO_CHAR(COALESCE(CMP.PACK_NM, MP.PACK_NM)),'') AS PACK_NAME
                    ,COALESCE(TO_CHAR(PROF.SIM_SPCL_TYPE_CD),'') AS SIM_SPCL_TYPE 
                    ,COALESCE(TO_CHAR(COUNT(*)),'') AS N_SUBR
                    ,COALESCE(TO_CHAR(SUM(ZEROIFNULL(COALESCE(CMP.FEE_RATE, MP.FEE_RATE)))::DECIMAL(18,4)),'') AS REVN_AMNT

                    ,COALESCE(TO_CHAR(NULL),'') AS DIST_CHNL
                    ,COALESCE(TO_CHAR(NULL),'') AS PRTNR_CD
                    ,COALESCE(TO_CHAR(NULL),'') AS PRTNR_NM
                    ,COALESCE(TO_CHAR(NULL),'') AS SIM_TYPE_GRP
                    ,COALESCE(TO_CHAR(NULL),'') AS SIM_TYPE_SUB
                    ,COALESCE(TO_CHAR(NULL),'') AS MONTH_ID
                    ,COALESCE(TO_CHAR(NULL),'') AS YEAR_ID
            FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD AS NTAD
            LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PTNR
            ON NTAD.RTR_ID = PTNR.PRTNR_ID
            LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
            ON NTAD.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
            LEFT JOIN ${DB_AGG}.MAPP_PACK AS MP
            ON NTAD.OFFER_ID = MP.OFFER_ID
            LEFT JOIN ${DB_AGG}.SNP_SBSCRPN_POP AS SPO
            ON NTAD.SBSCRPN_ID = SPO.SBSCRPN_ID
            AND Cast(SPO.SWON_DT AS DATE) = NTAD.DAY_ID
            AND SPO.DAY_ID = NTAD.DAY_ID
            AND SPO.SBSCRPN_STAT_CD = 'A' 
            LEFT JOIN ${DB_AGG}.MAPP_PACK AS CMP
            ON SPO.CURR_PKG_ID = CMP.OFFER_ID
            LEFT JOIN ${DB_AGG}.DIM_SUBR_PROFL AS PROF
            ON NTAD.SBSCRPN_ID = PROF.CURR_SBSCRPN_ID

            WHERE 1=1
            AND NTAD.DAY_ID = DATE '${BUSINESSDATE}'
            --AND NTAD.DAY_ID BETWEEN CAST(LAST_DAY(ADD_MONTHS(DATE '${BUSINESSDATE}',-1))+1 AS DATE) AND DATE '${BUSINESSDATE}'
            AND (NTAD.ACTVN > 0 OR NTAD.PORT_IN > 0 OR NTAD.PP2PO > 0 )
            AND NTAD.ACCT_TYPE_CD = '1'
            GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,15,16,17,18,19,20,21

            UNION ALL

            -- GA Pretpaid --
            SELECT 
                 COALESCE(TO_CHAR(NULL),'') AS DTAC_ID
                ,COALESCE(TO_CHAR(NTAD.DAY_ID,'YYYY-MM-DD'),'') AS DAY_ID
                ,COALESCE(TO_CHAR(NTAD.SBSCRPN_ID),'') AS SBSCRPN_ID
                ,COALESCE(TO_CHAR(CASE 
                    WHEN NTAD.ACCT_TYPE_CD = '1' THEN 'Postpaid' 
                    WHEN NTAD.ACCT_TYPE_CD = '0' THEN  'Prepaid' 
                    ELSE 'N/A'  
                END),'') AS ACCT_TYPE
                ,COALESCE(TO_CHAR(NTAD.ACCT_CLASS_CD),'')
                ,COALESCE(TO_CHAR(CASE 
                    WHEN NTAD.CHNL IN ('OnlineMedia' , 'OnlineStore' , 'Online') THEN 'DIGITAL' ELSE 'OTHER' 
                END),'') AS CHNL
                ,COALESCE(TO_CHAR(CASE WHEN NTAD.CHNL = 'Call center' THEN 'l) Call center'
                          WHEN NTAD.CHNL = 'OnlineMedia' THEN 'm) OnlineMedia'
                          WHEN NTAD.CHNL = 'OnlineStore' THEN 'n) OnlineStore'
                          WHEN NTAD.CHNL = 'Online' THEN 'z) Online'
                          WHEN NTAD.CHNL = 'SelfService' THEN 'o) SelfService'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND PTNR.MAP_RTR_SUB_TYPE = 'Blue shop' THEN 'e) Blue Shop'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac hall' AND PTNR.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade' 
                          WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Telesales' THEN 'i) Telesale'
                          WHEN NTAD.SGMT_CD = '3000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0' THEN 'i) Telesale'
                          WHEN NTAD.SGMT_CD = '1000' AND COALESCE(NTAD.CORP_M2M,'-1') = '0'  THEN 'j) Corp'
                          WHEN NTAD.SGMT_CD IN ('1000', '3000') AND COALESCE(NTAD.CORP_M2M,'-1') = 1 THEN 'k) Corp M2M'
                          ELSE 'p) Others' 
                    END),'') AS SUB_CHNL
                ,COALESCE(TO_CHAR(NTAD.SWON_BY),'') AS SWON_BY
                ,COALESCE(TO_CHAR(CASE WHEN NTAD.ACTVN = 1 THEN 'Newsim' 
                          WHEN NTAD.PORT_IN = 1 THEN 'MNP'  
                          WHEN NTAD.PO2PP= 1 THEN 'PO2PP' 
                          ELSE '0' 
                     End),'') AS TTYPE 
                ,COALESCE(TO_CHAR(COALESCE(CMP.PACK_CD, MP.PACK_CD)),'') AS PACK_CODE
                ,COALESCE(TO_CHAR(COALESCE(CMP.PACK_NM, MP.PACK_NM)),'') AS PACK_NAME
                ,COALESCE(TO_CHAR(PROF.SIM_SPCL_TYPE_CD),'') AS SIM_SPCL_TYPE 
                ,COALESCE(TO_CHAR(COUNT(*)),'') AS N_SUBR
                ,COALESCE(TO_CHAR(SUM(ZEROIFNULL(REVN.REVN_AF_SHAR))::DECIMAL(18,4)),'') AS REVN_AMNT
                ,COALESCE(CASE WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Retail' THEN 'Retail Sales'
                               WHEN DTR_INFO.PRTNR_NM Like '%Postpaid Van Project%' THEN 'Postpaid Van'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'FOFO'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND (PTNR.MAP_RTR_TYPE = 'dtac express' OR PTNR.MAP_RTR_TYPE = 'dtac hall')  THEN 'dtac Hall'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PTNR.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' AND DTR_INFO.PRTNR_NM Like '%Export%' THEN 'Interwholesale'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' AND DTR_INFO.PRTNR_NM Like '%แบงคอก เมโทร%' THEN 'MKT'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' AND (DTR_INFO.PRTNR_NM Like '%Local Wholesales_บริษัท เซ็นทรัล เจดี คอมเมิร์ซ จำกัด%' OR DTR_INFO.PRTNR_NM Like '%ไทย ฟินเทค%' OR DTR_INFO.PRTNR_NM Like '%วีไอคิว กรุ๊ป%') THEN '3rd Party'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' AND (DTR_INFO.PRTNR_NM Like '%ธนาคารกสิกร%' OR DTR_INFO.PRTNR_NM Like '%ธนาคารกรุงไทย%' OR DTR_INFO.PRTNR_NM Like 'DOL%') THEN 'DPP'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Local Wholesale'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
                               WHEN PTNR.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PTNR.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
                               WHEN DTR_INFO.PRTNR_NM Like '%Call Center%' THEN 'Call Center'
                               ELSE 'Other' 
                          END,'') AS DIST_CHNL
                ,COALESCE(DTR_INFO.PRTNR_CD,'') AS PRTNR_CD
                ,COALESCE(DTR_INFO.PRTNR_NM,'') AS PRTNR_NM
                ,COALESCE(CASE WHEN UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%TOUR%' OR UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%FOREIGN%' THEN 'Tourist' 
                               WHEN UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%MM%' OR UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%BURMESE%' OR UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%LAO%' OR UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%CM%' OR UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%KHMER%'THEN 'Migrant' 
                               WHEN UPPER(DSIM.SIM_SPCL_TYPE_NM) LIKE '%GO INTER%' THEN 'Go Inter'
                               ELSE C.SIM_TYPE_GRP
                          END,'') AS SIM_TYPE_GRP
                    ,COALESCE(C.SIM_TYPE_SUB,'') AS SIM_TYPE_SUB
                ,COALESCE(TO_CHAR(NTAD.DAY_ID,'MONTH'),'') AS MONTH_ID
                ,COALESCE(TO_CHAR(NTAD.DAY_ID,'YYYY'),'') AS YEAR_ID

            FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD AS NTAD
            LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_HRCY AS PHRCY
            ON PHRCY.PRTNR_ID = NTAD.RTR_ID
            LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS RTR_INFO
            ON PHRCY.RTR_ID = RTR_INFO.PRTNR_ID
            LEFT JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS DTR_INFO
            ON PHRCY.DTR_ID = DTR_INFO.PRTNR_ID
            LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PTNR
            ON NTAD.RTR_ID = PTNR.PRTNR_ID
            LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
            ON NTAD.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
            LEFT JOIN ${DB_AGG}.MAPP_PACK AS MP
            ON NTAD.OFFER_ID = MP.OFFER_ID
            LEFT JOIN ${DB_AGG}.SNP_SBSCRPN_PRP AS SPR
            ON NTAD.SBSCRPN_ID = SPR.SBSCRPN_ID
            AND Cast(SPR.SWON_DT AS DATE) = NTAD.DAY_ID
            AND SPR.DAY_ID = NTAD.DAY_ID
            AND SPR.SBSCRPN_STAT_CD = 'A'
            LEFT JOIN ${DB_AGG}.MAPP_PACK AS CMP
            ON SPR.CURR_PKG_ID = CMP.OFFER_ID
            LEFT JOIN ${DB_AGG}.CLSTR_DAIL_SUBR_PP_REVN_TTL AS REVN
            ON NTAD.SUBR_ID = REVN.SUBR_ID
            AND REVN.DAY_ID = NTAD.DAY_ID
            LEFT JOIN ${DB_AGG}.DIM_SUBR_PROFL AS PROF
            ON NTAD.SBSCRPN_ID = PROF.CURR_SBSCRPN_ID
            LEFT JOIN ${DB_AGG}.DIM_SIM_SPCL_TYPE AS DSIM
            ON PROF.SIM_SPCL_TYPE_CD = DSIM.SIM_SPCL_TYPE_CD
            LEFT JOIN ${STGDB}.TEMP_MAST_SIM_TYPE_DGT AS C
            ON TRIM(PROF.SIM_SPCL_TYPE_CD) = TRIM(C.SPCL_TYPE_CD)

            WHERE 1=1
            AND NTAD.DAY_ID = DATE '${BUSINESSDATE}'
            --AND NTAD.DAY_ID BETWEEN CAST(LAST_DAY(ADD_MONTHS(DATE '${BUSINESSDATE}',-1))+1 AS DATE) AND DATE '${BUSINESSDATE}'
            AND (NTAD.ACTVN > 0 OR NTAD.PORT_IN > 0 OR NTAD.PO2PP > 0 )
            AND NTAD.ACCT_TYPE_CD = '0'
            GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,15,16,17,18,19,20,21
            ;
    "


    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    # ======================================================== #
    # Convert character set to unicode #                       #
    # ======================================================== #
    cp ${EXPORT_FILE_NAME}.tmp ${EXPORT_FILE_NAME}.tmp.1

    iconv -f iso-8859-11 -sc -t utf-8 -sc ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

    if [ $? -ne 0 ]
    then
       iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
       rm -f ${EXPORT_FILE_NAME}.tmp
    else
       cp ${EXPORT_FILE_NAME}.tmp ${EXPORT_FILE_NAME}.origin
       rm -f ${EXPORT_FILE_NAME}.tmp
    fi

ACTIVITY_COUNT=${TOTAL_ROWS}
