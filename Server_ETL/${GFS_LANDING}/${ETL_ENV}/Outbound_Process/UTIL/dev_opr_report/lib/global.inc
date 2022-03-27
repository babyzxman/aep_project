#!/usr/bin/bash
#
#--------------------------------------------------------------------
#              Copyright C - 2012 All rights reserved
#                        G-Able Thailand.
#
#       No part of this program may be reproduced or adapted in any
#             form or by any means, electronic or mechanical,
#       without permission from G-Able Thailand Thailand.
#          This program is confidential and may not be disclosed,
#          decompiled or reverse engineered without permission in
#             writing from G-Able Thailand Thailand.
#
#--------------------------------------------------------------------
# DESCRIPTION:
# Global library
#
#--------------------------------------------------------------------
# Revision   Date	     Author        Description
#====================================================================
#      1.0   2020-09-30	 Suebsakul A.  Program Initialed
#
#--------------------------------------------------------------------

#set return fail on any pipe
set -o pipefail

_usage()
{
  echo "Invalid parameters: $EXEC_NAME $EXEC_PARA"
  exit $ST_UNEXPECTED_ERROR
}
