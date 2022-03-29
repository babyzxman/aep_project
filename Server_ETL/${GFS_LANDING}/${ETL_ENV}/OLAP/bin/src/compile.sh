v_source="${1}"
v_output=`echo "${1}" | sed s/.c//`
cc -o ../${v_output} ${v_source}
