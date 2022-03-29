#!/bin/bash

for BD in 20210128

do
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IFIN_POS_A_ADJUSTMENT_DAILY "${BD}" &
	wait
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_POS_A_ADJUSTMENT_DAILY "${BD}" &   
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_POS_A_ADJUSTMENT_POCKET_DAILY "${BD}" &  
	wait

	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_EXPR_A_ADJUSTMENT_DAILY "${BD}" &    
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_EXPR_A_ADJUSTMENT_POCKET_DAILY "${BD}" & 
	wait

	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_CPA_A_ADJUSTMENT_DAILY "${BD}" &     
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_CPA_A_ADJUSTMENT_POCKET_DAILY "${BD}" & 
	wait

	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_SOS_A_ADJUSTMENT_DAILY "${BD}" &    
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_SOS_A_ADJUSTMENT_POCKET_DAILY "${BD}" & 
	wait

	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_RFND_A_ADJUSTMENT_DAILY "${BD}" &    
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh FIN_RFND_A_ADJUSTMENT_POCKET_DAILY "${BD}" & 
        wait
done

