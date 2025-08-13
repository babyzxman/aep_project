ALTER SESSION SET UseDepotForReads=0; 
ALTER  SESSION SET S3BucketConfig=
'[
    {
        "bucket": "${AWS_BUCKET_VCDM_OB}",
        "endpoint": "${AWSENDPOINT}",
        "protocol": "${AWS_PROTOCOL_VCDM_OB}" ,
        "enableVirtualAddressing": false
    }
]';
ALTER SESSION SET S3BucketCredentials='[
    {
        "bucket": "${AWS_BUCKET_VCDM_OB}",
        "accessKey": "${AWS_ACCESSKEY_VCDM_OB}",
        "secretAccessKey": "${AWS_SECRETKEY_VCDM_OB}"
    }
]';
ALTER  SESSION SET  AWSCAFile = '/home/dbadmin/Admin/cert/ca-bundle';
EXPORT /*+LABEL (FCT_SR_REQUEST_D)*/
        TO PARQUET(directory='s3://prd-datamart-vertica-outbound-bc/ob_datasync/EDMAIML/FCT_SR_REQUEST_D',ifDirExists='append')
   OVER(PARTITION BY DATA_DT)
   AS SELECT 
	KEY_DAY, SR_NBR, SR_CTGRY_ID, SR_CTGRY, SR_SUB_CTGRY, PROD_LINE, PROD_TYPE, SR_ISSUE, SR_OPEN_DT, SR_CLOSE_DT, CREATOR_DIVISION, CREATOR_ID, ACCT_TYPE, PROD_KEY, SR_RSN, SR_STAT, SR_SUB_STAT, SR_RESOLUTION, SR_SRC, SR_RESULT, SEVERITY, "SOURCE" , VC_LOAD_DT
	,NTWK_CMPLNT_IND
	FROM (
	SELECT 
	KEY_DAY, SR_NBR, SR_CTGRY_ID, SR_CTGRY, SR_SUB_CTGRY, PROD_LINE, PROD_TYPE, SR_ISSUE, SR_OPEN_DT, SR_CLOSE_DT, CREATOR_DIVISION, CREATOR_ID, ACCT_TYPE, PROD_KEY, SR_RSN, SR_STAT, SR_SUB_STAT, SR_RESOLUTION, SR_SRC, SR_RESULT, SEVERITY, "SOURCE" , VC_LOAD_DT
	,case WHEN (source = 'DTN' and upper (SR_CTGRY)like '%NETWORK%') THEN 1
                  WHEN (PROD_LINE IN ('True Online')
              AND SR_CTGRY = 'Complaint'
              AND PROD_TYPE IN ('ADSL','ADSL Non Fac','ADSL Non Pots','FLP DSLAM','FTTC','DOCSIS','FLP DOCSIS','Fiber to home','Fixed Line')
              AND (SR_SUB_CTGRY IN ('Internet เชื่อมต่อไม่ได้','Internet ช้า','Internet หลุดบ่อย','เปิด Web ไม่ได้','เปิด Website ไม่ได้บาง Web','ใช้กล้องวงจรปิดไม่ได้','ใช้งาน Netflix ไม่ได้','ใช้งาน VPN ไม่ได้','ใช้งานบาง Program/App ไม่ได้')
                   OR SR_SUB_CTGRY LIKE 'แจ้งเสีย%')
              AND SR_SUB_CTGRY NOT IN ('แจ้งเสีย-Application True','แจ้งเสีย-WiFi')
              AND NOT (UPPER(SR_ISSUE) LIKE '%PROACTIVE%' OR
	 	               UPPER(SR_ISSUE) LIKE '%PREVENTIVE%' OR
		               UPPER(SR_ISSUE) LIKE '%PRO ACTIVE%' OR
	 	               UPPER(SR_ISSUE) LIKE '%SNR MO%' OR
		               UPPER(SR_ISSUE) LIKE '%MONITOR%' OR
		               UPPER(SR_ISSUE) LIKE '%REPEAT%ESCALATION%') ) THEN 1
              WHEN (upper (SOURCE) = 'TRUE' AND SR_CTGRY = 'Complaint'
                    AND CREATOR_DIVISION NOT IN ('CM Training','MNP Operation')        
                    AND SR_SUB_CTGRY IN ('แจ้งเสีย - รอรับบริการ',
                                         'แจ้งเสีย IOT',
                                                                                  'แจ้งเสีย True Solution',
                                                                                  'แจ้งเสีย Voice-LTE/Wifi',
                                                                                  'แจ้งเสีย-Application Non True',
                                                                                  'แจ้งเสีย-Internet&Data',
                                                                                  'แจ้งเสีย-MNP ย้ายค่ายเบอร์เดิม',
                                                                                  'แจ้งเสีย MobiOffice',
                                                                                  'แจ้งเสีย-Voice Call',
                                                                                  'แจ้งเสีย-เปิด-สมัคร/ติดตั้ง',
                                                                                  'แจ้งเสีย-คุณภาพสัญญาณ',
                                                                                  'แจ้งเสีย-คุณภาพสัญญาณ Business',
                                                                                  'แจ้งเสีย-คุณภาพสัญญาณ Premium',
                                                                                  'แจ้งเสีย-ชำระเงิน/เติมเงิน',
                                                                                  'แจ้งเสีย-ชำระเงิน/เติมเงิน(DL)',
                                                                                  'แจ้งเสีย-บริการเสริม(VAS)',
                                                                                  'แจ้งเสีย-บริการต่างประเทศ',
                                                                                  'แจ้งเสีย-บริการลูกค้าองค์กร',
                                                                                  'ปัญหาการเติมเงิน',
                                                                                  'ร้องเรียน-ตรวจสอบค่าบริการ',
                                                                                  'ร้องเรียน-พื้นที่/คุณภาพสัญญาณ',
                                                                                  'ปัญหา Internet&Data',
                                                                                  'ปัญหา Voice Call',
                                                                                  'ปัญหา Voice-LTE/Wifi',
                                                                                  'ปัญหา Voice&Data',
                                                                                  'พื้นที่/คุณภาพสัญญาณไม่ดี'))
                                                                                 then 1 else 0 end as NTWK_CMPLNT_IND
              ,to_char(vc_data_dt,'YYYYMMDD') as DATA_DT
from EDMACS.FCT_SR_REQUEST_D
where 1=1
and PROD_LINE not in ('True Solution', 'True Equipment', 'True Visions' )
and prod_key is not null
and vc_data_dt = '${BUSINESS_DATE}'
and (date (SR_OPEN_DT) = date'${BUSINESS_DATE}'
       or date(SR_CLOSE_DT) = date'${BUSINESS_DATE}'
        )
) aa 