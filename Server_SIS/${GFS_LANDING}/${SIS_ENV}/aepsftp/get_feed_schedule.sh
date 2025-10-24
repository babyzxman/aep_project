cat crontablist.txt | awk '{print $1" "$2" "$7}' | while read rline
do
   echo $rline
    MM=$(echo ${rline} | awk '{print $1}')
    HH=$(echo ${rline} | awk '{print $2}')
    filename=$(echo ${rline} | awk '{print $3}')
    [[ -f ${filename} ]] && while read rline2
    do
        feedname=$(echo ${rline2} | awk '{print $4}')
        echo "${MM} ${HH} ${feedname} ${filename}"
    done < ${filename}
done 

