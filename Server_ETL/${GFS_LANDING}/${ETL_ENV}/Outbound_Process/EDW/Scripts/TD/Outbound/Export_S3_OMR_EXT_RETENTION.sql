ALTER SESSION SET AWSAuth =  '${AWSAUTH}';
 
ALTER SESSION SET AWSEndpoint  = '${AWSENDPOINT}';  
 
EXPORT TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/temp_export/${BUSINESSDATE}/P_OB_S3_OMR_EXT_RETENTION_D',
                ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS
   select
StartDateTime,CustomerNumber,SubscriberNumber,Brand,Model,SubscriberName,SubscriberStatus,SwitchOnDate,CurrPackagePlanCode,CurrPackagePlanName,TelephoneType,DealerNumber,DealerName,IdNumber,IdType,CustomerBirthday,RetentionGrade,RetentionBehavior,Sweetheart,AOU,Channel,SubChannel,CreatedBy,RetentionTypeDescription,RetentionCauseOfChurn,RetentionReason,Status,MnpLastRequestDate,MnpPortOutStatus,MnpRetentionStatus,MnpRetentionBy,MnpRecipientOperator,MnpSMSAutoOffer,MnpValidate1Status,MnpValidate1Reason,CompanyName,CallDurationPrevious1M,CallDurationPrevious2M,CallDurationAverage3M,ARPUPrevious1M,ARPUPrevious2M,ARPUAverage3M,MOUPrevious1M,MOUPrevious2M,MOUAverage3M,InternetUsagePrevious1M,InternetUsagePrevious2M,InternetUsageAverage3M,MnpManualFlag,MnpManualFlagBy,RetentionLatestPINStatus,UserTeam,UserTeamName,ObjectID,MnpTargetListID,LastUpdate,LastUpdateBy,SwitchOffType,RetentionOfferCode1,RetentionOfferName1,RetentionOfferType1,RetentionOfferStart1,RetentionOfferStatus1,RetentionOfferCode2,RetentionOfferName2,RetentionOfferType2,RetentionOfferStart2,RetentionOfferStatus2,RetentionOfferCode3,RetentionOfferName3,RetentionOfferType3,RetentionOfferStart3,RetentionOfferStatus3,RetentionOfferCode4,RetentionOfferName4,RetentionOfferType4,RetentionOfferStart4,RetentionOfferStatus4,RetentionOfferCode5,RetentionOfferName5,RetentionOfferType5,RetentionOfferStart5,RetentionOfferStatus5,SBSCRPN_ID,FILE_DATE,FILE_NAME,BUSINESS_DATE,EXECUTION_ID,PROCESS_NAME,DW_LAST_UPDATE_TIME
   from 
   (select *,TO_CHAR(BUSINESS_DATE ,'YYYYMMDD') as  DATA_DT from DTPVTB.dwr_omr_ext_retention_cc where BUSINESS_DATE = DATE'${BUSINESSDATE}' ) a ;