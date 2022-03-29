while true; do cat nohup.out 
 echo "RUN PROCESS LEAW:"`cat nohup.out |grep -i 'RUN'|grep -v "START" |grep -v "SUCCESS" |wc -l`
 echo "---------------------------------------------------------------------------------------"
 echo "PROCESS RUNNING"
 ps -ef |grep "Master_Export_Outbound.sh"|grep -v "grep" 
 echo "---------------------------------------------------------------------------------------"
 x=`cat nohup.out|grep "SUCCESS" |wc -l`
 if [ $x -eq 1 ];then
   clear
   echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
   echo "TOTAL RUN PROCESS:"`cat nohup.out |grep 'RUN'|grep -v "START" |grep -v "SUCCESS" |wc -l`
   cd /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Errorlog/lot1
   echo "LOT 1 Register update process status done:`grep 'Register update process status done' * |wc -l`" 
   cd /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Errorlog/lot2
   echo "LOT 2 Register update process status done:`grep 'Register update process status done' * |wc -l`"
   cd /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Errorlog/lot3
   echo "LOT 3 Register update process status done:`grep 'Register update process status done' * |wc -l`"
   cd /gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/
   echo "START RUN :`awk 'NR>2' nohup.out |head -1|cut -d] -f2|tr -d '['`"
   echo "END RUN   :`tail -3 nohup.out |head -1|cut -d] -f2|tr -d '['`"
   echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
   exit 1
 fi
 sleep 15
 clear
done
