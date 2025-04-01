#######################################################################
#  Script               :  Transform_OLAP_SSUB_SSUB_IDX_TABLE_LIFESTYLE_001.py
#  Project              :  Data Monetization
#  Process name         :  SSUB_SSUB_IDX_TABLE_LIFESTYLE
#  Team                 :  Data Monetization
#  Developer            :  Phuwasit Chokwiriyadit
#  SA                   :  Warnnaphorn Suksuganjana, Apipa Koksuntia
#  Description          :  SSUB MONTHLY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_STAGE}.IDX_TABLE_LIFESTYLE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Phuwasit C.            2024-09-05         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

from pyspark import SparkContext, SparkConf
from pyspark.sql.session import SparkSession
from pyspark.sql.types import DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *
import sys

app_name='idx_table_lifestyle_data_aggregation' #argv[0]
end_dt='${DATA_DATE}' #sys.argv[1]
start_dt = end_dt[:6] + '01'
mnth_id = end_dt[:6]

conf = SparkConf().setAppName(app_name)
sc = SparkContext.getOrCreate()
sc.setLogLevel('INFO')
spark = HiveContext(sc)

spark.setConf('hive.exec.dynamic.partition', 'true')
spark.setConf('spark.dynamicAllocation.enabled', 'false')
spark.setConf('hive.exec.dynamic.partition.mode', 'nonstrict')
spark.setConf('spark.sql.crossJoin.enabled' , 'true')
spark.setConf('spark.sql.debug.maxToStringFields',200)

raw_schema='analytics'
raw_schema_new='dtphta'
raw_schema_mst='dtphto'
write_schema_temp='dtphtt' #adhoc
write_schema_target='analytics'

#source
tb_app='{}.dtn_dna_cdr_hr'.format(raw_schema)
tb_profile='{}.snp_mnth_subr_profl'.format(raw_schema_new) #revise from vertica

#master (manual files)
tb_mst_app='{}.dim_lifestyle_app'.format(raw_schema_mst) #master_app
tb_mst_subcate='{}.dim_lifestyle_sub_ctgry'.format(raw_schema_mst) #master_subcate
tb_mst_cate='{}.dim_lifestyle_ctgry'.format(raw_schema_mst) #master_cate
tb_select_app='{}.dim_lifestyle_focus_app'.format(raw_schema_mst) #app_selected
tb_col_name='{}.dim_lifestyle_grp'.format(raw_schema_mst) #lstyle_column

#data_aggregation (Tier1)
tb_lstyle_dim_subr_profile='{}.lstyle_dim_subr_profile'.format(write_schema_temp)
tb_lstyle_dim_cdr_hr='{}.lstyle_dim_cdr_hr'.format(write_schema_temp)

#baseline (Tier2)
tb_lstyle_daily='{}.lstyle_daily'.format(write_schema_temp)
tb_lstyle_daily_z_score='{}.lstyle_daily_z_score'.format(write_schema_temp)

#index (Tier3)
tb_dim_root_lifestyle='{}.dim_root_lifestyle'.format(write_schema_target)
tb_lstyle_idx_app_selected='{}.lstyle_idx_app_selected'.format(write_schema_temp)
tb_lstyle_idx_cate='{}.lstyle_idx_cate'.format(write_schema_temp)
tb_lstyle_idx_subcate='{}.lstyle_idx_subcate'.format(write_schema_temp)

#target (Tier4)
tb_dim_root_lifestyle_app='{}.dim_root_lifestyle_app'.format(write_schema_target)
tb_dim_root_lifestyle_ctgry='{}.dim_root_lifestyle_ctgry'.format(write_schema_target) #LSTYLE_IDX_MNTH
tb_dim_root_lifestyle_ctgry_interest='{}.dim_root_lifestyle_ctgry_interest'.format(write_schema_target) #LSTYLE_FNL_LSTYLE


#IDX_TABLE_LIFESTYLE
spark.sql('''
INSERT OVERWRITE TABLE {tb_dim_root_lifestyle_ctgry} PARTITION (par_key)
select 
        mnth_id as key_mth,
        subr_id as root_id,
        curr_sbscrpn_id as ref_prod_key,
        'DTN' src,
        acct_type_cd as post_ind,
        max(case when column_nm = 'adult_content' then idx else 0 end) ctgry_adult_content_score,
        max(case when column_nm = 'automobile' then idx else 0 end) ctgry_automobile_score,
        max(case when column_nm = 'beauty_fashion' then idx else 0 end) ctgry_beauty_fashion_score,
        max(case when column_nm = 'reading' then idx else 0 end) ctgry_reading_score,
        max(case when column_nm = 'communication' then idx else 0 end) ctgry_communication_score,
        max(case when column_nm = 'dating' then idx else 0 end) ctgry_dating_score,
        max(case when column_nm = 'food_drink' then idx else 0 end) ctgry_food_drink_score,
        max(case when column_nm = 'education' then idx else 0 end) ctgry_education_score,
        max(case when column_nm = 'financial' then idx else 0 end) ctgry_financial_score,
        max(case when column_nm = 'gadget' then idx else 0 end) ctgry_gadget_score,
        max(case when column_nm = 'gambling' then idx else 0 end) ctgry_gambling_score,
        max(case when column_nm = 'game' then idx else 0 end) ctgry_game_score,
        max(case when column_nm = 'government' then idx else 0 end) ctgry_government_score,
        max(case when column_nm = 'grocery' then idx else 0 end) ctgry_grocery_score,
        max(case when column_nm = 'health_fitness' then idx else 0 end) ctgry_health_fitness_score,
        max(case when column_nm = 'horoscope' then idx else 0 end) ctgry_horoscope_score,
        max(case when column_nm = 'house_property' then idx else 0 end) ctgry_house_property_score,
        max(case when column_nm = 'internet_mobile_service_provider' then idx else 0 end) ctgry_internet_mobile_service_provider_score,
        max(case when column_nm = 'job_search' then idx else 0 end) ctgry_job_search_score,
        max(case when column_nm = 'map' then idx else 0 end) ctgry_map_score,
        max(case when column_nm = 'movie_theatre_entertainment' then idx else 0 end) ctgry_movie_theatre_entertainment_score,
        max(case when column_nm = 'news' then idx else 0 end) ctgry_news_score,
        max(case when column_nm = 'shopping' then idx else 0 end) ctgry_shopping_score,
        max(case when column_nm = 'photo_video' then idx else 0 end) ctgry_photo_video_score,
        max(case when column_nm = 'social' then idx else 0 end) ctgry_social_score,
        max(case when column_nm = 'sports' then idx else 0 end) ctgry_sports_score,
        max(case when column_nm = 'streaming' then idx else 0 end) ctgry_streaming_score,
        max(case when column_nm = 'tools' then idx else 0 end) ctgry_tools_score,
        max(case when column_nm = 'transportation' then idx else 0 end) ctgry_transportation_score,
        max(case when column_nm = 'travel' then idx else 0 end) ctgry_travel_score,
        max(case when column_nm = 'weather' then idx else 0 end) ctgry_weather_score,
        max(case when column_nm = 'work_business' then idx else 0 end) ctgry_work_business_score,
        max(case when column_nm = 'utility' then idx else 0 end) ctgry_utility_score,
        max(case when column_nm = 'parenting_kids' then idx else 0 end) ctgry_parenting_kids_score,
        max(case when column_nm = 'migrant' then idx else 0 end) ctgry_migrant_score,
        max(case when column_nm = 'automobile_member' then idx else 0 end) sub_ctgry_automobile_member_score,
        max(case when column_nm = 'automobile_market_place' then idx else 0 end) sub_ctgry_automobile_market_place_score,
        max(case when column_nm = 'automobile_car_care' then idx else 0 end) sub_ctgry_automobile_car_care_score,
        max(case when column_nm = 'cosmetic' then idx else 0 end) sub_ctgry_cosmetic_score,
        max(case when column_nm = 'fashion' then idx else 0 end) sub_ctgry_fashion_score,
        max(case when column_nm = 'spa_salon' then idx else 0 end) sub_ctgry_spa_salon_score,
        max(case when column_nm = 'books' then idx else 0 end) sub_ctgry_books_score,
        max(case when column_nm = 'comics_novel' then idx else 0 end) sub_ctgry_comics_novel_score,
        max(case when column_nm = 'coffee_cafe' then idx else 0 end) sub_ctgry_coffee_cafe_score,
        max(case when column_nm = 'restaurant' then idx else 0 end) sub_ctgry_restaurant_score,
        max(case when column_nm = 'food_review' then idx else 0 end) sub_ctgry_food_review_score,
        max(case when column_nm = 'fastfood' then idx else 0 end) sub_ctgry_fastfood_score,
        max(case when column_nm = 'healthy' then idx else 0 end) sub_ctgry_healthy_score,
        max(case when column_nm = 'food_delivery' then idx else 0 end) sub_ctgry_food_delivery_score,
        max(case when column_nm = 'online_learning' then idx else 0 end) sub_ctgry_online_learning_score,
        max(case when column_nm = 'institute' then idx else 0 end) sub_ctgry_institute_score,
        max(case when column_nm = 'banking' then idx else 0 end) sub_ctgry_banking_score,
        max(case when column_nm = 'lending' then idx else 0 end) sub_ctgry_lending_score,
        max(case when column_nm = 'money_wallet' then idx else 0 end) sub_ctgry_money_wallet_score,
        max(case when column_nm = 'investment_business' then idx else 0 end) sub_ctgry_investment_business_score,
        max(case when column_nm = 'insurance' then idx else 0 end) sub_ctgry_insurance_score,
        max(case when column_nm = 'app_purchase' then idx else 0 end) sub_ctgry_app_purchase_score,
        max(case when column_nm = 'mobile_service' then idx else 0 end) sub_ctgry_mobile_service_score,
        max(case when column_nm = 'adventure' then idx else 0 end) sub_ctgry_adventure_score,
        max(case when column_nm = 'action' then idx else 0 end) sub_ctgry_action_score,
        max(case when column_nm = 'casino_card' then idx else 0 end) sub_ctgry_casino_card_score,
        max(case when column_nm = 'casual' then idx else 0 end) sub_ctgry_casual_score,
        max(case when column_nm = 'mmorpg' then idx else 0 end) sub_ctgry_mmorpg_score,
        max(case when column_nm = 'moba' then idx else 0 end) sub_ctgry_moba_score,
        max(case when column_nm = 'sports' then idx else 0 end) sub_ctgry_sports_score,
        max(case when column_nm = 'simulation' then idx else 0 end) sub_ctgry_simulation_score,
        max(case when column_nm = 'survival' then idx else 0 end) sub_ctgry_survival_score,
        max(case when column_nm = 'game_community' then idx else 0 end) sub_ctgry_game_community_score,
        max(case when column_nm = 'fitness' then idx else 0 end) sub_ctgry_fitness_score,
        max(case when column_nm = 'hospital_pharmacy' then idx else 0 end) sub_ctgry_hospital_pharmacy_score,
        max(case when column_nm = 'horoscope' then idx else 0 end) sub_ctgry_horoscope_score,
        max(case when column_nm = 'home_decoration' then idx else 0 end) sub_ctgry_home_decoration_score,
        max(case when column_nm = 'property_market_place' then idx else 0 end) sub_ctgry_property_market_place_score,
        max(case when column_nm = 'smart_home' then idx else 0 end) sub_ctgry_smart_home_score,
        max(case when column_nm = 'broadband' then idx else 0 end) sub_ctgry_broadband_score,
        max(case when column_nm = 'mobile_operator' then idx else 0 end) sub_ctgry_mobile_operator_score,
        max(case when column_nm = 'financial_news' then idx else 0 end) sub_ctgry_financial_news_score,
        max(case when column_nm = 'international_news' then idx else 0 end) sub_ctgry_international_news_score,
        max(case when column_nm = 'local_news' then idx else 0 end) sub_ctgry_local_news_score,
        max(case when column_nm = 'market_place' then idx else 0 end) sub_ctgry_market_place_score,
        max(case when column_nm = 'social_networking' then idx else 0 end) sub_ctgry_social_networking_score,
        max(case when column_nm = 'community_board' then idx else 0 end) sub_ctgry_community_board_score,
        max(case when column_nm = 'artist_fan' then idx else 0 end) sub_ctgry_artist_fan_score,
        max(case when column_nm = 'football' then idx else 0 end) sub_ctgry_football_score,
        max(case when column_nm = 'other_sports' then idx else 0 end) sub_ctgry_other_sports_score,
        max(case when column_nm = 'sport_streaming' then idx else 0 end) sub_ctgry_sport_streaming_score,
        max(case when column_nm = 'content_streaming' then idx else 0 end) sub_ctgry_content_streaming_score,
        max(case when column_nm = 'social_streaming' then idx else 0 end) sub_ctgry_social_streaming_score,
        max(case when column_nm = 'movie_streaming' then idx else 0 end) sub_ctgry_movie_streaming_score,
        max(case when column_nm = 'music_streaming' then idx else 0 end) sub_ctgry_music_streaming_score,
        max(case when column_nm = 'freetv_streaming' then idx else 0 end) sub_ctgry_freetv_streaming_score,
        max(case when column_nm = 'analytics' then idx else 0 end) sub_ctgry_analytics_score,
        max(case when column_nm = 'cloud_service' then idx else 0 end) sub_ctgry_cloud_service_score,
        max(case when column_nm = 'search_engine' then idx else 0 end) sub_ctgry_search_engine_score,
        max(case when column_nm = 'storage' then idx else 0 end) sub_ctgry_storage_score,
        max(case when column_nm = 'accommodation' then idx else 0 end) sub_ctgry_accommodation_score,
        max(case when column_nm = 'airline' then idx else 0 end) sub_ctgry_airline_score,
        max(case when column_nm = 'ota' then idx else 0 end) sub_ctgry_ota_score,
        max(case when column_nm = 'travel_plan_review' then idx else 0 end) sub_ctgry_travel_plan_review_score,
        max(case when column_nm = 'tour' then idx else 0 end) sub_ctgry_tour_score,
        max(case when column_nm = 'car_rental' then idx else 0 end) sub_ctgry_car_rental_score,
        current_timestamp() as loaddate,
        mnth_id as par_key 
from (
       select
              a.mnth_id,
              a.subr_id,
              a.curr_sbscrpn_id,
              a.acct_type_cd,
              a.idx,
              trim(b.app_ctgry_nm) as column_nm
       from {tb_lstyle_idx_cate} a
       inner join {tb_col_name} b
               on trim(a.app_cate) = trim(b.app_ctgry_nm)
        and trim(b.level) = 'cate'
       where a.mnth_id = {mnth_id} --current month

       union all

       select
              a.mnth_id,
              a.subr_id,
              a.curr_sbscrpn_id,
              a.acct_type_cd,
              a.idx,
              trim(b.app_ctgry_nm) as column_nm
       from {tb_lstyle_idx_subcate} a
       inner join {tb_col_name} b
               on trim(a.app_subcate) = trim(b.app_ctgry_nm)
        and trim(b.level) = 'subcate'
       where a.mnth_id = {mnth_id} --current month
       ) a
group by 1,2,3,4,5
'''.format(tb_dim_root_lifestyle_ctgry=tb_dim_root_lifestyle_ctgry, tb_lstyle_idx_cate=tb_lstyle_idx_cate, tb_col_name=tb_col_name, mnth_id=mnth_id, tb_lstyle_idx_subcate=tb_lstyle_idx_subcate))