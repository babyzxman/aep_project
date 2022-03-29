FILE_PATH="${1}";
v_file_path="${FILE_PATH}/*"
FEED_NAME="${2}";
FILE_SED="${3}"

export PATH_WORKING="/edge1/dtac/loaderUtil/working"
export PATH_TEMP_DIR="${PATH_WORKING}/tmp_removeSpecificWords/${FEED_NAME}"
mkdir -p "${PATH_TEMP_DIR}"

for file in ${v_file_path}
do
	v_file_name="$(basename ${file})"
	sed --file=${FILE_SED} ${file}  > "${PATH_TEMP_DIR}/${v_file_name}"
 
  
done

v_tmp_file="${PATH_TEMP_DIR}/*"
 mv ${v_tmp_file} ${FILE_PATH}

echo  "OK|0 - Replace Character By File success."
exit 0
