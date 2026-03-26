*&---------------------------------------------------------------------*
*& Interface - MDM_MDA-IB-I0044_Brand Master Inbound from Vendor
*&             portal to S4 system.                                    *
*&---------------------------------------------------------------------*
*& Title        :  Behavior Implementation Class
*& Item Ref     :  MDM_MDA-OB-I0061
*& Date         :  04/16/2025
*& Author       :  A.A.Vidura/TM6532
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #  Description                   *
*&---------------------------------------------------------------------*
*& 04/16/2025   A.A. Vidura   DS4K901291  DEV:MDA-IB-I0044-Brand Master (R2) *
*&---------------------------------------------------------------------*
CLASS zcl_bp_r_mda_brandcode DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_mda_brandcode.
TYPES: BEGIN OF gty_brand_s,
       brand_code TYPE wrf_brand_id,
       brand_desc TYPE wrf_brand_descr,
       END OF gty_brand_s,
       BEGIN OF gty_return_s,
       brand_code TYPE wrf_brand_id,
       brand_desc TYPE wrf_brand_descr,
       status type sy-subrc,
       END OF gty_return_s,
       BEGIN OF gty_MESSAGE_S,
        msgid    TYPE symsgid ,
        msgno    TYPE symsgno ,
        severity TYPE if_abap_behv_message=>t_severity,
      END OF gty_MESSAGE_S,
      gtt_brandcode type RANGE OF Z_C_MDA_BrandCode,
      gtt_brandresult type STANDARD TABLE OF Z_C_MDA_BrandCode with DEFAULT KEY,
      gtt_brand type STANDARD TABLE OF Z_C_MDA_BrandCode WITH EMPTY KEY
      .
      .
ENDCLASS.

CLASS zcl_bp_r_mda_brandcode IMPLEMENTATION.
ENDCLASS.
