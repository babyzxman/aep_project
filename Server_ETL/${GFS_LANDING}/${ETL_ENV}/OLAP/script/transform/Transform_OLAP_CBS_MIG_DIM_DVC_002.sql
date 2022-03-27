/*******************************************************************************
  Script     : Transform_OLAP_CBS_MIG_DIM_DVC_001.sql
  Developer  : Khachornpop W
  Create date: 25-FEB-2020
  Description:
*******************************************************************************/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
trim(imei_rng)||'x' as imei_rng
,'new' as dvc_nm
,'new' as dvc_brand
,'new' as dvc_model
,'new' as dvc_type
,'new' as dvc_grp
,'new' as dvc_class
,'new' as dvc_os
,'new' as dvc_grps_capable
,'new' as dvc_3g_850_capable
,'new' as dvc_3g_2100_capable
,'new' as dvc_4g_2100_capable
,'new' as dvc_4g_1800_capable
,'new' as dvc_4g_900_capable
,'new' as dvc_4g_2300_capable
,'new' as dvc_wifi_capable
,'new' as dvc_mms_capable
,'new' as dvc_price_rng
,'new' as dvc_display_size
,'new' as dvc_touch_screen
,'new' as dvc_dual_sim_capable
,'new' as dvc_media_features
,'new' as dvc_sim_format
FROM ${DB_STAGE}.MIG_DIM_DVC
WHERE IMEI_RNG LIKE '%66%';

