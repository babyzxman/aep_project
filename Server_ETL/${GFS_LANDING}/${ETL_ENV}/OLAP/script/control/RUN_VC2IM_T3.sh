#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_PRM_MASTER.sh
# Description : Support Summary VC2IM IM2VC
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
#export DATA_DATE="$1"

for i in 20210228
do
        export DATA_DATE="$i"

        ksh /gfs_landing1/dtac/talendApiService/runtask.sh IM2VC_DWO_CBS_CDR_F_MON "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh IM2VC_DWO_CBS_CDR_OFREEUACC "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh IM2VC_IC_USAGE_DAILY "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_ACCT "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_BILL_D_BILL_DAY_INSTC "${DATA_DATE}" &
        wait

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DEF_BILL_DAY "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DEFND_VAL "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_CALL_TYPE "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_CBS_TB_COUNTRYDEF "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_CCB_CS_EIS_GRUP "${DATA_DATE}" &
        wait

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_CCB_CS_PKGP_EIS "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_CO_TYPE "${DATA_DATE}" &
 #       ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_DEF_CBS_MAST_SHORTNUM_OPTR "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_DEF_CBS_OFFER_RANGE "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_SIM_SPCL_TYPE "${DATA_DATE}" &
        wait

        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DIM_SPCL_SIM "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWB_NTWRK_IC "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWO_CCB_RD_TELP "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_ACCT_CLASS_HIST "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_CBS_ACCOUNT "${DATA_DATE}" &
        wait

        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_CCB_CS_CUST "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_CCB_CS_CUST_PMTN "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_CCB_CS_PKPL_PCN "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_CCB_CS_SPKD_PCN "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_CCB_CS_SUBR_IMSI "${DATA_DATE}" &
        wait

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_CCB_CS_SUBR_PCN "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_DIM_USG_SVC_TYPE "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_FINANCE_A_RETURN_POCKET_DAILY "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_MAPP_OPTR "${DATA_DATE}" &
        wait

        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_MAPP_PACK "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_MAPP_POCKET "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_MAPP_SRVC_PROFL "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_MAST_CELL_SITE "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_NTWK "${DATA_DATE}" &
        wait

        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_NTWK_ACTY_DIRCTN "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_ODS_DEF_CLSTR_PACK_FEE "${DATA_DATE}" &
#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_OFFER "${DATA_DATE}" &
        wait

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_SBSCRPN_LOGIC "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_SUB_D_PROFILE_SUBSCRIPTION_DAILY "${DATA_DATE}" &
        ksh /gfs_landing1/dtac/talendApiService/runtask.sh VC2IM_USAG_SEVE_TYPE "${DATA_DATE}" &
        wait

done

echo "------------------ Run Done ---------------------"
