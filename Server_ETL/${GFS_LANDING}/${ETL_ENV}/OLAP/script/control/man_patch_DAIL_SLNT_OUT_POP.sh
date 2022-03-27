#!/bin/bash

year=2020
for mm in 02 03 04 05 06 07 08 09 10 11; do
mth_id=$year$mm
patch_DAIL_SLNT_OUT_POP.sh $mth_id
done
