#!/bin/bash

ABSOLUTE_PATH="${1}";
echo "Count Row Zip File|$(zcat ${ABSOLUTE_PATH} | awk 'NR' | wc -l)"
