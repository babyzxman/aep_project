#!/bin/bash

yyyymm='2021-08'
for dd in 29; do
data_dt="${yyyymm}-${dd}"
echo "data dt: $data_dt ..."
patch_SNP_DAIL_SLNT.sh $data_dt
done
