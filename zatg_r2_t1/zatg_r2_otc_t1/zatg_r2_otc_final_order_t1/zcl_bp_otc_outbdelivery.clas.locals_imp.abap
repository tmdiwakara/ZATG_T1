*&-------------------------------------------------------------------------------*
*& Enhancement: OTC-OB-I0008 Final Order details to Dubai customs.               *
*&-------------------------------------------------------------------------------*
*& Title        :  Behavior Implementation for Z_R_OTC_OUTBDELIVERY
*& Item Ref     :  OTC-OB-I0008
*& Date         :  05-Feb-2025
*& Author       :  Thushara Samaradiwakara / TM6389
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer    Request #     Description                          *
*&-------------------------------------------------------------------------------*
*& 05-Feb-2025  TM6389        DS4K901108    DEV:OTC-OB-I0008-Final Order Info R2
*&-------------------------------------------------------------------------------*

CLASS lhc_outbdelivery DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR outbdelivery RESULT result.
    METHODS pick_and_post_goods_issue FOR MODIFY
      IMPORTING keys FOR ACTION outbdelivery~pick_and_post_goods_issue.

ENDCLASS.

CLASS lhc_outbdelivery IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD pick_and_post_goods_issue.
    READ ENTITIES OF z_r_otc_outbdelivery IN LOCAL MODE
    ENTITY outbdelivery
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_outb_deliveries).

    LOOP AT lt_outb_deliveries ASSIGNING FIELD-SYMBOL(<lf_outbdelv>).
      zcl_otc_outbdelivery=>pick_post_good_issue( iv_outbdelv = <lf_outbdelv>-%data ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_outbdelivery DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_outbdelivery IMPLEMENTATION.

  METHOD save_modified.
    TYPES: BEGIN OF ty_delivery_id,
             deliverydocument TYPE vbeln,
           END OF ty_delivery_id.

    DATA: lt_gistatuschange       TYPE zcl_bp_otc_outbdelivery=>gty_event_info,
          lt_gistatuscompleted    TYPE zcl_bp_otc_outbdelivery=>gty_gistatuscomplete,
          lt_createchanged        TYPE zcl_bp_otc_outbdelivery=>gty_createchanged_event,
          lt_create               TYPE zcl_bp_otc_outbdelivery=>gty_create,
          lt_delivery_ids         TYPE STANDARD TABLE OF ty_delivery_id WITH EMPTY KEY,
*          lt_returndeliverycreate TYPE zcl_bp_otc_outbdelivery=>gty_returndelivery_create,
          lt_retdelmaterialinspecwh TYPE zcl_bp_otc_outbdelivery=>gty_retdel_materialinspecwh.



    IF update-outbdelivery IS  NOT INITIAL.

*      SELECT  plant FROM i_deliverydocumentitem
*      FOR ALL ENTRIES IN @update-outbdelivery
*      WHERE deliverydocument EQ @update-outbdelivery-deliverydocument
*      INTO @DATA(lv_plant).
*      ENDSELECT.
*      IF sy-subrc NE 0.
*        CLEAR lv_plant.
*      ENDIF.

"BOC OTC-OB-I0022
"Getting the indicator once the return delivery is went through the Material inspection
      zcl_otc_retdel_matinsp_stat_wh=>get_instance( )->get_retdel_matinsp_wh(
        IMPORTING
          ev_matinsp_wh = DATA(lv_retdel_qc)   "Return Delivery Quality Check Completed
      ).
"EOC OTC-OB-I0022

      LOOP AT update-outbdelivery ASSIGNING FIELD-SYMBOL(<lf_outbdelivery>).

*
*        IF  <lf_outbdelivery>-blockchain IS NOT INITIAL.
**          DATA(lv_status) = <lf_outbdelivery>-overallgoodsmovementstatus.
*        ENDIF.

        APPEND VALUE #(
          deliverydocument           = <lf_outbdelivery>-deliverydocument
          deliverydocumenttype       = <lf_outbdelivery>-deliverydocumenttype
          overallgoodsmovementstatus = <lf_outbdelivery>-overallgoodsmovementstatus
          prevoverallgoodsmovementstatus = <lf_outbdelivery>-overallgoodsmovementstatus
*          overallgoodsmovementstatus = lv_status
*          prevoverallgoodsmovementstatus = lv_status
          sddocumentcategory         = <lf_outbdelivery>-sddocumentcategory
          salesorganization          =   <lf_outbdelivery>-salesorganization
*
        ) TO lt_gistatuschange .


        APPEND VALUE #(
          deliverydocument           = <lf_outbdelivery>-deliverydocument
          deliverydocumenttype       = <lf_outbdelivery>-deliverydocumenttype
          overallgoodsmovementstatus = <lf_outbdelivery>-overallgoodsmovementstatus
          prevoverallgoodsmovementstatus = <lf_outbdelivery>-overallgoodsmovementstatus
          sddocumentcategory         = <lf_outbdelivery>-sddocumentcategory
          salesorganization          = <lf_outbdelivery>-salesorganization
        ) TO lt_gistatuscompleted .


        APPEND VALUE #( deliverydocument = <lf_outbdelivery>-deliverydocument ) TO lt_delivery_ids.


        APPEND VALUE #(
          deliverydocument = <lf_outbdelivery>-deliverydocument
          salesorder = <lf_outbdelivery>-salesdocument
          salesordertype = <lf_outbdelivery>-salesordertype
*          plant = lv_plant
          ) TO lt_create.


"Trigger during Material Inspection for Return delivery OTC-OB-I0022
        IF lv_retdel_qc = abap_true.
          APPEND VALUE #(
             deliverydocument                = <lf_outbdelivery>-deliverydocument
*             customerreturndelivery         = <lf_outbdelivery>-deliverydocument
             deliverydocumenttype            = <lf_outbdelivery>-deliverydocumenttype
             sddocumentcategory              = <lf_outbdelivery>-sddocumentcategory
             deliveryblockchain              = <lf_outbdelivery>-blockchain
          ) TO lt_retdelmaterialinspecwh.

        ENDIF.
      ENDLOOP.
      zcl_bp_otc_outbdelivery=>raise_event_create( it_event_info = lt_create  ).

      DELETE ADJACENT DUPLICATES FROM lt_delivery_ids.
      IF lt_delivery_ids IS NOT INITIAL.
        SELECT _item_data~deliverydocument, deliverydocumenttype, plant, specialstocktype, goodsmovementtype, materialtype
            FROM z_c_ptp_stk_delv_document AS _item_data
          INNER JOIN @lt_delivery_ids AS _del_ids ON _del_ids~deliverydocument = _item_data~deliverydocument
          INTO TABLE @DATA(lt_itemdata).

        LOOP AT lt_itemdata ASSIGNING FIELD-SYMBOL(<lf_outbitem>).
          APPEND VALUE #(
            deliverydocument           = <lf_outbitem>-deliverydocument
            plant       = <lf_outbitem>-plant
            deliverydocumenttype = <lf_outbitem>-deliverydocumenttype
            specialstocktype = <lf_outbitem>-specialstocktype
            materialtype          = <lf_outbitem>-materialtype
          ) TO lt_createchanged .
        ENDLOOP.

        zcl_bp_otc_outbdelivery=>raise_event_createchanged( it_event_info = lt_createchanged ).
      ENDIF.


      zcl_bp_otc_outbdelivery=>raise_event( it_event_info = lt_gistatuschange ).
      zcl_bp_otc_outbdelivery=>raise_gistatuscomplete( it_event_info =  lt_gistatuscompleted ).
"Trigger during Material Inspection for Return delivery OTC-OB-I0022
      zcl_bp_otc_outbdelivery=>raise_event_returndelivery( it_event_info =  lt_retdelmaterialinspecwh ).

    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_otc_outbdelivery.
  PUBLIC SECTION.

    CLASS-METHODS: on_pgi_event
      IMPORTING it_pgi_event TYPE zcl_bp_otc_outbdelivery=>gty_event_info,
      on_gistatuscomplete IMPORTING it_event_info TYPE zcl_bp_otc_outbdelivery=>gty_gistatuscomplete,
      on_createchanged IMPORTING it_event_info TYPE zcl_bp_otc_outbdelivery=>gty_createchanged_event,
      on_create IMPORTING it_event_info TYPE zcl_bp_otc_outbdelivery=>gty_create,
*      on_returnDelivery_create IMPORTING it_event_info TYPE zcl_bp_otc_outbdelivery=>gty_returndelivery_create,
      on_retdel_materialinpecwh IMPORTING it_event_info TYPE zcl_bp_otc_outbdelivery=>gty_retdel_materialinspecwh.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_pgi_event.
    RAISE ENTITY EVENT z_r_otc_outbdelivery~gistatuschange FROM it_pgi_event.
  ENDMETHOD.

  METHOD on_gistatuscomplete.
    RAISE ENTITY EVENT z_r_otc_outbdelivery~gistatuscompleted FROM it_event_info.
  ENDMETHOD.

  METHOD on_createchanged.
    RAISE ENTITY EVENT z_r_otc_outbdelivery~createchanged FROM it_event_info.
  ENDMETHOD.

  METHOD on_create.
    RAISE ENTITY EVENT z_r_otc_outbdelivery~create FROM it_event_info.
  ENDMETHOD.

*"   METHOD on_returndelivery_create.
*    RAISE ENTITY EVENT z_r_otc_outbdelivery~ReturnDeliveryCreate FROM it_event_info.
*  ENDMETHOD.

"Trigger during Material Inspection for Return delivery OTC-OB-I0022
   METHOD on_retdel_materialinpecwh.
    RAISE ENTITY EVENT z_r_otc_outbdelivery~ReturnDeliveryMaterialInspecWh FROM it_event_info.
  ENDMETHOD.
ENDCLASS.
