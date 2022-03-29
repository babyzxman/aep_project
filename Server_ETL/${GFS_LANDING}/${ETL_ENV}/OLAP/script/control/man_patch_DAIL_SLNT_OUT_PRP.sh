#!/bin/bash

mth=202010
for dd in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31; do
data_dt=$mth$dd
patch_DAIL_SLNT_OUT_PRP.sh $data_dt
done
