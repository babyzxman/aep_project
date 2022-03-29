#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_IM2VC_DWO_CBS_CDR_OSYLOWBAL.sh
# Description : Support Summary IM2VC
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'

for dd in 20210131	20210201	20210202	20210203	20210204	20210205	20210206	20210207	20210208
do
        export DATA_DATE="${dd}"

        ksh IM2VC_DWO_CBS_CDR_OSYLOWBAL.sh "${DATA_DATE}" &
	wait
done
