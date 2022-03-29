#Rename file by add .dat into data file
for file in /gfs/landing/SRC_DATA/CDR/USSD/????????/CouponWs_coupappm?_TX.LOG.????????
do 
  if [ -f "${file}" ]
  then
    mv ${file} ${file}.dat
  fi
done

exit 0
