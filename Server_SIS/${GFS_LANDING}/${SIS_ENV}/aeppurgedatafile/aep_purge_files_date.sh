#!/bin/bash

# assign variables
proc_dt=$1
p_log=/var/log/aep_purge_files
f_lst_purge=${p_log}/f_list_purge.${proc_dt}.lst
f_lst_bkp_hdfs=${p_log}/f_lst_bkp_hdfs.${proc_dt}.lst
if [ -s $f_lst_purge ]; then
   echo "++ Purge List Name: $f_lst_purge"
   echo " >> Purging files ..."
   #for p_out in `cat $f_lst_purge`; do
       #echo " $p_out"
       #rm -rf $p_out
   #done
   if [ -s $f_lst_bkp_hdfs ]; then
      echo " >> Purging files (.tar.gz) ..."
      for fname in `cat $f_lst_bkp_hdfs`; do
          rm -rf $fname
      done
   else
      echo " >> file $f_lst_bkp_hdfs : file not found."
   fi 
   find /gfs/landing/UTILITY_DATA/archivefeeds -type f -name "*.*" -mtime +5 -exec rm -r {} \;
   find /gfs/landing/UTILITY_DATA/rejectedfeeds -type f -name "*.*" -mtime +5 -exec rm -r {} \;
   find /gfs/landing/UTILITY_DATA/SRC_DATA -type f -name "*.*" -mtime +5 -exec rm -r {} \;
   find /gfs_landing1/NYX22_DATA/DNA -type f -name "*.*" -mtime +7 -exec rm -r {} \;
   echo " >> Task completed."
else
   echo " >> file $f_lst_purge : file not found."
fi
