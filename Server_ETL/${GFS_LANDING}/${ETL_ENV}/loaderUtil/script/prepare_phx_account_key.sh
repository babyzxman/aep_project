#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : prepare_phx_account_key.sh
## DESCRIPTION  : Prepare PHX_CBS_CDR files to replace invalid ACCOUNTKEY
###################################################################################################

set -e  # Exit on error

#---------------------------------
# Validate Arguments
#---------------------------------
if [ $# -ne 3 ]; then
  echo "Usage: ksh prepare_phx_cdr.sh [INPUT_PATH] [FEED_NAME] [ACCOUNT_KEY_COL]"
  exit 1
fi

INPUT_PATH="$1"
FEED_NAME="$2"
ACCOUNT_KEY_COL="$3"

export PATH_WORKING="/edge1/dtac/loaderUtil/working"
export PATH_TEMP_DIR="${PATH_WORKING}/tmp_phx_cdr/${FEED_NAME}"
mkdir -p "${PATH_TEMP_DIR}"

#---------------------------------
# Process Each File (including .gz)
#---------------------------------
find "${INPUT_PATH}" -type f | while IFS= read -r file; do
  file_name="$(basename "$file")"
  temp_file="${PATH_TEMP_DIR}/${file_name%.gz}"  # strip .gz if present for temp name

  if [[ "$file" == *.gz ]]; then
    # Process gzipped file
    zcat "$file" | awk -F"|" -v col="$ACCOUNT_KEY_COL" '{
      OFS="|";
      if ($col ~ /^CBS/) $col = "-999999999";
      print
    }' | gzip > "${temp_file}.gz" && mv "${temp_file}.gz" "$file"
  else
    # Process regular file
    awk -F"|" -v col="$ACCOUNT_KEY_COL" '{
      OFS="|";
      if ($col ~ /^CBS/) $col = "-999999999";
      print
    }' "$file" > "$temp_file" && mv "$temp_file" "$file"
  fi
done

echo "OK|0 - Prepare Phoenix ACCOUNT_KEY completed successfully."
exit
