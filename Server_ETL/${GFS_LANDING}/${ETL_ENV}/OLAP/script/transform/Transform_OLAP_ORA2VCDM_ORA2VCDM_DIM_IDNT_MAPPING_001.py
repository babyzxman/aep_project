#######################################################################
#  Script               :  Transform_<>.sql
#  Project              :  Data Monetization
#  --------------------------------------------------------------------
#  Target Table         :  EDWACS.DIM_IDNT_MAPPING
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Apipa K.            2024-03-12         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
from pyspark import SparkContext, SparkConf
from pyspark.sql.session import SparkSession
from pyspark.sql.types import StructType, StructField, StringType, IntegerType,DoubleType
from pyspark.sql.functions import *
from pyspark.sql import *
from pyspark import sql
import sys
import os

# This is required to initialize sys.setdefaultencoding()
reload(sys)  
sys.setdefaultencoding('utf-8')


# Create the spark session
spark = SparkSession \
    .builder \
    .getOrCreate()
spark_context = spark.sparkContext
sql_context = sql.SQLContext(spark_context)

###############################

query_true_comcust="""
SELECT 
    CUST_KEY
   ,IDNT_NBR  AS TRU_IDNT_NBR
FROM COMMONAPPO.DIM_CUST
WHERE CUST_TYP_CD ='2'
AND CUST_KEY IN (1260251,13985039,1311787,15091089,2032687)
"""

df_comcust = spark.read.format('jdbc').option('url','jdbc:oracle:thin:@//10.94.154.210:1521/TDMDBPR') \
    .option('query',query_true_comcust) \
    .option('user','APIPA_V90003250').option('password','NcUR#z3nksXbjAMm') \
    .option('driver', 'oracle.jdbc.OracleDriver').load()

df_comcust.show()
query_true_acscust="""
SELECT 
    DIM.CUST_KEY
   ,DIM.IDNT_NBR  AS TRU_IDNT_NBR
   ,DIM.IDNT_TYP  AS IDNT_TYP
   ,CASE WHEN DUP.MULTI_FLG='Y' THEN 
         CASE WHEN REGEXP_LIKE(DIM.IDNT_NBR, '^[0-9]+$')  AND LENGTH(DIM.IDNT_NBR) = '13' THEN 'Thai ID'
              WHEN REGEXP_LIKE(DIM.IDNT_NBR, '^[A-Za-z]') THEN 'Passport'
              ELSE 'Others'
         END 
     ELSE DIM.IDNT_TYP  END TRU_IDNT_TYP
   ,lower(rawtohex(standard_hash(concat(concat('240079#DataMonetiz@tion',lower(DIM.IDNT_NBR)),utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(lower(DIM.IDNT_NBR))) )) ,'SHA256'))) AS HASH_IDNT_NBR
   ,'TRUE' AS SOURCE
FROM TEDWACSAPPO.DIM_CUST DIM
LEFT JOIN (
SELECT 
    IDNT_NBR 
    ,'Y' AS MULTI_FLG
FROM TEDWACSAPPO.DIM_CUST
WHERE CUST_TYP_CD ='2'
AND CUST_KEY IN (1260251,13985039,1311787,15091089,2032687)
GROUP BY IDNT_NBR
HAVING COUNT(DISTINCT IDNT_TYP) > 1
)DUP
ON DIM.IDNT_NBR = DUP.IDNT_NBR
WHERE CUST_TYP_CD ='2'
AND  CUST_KEY IN (1260251,13985039,1311787,15091089,2032687)
"""

df_acscust = spark.read.format('jdbc').option('url','jdbc:oracle:thin:@//10.94.154.210:1530/TDWPRD') \
    .option('query',query_true_acscust) \
    .option('user','APIPA_V90003250').option('password','fpj6bQ5kt9XC7#Nw') \
    .option('driver', 'oracle.jdbc.OracleDriver').load()  
df_acscust.show()

## Perform a join operation
joined_df = df_acscust.join(df_comcust,'CUST_KEY','inner')
df_custtrue = joined_df.select(df_comcust.TRU_IDNT_NBR,'TRU_IDNT_TYP','HASH_IDNT_NBR','CUST_KEY','SOURCE')
df_custtrue.show()


## Select specific columns and apply distinct
distinct_true_df = df_custtrue.select('TRU_IDNT_NBR','TRU_IDNT_TYP','HASH_IDNT_NBR').distinct()
distinct_true_df.show()


query_dtac_cust="""
SELECT 
 CAST(PARTY_ID AS BIGINT) AS CUST_KEY
,CUST_IDFCN_NUM AS DTN_IDNT_NBR
,CUST_IDFCN_TYPE_NM  AS DTN_IDNT_TYP
,lower(sha256(concat(concat('240079#DataMonetiz@tion' 
                    ,lower(VoltageSecureAccess(CUST_IDFCN_NUM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ))
                    )
        ,bash64encode(lower(VoltageSecureAccess(CUST_IDFCN_NUM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' )))))) AS HASH_IDNT_NBR
,'DTAC' AS SOURCE
FROM DTPVTA.SNP_CUSTOMER
WHERE DAY_ID = '2024-03-23'
 AND VoltageSecureAccess(CUST_IDFCN_NUM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ) 
    in ('1101400062826','3100603384823','309901710024')

"""
df_dtaccust = spark.read.format('jdbc').option('url','jdbc:vertica://10.94.166.105:5433/aepproddb') \
    .option('query',query_dtac_cust) \
    .option('user','aepvuser').option('password','@Mar_2020') \
    .option('driver', 'com.vertica.jdbc.Driver').load() \
  
# Select specific columns and apply distinct
distinct_dtac_df = df_dtaccust.select('DTN_IDNT_NBR','DTN_IDNT_TYP','HASH_IDNT_NBR').distinct()
distinct_dtac_df.show()

## Perform a join operation

joined_dtactrue = distinct_dtac_df.join(distinct_true_df,'HASH_IDNT_NBR','full')
df_merge_dtactrue = joined_dtactrue.select("DTN_IDNT_NBR","DTN_IDNT_TYP","TRU_IDNT_NBR","TRU_IDNT_TYP","HASH_IDNT_NBR")
df_merge_dtactrue.show()


##join custkey
mergecust_dtac = df_merge_dtactrue.join(df_dtaccust,'HASH_IDNT_NBR','inner')
mergecust_dtac2 = mergecust_dtac.select(df_merge_dtactrue.TRU_IDNT_NBR,df_merge_dtactrue.TRU_IDNT_TYP,df_merge_dtactrue.DTN_IDNT_NBR,df_merge_dtactrue.DTN_IDNT_TYP,"HASH_IDNT_NBR","CUST_KEY","SOURCE")

mergecust_true= df_merge_dtactrue.join(df_custtrue,'HASH_IDNT_NBR','inner')
mergecust_true2 = mergecust_true.select(df_merge_dtactrue.TRU_IDNT_NBR,df_merge_dtactrue.TRU_IDNT_TYP,df_merge_dtactrue.DTN_IDNT_NBR,df_merge_dtactrue.DTN_IDNT_TYP,"HASH_IDNT_NBR","CUST_KEY","SOURCE")

## Print the schema
mergecust_dtac2.printSchema()
mergecust_true2.printSchema()
#
##### Concatenate DataFrames
combined_df = mergecust_dtac2.union(mergecust_true2)
combined_df = combined_df.withColumn("CUST_KEY", combined_df["CUST_KEY"].cast("bigint"))
combined_df.show()

#for NULL value in string columns only
columns = combined_df.columns 
#for NULL value in string columns only#
combined_df = combined_df.na.fill("NULL", subset=columns ) 
combined_df.printSchema()

combined_df.write \
    .format('jdbc') \
    .option('url','jdbc:vertica://10.95.163.216:5433/edmvdb') \
    .option('dbtable', 'EDWTMP.DIM_IDNT_MAPPING') \
    .option('user','OSAPIPA')\
    .option('password','FA$W)}^#Q9+stHV')\
    .option('driver', 'com.vertica.jdbc.Driver') \
    .mode('append').save()
    
# Release/close JDBC connection explicitly
spark.sparkContext._gateway.close()
# Stop the SparkSession when done
spark.stop()
