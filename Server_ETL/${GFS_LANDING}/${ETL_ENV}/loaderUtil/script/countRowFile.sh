#!/bin/bash

ABSOLUTE_PATH="${1}";
echo "Count Row File|$(awk 'NR' ${ABSOLUTE_PATH} | wc -l)"
