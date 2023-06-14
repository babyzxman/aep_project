CREATE OR REPLACE VIEW DTPVTA.ODS_DEF_CLSTR_MAST AS
 SELECT dim_def_clstr_mast.PP_CLSTR_CD,
        CASE WHEN (split_part(dim_def_clstr_mast.PP_CLSTR_NM, '-'::varchar(1), 2) = ''::varchar) THEN dim_def_clstr_mast.PP_CLSTR_NM ELSE split_part(dim_def_clstr_mast.PP_CLSTR_NM, '-'::varchar(1), 2) END AS PP_CLSTR_NM,
        split_part(dim_def_clstr_mast.PP_CLSTR_NM, '-'::varchar(1), 1) AS PP_TERRITORY_NM,
        dim_def_clstr_mast.PP_ZONE_CD,
        dim_def_clstr_mast.PP_ZONE_EN,
        dim_def_clstr_mast.PP_REGION_EN,
        dim_def_clstr_mast.PP_REGION_SRC_EN,
        dim_def_clstr_mast.PO_CLSTR_CD,
        dim_def_clstr_mast.PO_CLSTR_NM,
        NULL AS PO_TERRITORY_NM,
        dim_def_clstr_mast.PO_ZONE_CD,
        dim_def_clstr_mast.PO_ZONE_EN,
        dim_def_clstr_mast.PO_REGION_EN,
        dim_def_clstr_mast.PO_REGION_SRC_EN,
        dim_def_clstr_mast.PROVINCE_CD,
        dim_def_clstr_mast.PROVINCE_EN,
        dim_def_clstr_mast.PROVINCE_TH,
        dim_def_clstr_mast.AMPHUR_CD,
        dim_def_clstr_mast.AMPHUR_EN,
        dim_def_clstr_mast.AMPHUR_TH,
        dim_def_clstr_mast.TUMBON_CD,
        dim_def_clstr_mast.TUMBON_EN,
        dim_def_clstr_mast.TUMBON_TH,
        dim_def_clstr_mast.T_ZONE_CD,
        dim_def_clstr_mast.T_CLSTR_CD,
        dim_def_clstr_mast.T_HOP_CD,
        dim_def_clstr_mast.T_HOP_NM,		
        dim_def_clstr_mast.RCRD_STRT_DT AS REC_START_DT,
        dim_def_clstr_mast.RCRD_END_DT AS REC_END_DT
 FROM DTPVTB.DWR_DEF_CLSTR_MAST_HIST dim_def_clstr_mast;


	
