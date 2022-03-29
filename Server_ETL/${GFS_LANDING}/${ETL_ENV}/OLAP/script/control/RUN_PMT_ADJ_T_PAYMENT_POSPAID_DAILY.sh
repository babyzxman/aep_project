for BD in 20201009 20201011 20201015 20201019 20201022
do
     ksh PMT_ADJ_T_PAYMENT_POSPAID_DAILY.sh ${BD}
	 wait
     if [ $? -ne 0 ] 
	 then
         exit 8
	 else
		echo "${BD} has failed" >> CATCH_RUN_PMT_ADJ_T_PAYMENT_POSPAID_DAILY.log
	 fi

done

