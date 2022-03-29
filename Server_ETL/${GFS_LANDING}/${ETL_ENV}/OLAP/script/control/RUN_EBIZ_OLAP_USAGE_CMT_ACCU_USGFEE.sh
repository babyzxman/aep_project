. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'

for i in 20210203 20210204 20210205 20210206 20210207 20210208 20210209 20210210 20210211 20210212
do
        export DATA_DATE="$i"

        ksh /gfs_landing1/dtac/talendApiService/runtask.sh USAGE_CMT_ACCU_USGFEE "${DATA_DATE}" &
	wait
done
