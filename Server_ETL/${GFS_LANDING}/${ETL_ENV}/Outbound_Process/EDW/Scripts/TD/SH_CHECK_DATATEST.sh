#/bin/bash
#shopt -s expand_aliases
#alias vsql='vsql -h host.docker.internal -U dbadmin'
PATH_OUTB='/gfs_landing1/dtac/OUTBOUND_DATA_TEST'
#PATH_OUTB='/landing1/dtac-dev/MigrateOutbound/EDW/Scripts/TD'
#//gfs_landing1/dtac/OUTBOUND_DATA_TESTOUTBOUND_DATA_TEST
echo "PROCESS_NAME,FULL_PATH_CTL_NAME,CTL_NAME,FILE_NAME,HAVE_FILE,LOT" > list_data_test.csv
vsql -At -c "
select 
    QUEUENAME||':'||CTL_FILENAME||','||PROCESS_NAME||'|'||DATAFILESUFFIX
from DTPVTL.CTLFW_FILE_PROCESS PC
left join DTPVTL.CTLFW_SYSTEM_FILE SF
on PC.CTL_ID = SF.CTL_ID 
and PC.FILE_ID = SF.FILE_ID
left join  DTPVTL.CTLFW_SYSTEM SYS
on SYS.CTL_ID = SF.CTL_ID
where CTL_FILENAME is not null
order by PROCESS_NAME;" | while read x
do 
    
    # echo ${x[@]}
    tmp_ctl_name=`echo ${x[@]} | sed 's/.*://'`
    tmp_ctl_name=`echo $tmp_ctl_name | sed 's/,.*//'`

    file_type=`echo ${x[@]} | sed 's/.*|//'`
    # file_type=`echo ${file_type} | sed 's/.*://'`

    Processnames=`echo ${x[@]} | sed 's/|.*//'`
    Processnames=`echo ${Processnames} | sed 's/.*,//'`

    ctl_name_condition1=`echo ${x[@]} | sed 's/:.*//'`
    # ctl_name_condition1=`echo ${ctl_name_condition1} | sed 's/:.*//'`
    
    # echo $tmp_ctl_name
    # exit 1
#    echo  $tmp_ctl_name
    y=`echo $tmp_ctl_name | sed 's/YYYYMMDDHHMMSS/.*/'`
    y=`echo $y | sed 's/YYYYMMDDhhmmss/.*/'`
    y=`echo $y | sed 's/YYYYMMDD/.*/'`
    y=`echo $y | sed 's/yyyymmdd/.*/'`
    y=`echo $y | sed 's/{B+2}//'`
    y=`echo $y | sed 's/\[1-7\]/.*/'`
    y=`echo $y | sed 's/YYYYMM/.*/'`
    y=`echo $y | sed 's/{b+1}//'`
    y=`echo $y | sed 's/HHMMSS/.*/'`
    y=`echo $y | sed 's/HHMM/.*/'`
    y=`echo $y | sed 's/XXXXX/.*/'`
    y=`echo $y | sed 's/{B-1}//'`
    y=`echo $y | sed 's/235959//'`
    y=`echo $y | sed 's/MMYYYY/.*/'`
    y=`echo $y | sed 's/{C}//'`
    value_check_file=`ls $PATH_OUTB | grep ^$y.* | wc -l`
    if [  $value_check_file -gt 0 ]; then
        file_math="TRUE"

    else 
        file_math="FALSE"

    fi 
    Lot=`cat businessdaterun.csv | grep -i "${Processnames}" |cut -d, -f4`
    lsfile=`ls $PATH_OUTB | grep ^$y.*`
    echo $Processnames",""$ctl_name_condition1$tmp_ctl_name$file_type"","$tmp_ctl_name$file_type","$lsfile","$file_math","$Lot >> list_data_test.csv
    # echo $Processnames",""$ctl_name_condition1$tmp_ctl_name$file_type"","$ctl_filename","$lsfile","$file_names","$file_math >> tt.csv
done


# alrt_nwsb_cc_aft_20200823.txt