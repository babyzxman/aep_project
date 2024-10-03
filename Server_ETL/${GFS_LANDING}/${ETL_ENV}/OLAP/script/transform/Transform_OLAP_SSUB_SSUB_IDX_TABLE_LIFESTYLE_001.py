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
raw_schema_mst='adhoc'
write_schema_temp='dtphtt' #adhoc
write_schema_target='analytics'

#source
tb_app='{}.dtn_dna_cdr_hr'.format(raw_schema)
tb_profile='{}.eom_subr_profile'.format(raw_schema)

#master (manual files)
tb_mst_app='{}.ing_lstyle_mast_app'.format(raw_schema_mst) #master_app
tb_mst_subcate='{}.ing_lstyle_mast_subcate'.format(raw_schema_mst) #master_subcate
tb_mst_cate='{}.ing_lstyle_mast_cate'.format(raw_schema_mst) #master_cate
tb_select_app='{}.ing_lstyle_selected_app'.format(raw_schema_mst) #app_selected
tb_col_name='{}.ing_lstyle_idx_columns'.format(raw_schema_mst) #lstyle_column

#data_aggregation (Tier1)
tb_lstyle_dim_subr_profile='{}.lstyle_dim_subr_profile'.format(write_schema_temp)
tb_lstyle_dim_cdr_hr='{}.lstyle_dim_cdr_hr'.format(write_schema_temp)

#baseline (Tier2)
tb_lstyle_daily='{}.lstyle_daily'.format(write_schema_temp)
tb_lstyle_daily_z_score='{}.lstyle_daily_z_score'.format(write_schema_temp)

#index (Tier3)
tb_all_app_idx_lifestyle='{}.all_app_idx_lifestyle'.format(write_schema_target)
tb_lstyle_idx_app_selected='{}.lstyle_idx_app_selected'.format(write_schema_temp)
tb_lstyle_idx_cate='{}.lstyle_idx_cate'.format(write_schema_temp)
tb_lstyle_idx_subcate='{}.lstyle_idx_subcate'.format(write_schema_temp)

#target (Tier4)
tb_app_idx_lifestyle='{}.app_idx_lifestyle'.format(write_schema_target)
tb_idx_table_lifestyle='{}.idx_table_lifestyle'.format(write_schema_target) #LSTYLE_IDX_MNTH
tb_interest_lifestyle='{}.interest_lifestyle'.format(write_schema_target) #LSTYLE_FNL_LSTYLE


#IDX_TABLE_LIFESTYLE
spark.sql('''
INSERT OVERWRITE TABLE {tb_idx_table_lifestyle} PARTITION (par_key)
select 
        mnth_id,
        subr_id,
        'DTN' source,
        acct_type_cd,
        max(case when column_nm = 'adult_content' then idx else 0 end) cate_adult_content_idx,
        max(case when column_nm = 'automobile' then idx else 0 end) cate_automobile_idx,
        max(case when column_nm = 'beauty_fashion' then idx else 0 end) cate_beauty_fashion_idx,
        max(case when column_nm = 'reading' then idx else 0 end) cate_reading_idx,
        max(case when column_nm = 'communication' then idx else 0 end) cate_communication_idx,
        max(case when column_nm = 'dating' then idx else 0 end) cate_dating_idx,
        max(case when column_nm = 'food_drink' then idx else 0 end) cate_food_drink_idx,
        max(case when column_nm = 'education' then idx else 0 end) cate_education_idx,
        max(case when column_nm = 'financial' then idx else 0 end) cate_financial_idx,
        max(case when column_nm = 'gadget' then idx else 0 end) cate_gadget_idx,
        max(case when column_nm = 'gambling' then idx else 0 end) cate_gambling_idx,
        max(case when column_nm = 'game' then idx else 0 end) cate_game_idx,
        max(case when column_nm = 'government' then idx else 0 end) cate_government_idx,
        max(case when column_nm = 'grocery' then idx else 0 end) cate_grocery_idx,
        max(case when column_nm = 'health_fitness' then idx else 0 end) cate_health_fitness_idx,
        max(case when column_nm = 'horoscope' then idx else 0 end) cate_horoscope_idx,
        max(case when column_nm = 'house_property' then idx else 0 end) cate_house_property_idx,
        max(case when column_nm = 'internet_mobile_service_provider' then idx else 0 end) cate_internet_mobile_service_provider_idx,
        max(case when column_nm = 'job_search' then idx else 0 end) cate_job_search_idx,
        max(case when column_nm = 'map' then idx else 0 end) cate_map_idx,
        max(case when column_nm = 'movie_theatre_entertainment' then idx else 0 end) cate_movie_theatre_entertainment_idx,
        max(case when column_nm = 'news' then idx else 0 end) cate_news_idx,
        max(case when column_nm = 'shopping' then idx else 0 end) cate_shopping_idx,
        max(case when column_nm = 'photo_video' then idx else 0 end) cate_photo_video_idx,
        max(case when column_nm = 'social' then idx else 0 end) cate_social_idx,
        max(case when column_nm = 'sports' then idx else 0 end) cate_sports_idx,
        max(case when column_nm = 'streaming' then idx else 0 end) cate_streaming_idx,
        max(case when column_nm = 'tools' then idx else 0 end) cate_tools_idx,
        max(case when column_nm = 'transportation' then idx else 0 end) cate_transportation_idx,
        max(case when column_nm = 'travel' then idx else 0 end) cate_travel_idx,
        max(case when column_nm = 'weather' then idx else 0 end) cate_weather_idx,
        max(case when column_nm = 'work_business' then idx else 0 end) cate_work_business_idx,
        max(case when column_nm = 'utility' then idx else 0 end) cate_utility_idx,
        max(case when column_nm = 'parenting_kids' then idx else 0 end) cate_parenting_kids_idx,
        max(case when column_nm = 'migrant' then idx else 0 end) cate_migrant_idx,
        max(case when column_nm = 'automobile_member' then idx else 0 end) subcate_automobile_member_idx,
        max(case when column_nm = 'automobile_market_place' then idx else 0 end) subcate_automobile_market_place_idx,
        max(case when column_nm = 'automobile_car_care' then idx else 0 end) subcate_automobile_car_care_idx,
        max(case when column_nm = 'cosmetic' then idx else 0 end) subcate_cosmetic_idx,
        max(case when column_nm = 'fashion' then idx else 0 end) subcate_fashion_idx,
        max(case when column_nm = 'spa_salon' then idx else 0 end) subcate_spa_salon_idx,
        max(case when column_nm = 'books' then idx else 0 end) subcate_books_idx,
        max(case when column_nm = 'comics_novel' then idx else 0 end) subcate_comics_novel_idx,
        max(case when column_nm = 'coffee_cafe' then idx else 0 end) subcate_coffee_cafe_idx,
        max(case when column_nm = 'restaurant' then idx else 0 end) subcate_restaurant_idx,
        max(case when column_nm = 'food_review' then idx else 0 end) subcate_food_review_idx,
        max(case when column_nm = 'fastfood' then idx else 0 end) subcate_fastfood_idx,
        max(case when column_nm = 'healthy' then idx else 0 end) subcate_healthy_idx,
        max(case when column_nm = 'food_delivery' then idx else 0 end) subcate_food_delivery_idx,
        max(case when column_nm = 'online_learning' then idx else 0 end) subcate_online_learning_idx,
        max(case when column_nm = 'institute' then idx else 0 end) subcate_institute_idx,
        max(case when column_nm = 'banking' then idx else 0 end) subcate_banking_idx,
        max(case when column_nm = 'lending' then idx else 0 end) subcate_lending_idx,
        max(case when column_nm = 'money_wallet' then idx else 0 end) subcate_money_wallet_idx,
        max(case when column_nm = 'investment_business' then idx else 0 end) subcate_investment_business_idx,
        max(case when column_nm = 'insurance' then idx else 0 end) subcate_insurance_idx,
        max(case when column_nm = 'app_purchase' then idx else 0 end) subcate_app_purchase_idx,
        max(case when column_nm = 'mobile_service' then idx else 0 end) subcate_mobile_service_idx,
        max(case when column_nm = 'adventure' then idx else 0 end) subcate_adventure_idx,
        max(case when column_nm = 'action' then idx else 0 end) subcate_action_idx,
        max(case when column_nm = 'casino_card' then idx else 0 end) subcate_casino_card_idx,
        max(case when column_nm = 'casual' then idx else 0 end) subcate_casual_idx,
        max(case when column_nm = 'mmorpg' then idx else 0 end) subcate_mmorpg_idx,
        max(case when column_nm = 'moba' then idx else 0 end) subcate_moba_idx,
        max(case when column_nm = 'sports' then idx else 0 end) subcate_sports_idx,
        max(case when column_nm = 'simulation' then idx else 0 end) subcate_simulation_idx,
        max(case when column_nm = 'survival' then idx else 0 end) subcate_survival_idx,
        max(case when column_nm = 'game_community' then idx else 0 end) subcate_game_community_idx,
        max(case when column_nm = 'fitness' then idx else 0 end) subcate_fitness_idx,
        max(case when column_nm = 'hospital_pharmacy' then idx else 0 end) subcate_hospital_pharmacy_idx,
        max(case when column_nm = 'horoscope' then idx else 0 end) subcate_horoscope_idx,
        max(case when column_nm = 'home_decoration' then idx else 0 end) subcate_home_decoration_idx,
        max(case when column_nm = 'property_market_place' then idx else 0 end) subcate_property_market_place_idx,
        max(case when column_nm = 'smart_home' then idx else 0 end) subcate_smart_home_idx,
        max(case when column_nm = 'broadband' then idx else 0 end) subcate_broadband_idx,
        max(case when column_nm = 'mobile_operator' then idx else 0 end) subcate_mobile_operator_idx,
        max(case when column_nm = 'financial_news' then idx else 0 end) subcate_financial_news_idx,
        max(case when column_nm = 'international_news' then idx else 0 end) subcate_international_news_idx,
        max(case when column_nm = 'local_news' then idx else 0 end) subcate_local_news_idx,
        max(case when column_nm = 'market_place' then idx else 0 end) subcate_market_place_idx,
        max(case when column_nm = 'social_networking' then idx else 0 end) subcate_social_networking_idx,
        max(case when column_nm = 'community_board' then idx else 0 end) subcate_community_board_idx,
        max(case when column_nm = 'artist_fan' then idx else 0 end) subcate_artist_fan_idx,
        max(case when column_nm = 'football' then idx else 0 end) subcate_football_idx,
        max(case when column_nm = 'other_sports' then idx else 0 end) subcate_other_sports_idx,
        max(case when column_nm = 'sport_streaming' then idx else 0 end) subcate_sport_streaming_idx,
        max(case when column_nm = 'content_streaming' then idx else 0 end) subcate_content_streaming_idx,
        max(case when column_nm = 'social_streaming' then idx else 0 end) subcate_social_streaming_idx,
        max(case when column_nm = 'movie_streaming' then idx else 0 end) subcate_movie_streaming_idx,
        max(case when column_nm = 'music_streaming' then idx else 0 end) subcate_music_streaming_idx,
        max(case when column_nm = 'freetv_streaming' then idx else 0 end) subcate_freetv_streaming_idx,
        max(case when column_nm = 'analytics' then idx else 0 end) subcate_analytics_idx,
        max(case when column_nm = 'cloud_service' then idx else 0 end) subcate_cloud_service_idx,
        max(case when column_nm = 'search_engine' then idx else 0 end) subcate_search_engine_idx,
        max(case when column_nm = 'storage' then idx else 0 end) subcate_storage_idx,
        max(case when column_nm = 'accommodation' then idx else 0 end) subcate_accommodation_idx,
        max(case when column_nm = 'airline' then idx else 0 end) subcate_airline_idx,
        max(case when column_nm = 'ota' then idx else 0 end) subcate_ota_idx,
        max(case when column_nm = 'travel_plan_review' then idx else 0 end) subcate_travel_plan_review_idx,
        max(case when column_nm = 'tour' then idx else 0 end) subcate_tour_idx,
        max(case when column_nm = 'car_rental' then idx else 0 end) subcate_car_rental_idx,
        current_timestamp() as loaddate,
        mnth_id as par_key 
from (
       select
              a.mnth_id,
              a.subr_id,
              a.acct_type_cd,
              a.idx,
              trim(b.column_nm) as column_nm
       from {tb_lstyle_idx_cate} a
       inner join {tb_col_name} b
               on trim(a.app_cate) = trim(b.column_nm)
        and trim(b.level) = 'cate'
       where a.mnth_id = {mnth_id} --current month

       union all

       select
              a.mnth_id,
              a.subr_id,
              a.acct_type_cd,
              a.idx,
              trim(b.column_nm) as column_nm
       from {tb_lstyle_idx_subcate} a
       inner join {tb_col_name} b
               on trim(a.app_subcate) = trim(b.column_nm)
        and trim(b.level) = 'subcate'
       where a.mnth_id = {mnth_id} --current month
       ) a
group by 1,2,3,4
'''.format(tb_idx_table_lifestyle=tb_idx_table_lifestyle, tb_lstyle_idx_cate=tb_lstyle_idx_cate, tb_col_name=tb_col_name, mnth_id=mnth_id, tb_lstyle_idx_subcate=tb_lstyle_idx_subcate))