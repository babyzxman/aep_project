#!/bin/bash

# assign variables
if [ $# -ne 2 ]; then
   echo "Error: Missing argument ( -fulldump / -folder and proc_dt ) !!"
   exit 1
elif [ $1 != "-fulldump" ]&&[ $1 != "-folder" ]; then 
   echo "Error: Incorrect argument ( -fulldump / -folder ) !!"
   exit 1
fi
option=$1
#proc_dt=`date +"%Y%m%d"`
proc_dt=$2
p_lst=/gfs_landing1/dtac/aeppurgedatafile/list
f_lst_fulldump=${p_lst}/list_file_fulldump.${proc_dt}.lst
f_lst_folder=${p_lst}/list_gfs_folder.${proc_dt}.lst
#f_lst_bkp_hdfs=${p_lst}/f_lst_bkp_hdfs.${proc_dt}.lst
if [ $option == "-fulldump" ]; then
   if [ -s $f_lst_fulldump ]; then
      echo "++ Purge full dump, List Name: $f_lst_fulldump"
      echo " >> Purging full dump feeds ..."
      for line in `cat $f_lst_fulldump`; do
          p_path=`echo $line |cut -f9 -d'|'`
          fname=`echo $line |cut -f3 -d'|'`
          fname_ext=`echo $line |cut -f4 -d'|'`
          fctr=`echo $line |cut -f6 -d'|'`
          fctr_ext=`echo $line |cut -f8 -d'|'`
          if [ "$fname" != "" ]&&[ "$fname_ext" != "" ]; then
             #echo "rm -f ${p_path}/${fname}.${fname_ext}"
             rm -f ${p_path}/${fname}.${fname_ext}
          fi
          if [ "$fctr" != "" ]&&[ "$fctr_ext" != "" ]; then
             #echo "rm -f ${p_path}/${fctr}.${fctr_ext}"
             rm -f ${p_path}/${fctr}.${fctr_ext} 
          fi
      done
      echo " >> Task completed."
   else
      echo " >> Error: $f_lst_fulldump : file not found."
      exit 1
   fi
fi
if [ $option == "-folder" ]; then
   if [ -s $f_lst_folder ]; then
      echo "++ Purge folder, List Name : $f_lst_folder"
      echo " >> Purging folders ..."
      for line in `cat $f_lst_folder`; do
          dname=`echo $line |cut -f2 -d'|'`
          #echo "rm -rf $dname"
          rm -rf $dname
      done
      find /gfs_landing1/UTILITY_DATA/archivefeeds -type f -name "*.*" -mtime +5 -exec rm -r {} \;
      find /gfs_landing1/UTILITY_DATA/rejectedfeeds -type f -name "*.*" -mtime +5 -exec rm -r {} \;
      find /gfs_landing1/UTILITY_DATA/SRC_DATA -type f -name "*.*" -mtime +5 -exec rm -r {} \;
      find /gfs_landing1/NYX22_DATA/DNA_APP -type d  -name "20*" -mtime +7 -exec rm -r {} \;
      find /gfs_landing1/NYX22_DATA/DNA_WEB -type d  -name "20*" -mtime +7 -exec rm -r {} \;
      find /gfs_landing1/dtac/aeppurgedatafile/list -type f -name "*.lst" -mtime +15 -exec rm -r {} \;
      find /gfs_landing1/dtac/export_hive/process -type d -name "20??????" -mtime +5 -exec rm -r {} \;
      find /gfs_landing1/webexport/decrypt/ -type d -name "20??????" -mtime +2 -exec rm -rf {} \;
      find /gfs_landing1/webexport/query/ -type d -name "20??????" -mtime +2 -exec rm -rf {} \;
      find /gfs_landing1/SRC_DATA/DIGITAL/FIREBASE -type d -name "20*" -mtime +5 -exec rm -r {} \;
      find /gfs_landing1/SRC_DATA/DIGITAL/GA -type d -name "20*" -mtime +5 -exec rm -r {} \;

      echo " >> Task completed."
   else
      echo " >> Error: $f_lst_folder : file not found."
      exit 1
   fi
fi
