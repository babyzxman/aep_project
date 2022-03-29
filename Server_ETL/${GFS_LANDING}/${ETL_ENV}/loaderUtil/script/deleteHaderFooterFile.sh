#!/bin/bash

#INPUT_PATH=/landing1/SRC_DATA/DIGITAL/MDD/20200122_MDD_OFFER_LOG.TXT
FEED_NAME="${1}";
INPUT_PATH="${2}";
OUTPUT_PATH="${3}"; 
ROW_HEAD="${4}";
ROW_TAIL="${5}";

export PATH_WORKING="/edge1/dtac/loaderUtil/working"
export PATH_BIN="/gfs_landing1/dtac/loaderUtil/bin"

export PATH_TEMP_DIR="${PATH_WORKING}/removeHeaderFooter/${FEED_NAME}"
mkdir -p "${PATH_TEMP_DIR}"


#v_count_file_start=0
#wc -l ${INPUT_PATH} > ${v_count_file_start}
#cat /landing1/SRC_DATA/DIGITAL/MDD/20200122_MDD_OFFER_LOG.TXT | wc -l
v_count_file_start=$(awk 'NR' ${INPUT_PATH} | wc -l )

#echo "${v_count_file_start}"

v_file_name="$(basename ${INPUT_PATH})"
#echo "$v_file_name"
v_temp_pathfile="${PATH_TEMP_DIR}/${v_file_name}"

#echo "${v_file_name}"

#basename /landing1/SRC_DATA/DIGITAL/MDD/20200122_MDD_OFFER_LOG.TXT
v_start_line=$((1+${ROW_HEAD}))
v_end_line=$((${v_count_file_start}-${ROW_TAIL}))
#echo "${v_start_line}"
#echo "${v_end_line}"

#echo "sed '${v_start_line},${v_end_line}!d' ${INPUT_PATH} > ${OUTPUT_PATH}"
sed "${v_start_line},${v_end_line}!d" ${INPUT_PATH} > ${v_temp_pathfile}
mv ${v_temp_pathfile} ${OUTPUT_PATH} 
echo "Count Row Start|${v_count_file_start}|Count Row End|$(awk 'NR' ${OUTPUT_PATH} | wc -l)"
