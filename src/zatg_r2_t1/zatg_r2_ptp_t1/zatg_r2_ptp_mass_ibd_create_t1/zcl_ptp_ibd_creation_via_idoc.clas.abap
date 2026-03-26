*&---------------------------------------------------------------------*
*& Enhancement PTP_E0001.                                              *
*&---------------------------------------------------------------------*
*& Title        :  Mass excel upload for IBD creation-class
*                  for performing the logic for the RAP implementation
*                  class ZBR_R_PTP_OPEN_PO
*& Item Ref     :  PTP_E0001/DS4K901619
*& Date         :  06/04/2025
*& Author       :  Rishabh Agarwal/TM6751
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXX*
*&---------------------------------------------------------------------*
CLASS zcl_ptp_ibd_creation_via_idoc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: gtt_raw_data      TYPE STANDARD TABLE OF z_c_ptp_open_po,
           gtt_idoc_response TYPE STANDARD TABLE OF z_a_ptp_response.

    METHODS call_wrapper_idoc_ibd_create
      IMPORTING VALUE(it_data)        TYPE gtt_raw_data
      EXPORTING VALUE(et_idoc_status) TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_edids
                VALUE(et_idoc_data)   TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_data.

    METHODS send_mail_with_attachment
      IMPORTING it_idoc_status TYPE gtt_idoc_response
                iv_receiver    TYPE sy-uname.

  PROTECTED SECTION.
  PRIVATE SECTION.

    METHODS fill_control_segment
      EXPORTING VALUE(et_idoc_control) TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_control.

    METHODS fill_idoc_segment
      IMPORTING VALUE(it_data)      TYPE gtt_raw_data
      EXPORTING VALUE(et_idoc_data) TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_data.

ENDCLASS.



CLASS zcl_ptp_ibd_creation_via_idoc IMPLEMENTATION.
  METHOD call_wrapper_idoc_ibd_create.

    DATA: lv_input_method       TYPE zif_ptp_wrap_idoc_input_synch=>iv_input_method,
          lv_mass_processing    TYPE zif_ptp_wrap_idoc_input_synch=>iv_mass_processing,
          lt_return_var         TYPE zif_ptp_wrap_idoc_input_synch=>tt_return_variables,
          lt_serialization_info TYPE zif_ptp_wrap_idoc_input_synch=>tt_serialization_info,
          lt_idoc_status        TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_edids,
          lt_idoc_control       TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_control,
          lt_idoc_data          TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_data.

    " fill the control record segment
    me->fill_control_segment(
    IMPORTING
      et_idoc_control = lt_idoc_control ).

    " fill the idoc segment
    me->fill_idoc_segment(
      EXPORTING
        it_data      = it_data
        IMPORTING
          et_idoc_data = lt_idoc_data
    ).

    IF lt_idoc_control IS NOT INITIAL AND lt_idoc_data IS NOT INITIAL.
      " call the wrapper class for FM to post the IDOC
      zcl_ca_wrap_factory_idoc_in_sy=>create_ibd_instance( )->create_inbound_delivery(
        EXPORTING
          it_idoc_control       = lt_idoc_control
          it_idoc_data          = lt_idoc_data
          it_idoc_status        = lt_idoc_status
        IMPORTING
          et_idoc_status        = et_idoc_status
      ).
      et_idoc_data = lt_idoc_data.

    ENDIF.
  ENDMETHOD.

  METHOD fill_control_segment.

    et_idoc_control = VALUE #( ( mandt = sy-mandt
                               docrel = '758'
                               direct = '2'
                               idoctp = zcl_atg_ptp_constants=>gc_ptp_e0001_idoctype
                               mestyp = zcl_atg_ptp_constants=>gc_ptp_e0001_mestype
                               cimtyp = zcl_atg_ptp_constants=>gc_ptp_e0001_cimtyp
                               sndpor = |SAP{ sy-sysid }|
                               sndprt = zcl_atg_ptp_constants=>gc_ptp_e0001_port
                               sndprn = |{ sy-sysid }CLNT{ sy-mandt }|
                               rcvpor = |SAP{ sy-sysid }|
                               rcvprt = zcl_atg_ptp_constants=>gc_ptp_e0001_port
                               rcvprn = |{ sy-sysid }CLNT{ sy-mandt }|
                               credat = cl_abap_context_info=>get_system_date( )
                               cretim = cl_abap_context_info=>get_system_time( ) ) ).

  ENDMETHOD.

  METHOD fill_idoc_segment.
    DATA: ls_edidd    TYPE zif_ptp_wrap_idoc_input_synch=>ty_idoc_data,
          ls_e1edl20  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl20,
          ls_e1edl22  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl22,
          ls_e1edl18  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl18,
          ls_e1edt13  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edt13,
          ls_e1edl24  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl24,
          ls_e1edl11  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl11,
          ls_e1edl41  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl41,
          ls_e1edl37  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl37,
          ls_e1edl44  TYPE zif_ptp_wrap_idoc_input_synch=>ty_e1edl44,
          ls_ze1edl20 TYPE zif_ptp_wrap_idoc_input_synch=>ty_ze1edl20.

    DATA: lt_idoc_data  TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_data,
          lt_hunit_data TYPE zif_ptp_wrap_idoc_input_synch=>tt_idoc_data.
    DATA: lv_status TYPE c LENGTH 1,
          lv_number TYPE c LENGTH 10,
          lv_hu_id  TYPE c LENGTH 20.

    DATA(lt_data) = it_data.
    DATA(lv_counter) = 000010.
    DATA(lv_huitem)  = 000010.
    DATA(lv_segnum)  = 000001.
    DATA(lv_posex)   = 000010.

*    LOOP AT lt_data INTO DATA(ls_data).
    LOOP AT lt_data INTO DATA(ls_po_data) GROUP BY ( purchaseorder = ls_po_data-purchaseorder orderitem = ls_po_data-orditm ) REFERENCE INTO DATA(lo_po_grp).
      DATA(lv_pack_qty) = VALUE i(  ).
      LOOP AT GROUP lo_po_grp INTO DATA(ls_data).
*
        lv_pack_qty += ls_data-packingqty.
*      lv_pack_qty = REDUCE #( INIT lv_val TYPE i FOR ls_pck_data IN GROUP lo_po_grp NEXT lv_val = lv_val + ls_pck_data-packingqty ).

      ENDLOOP.

      " check if serial number is passed or not in the file
      IF ls_data-serialno IS NOT INITIAL.
        DATA(lv_serial_no_passed) = abap_true.
      ENDIF.
      "check if handling unit is passed
      IF ls_data-huexternalid IS NOT INITIAL.
        DATA(lv_handlingunit_passed) = abap_true.
      ENDIF.

      IF sy-tabix EQ 1.

        DATA(lo_obj) = NEW zcl_ca_number_range(  ).
        lo_obj->draw_number(
          EXPORTING
            iv_range_nr   = '01'
            iv_object     = 'ZLIFEX_NR'
          IMPORTING
            ev_number     = DATA(lv_nbr)
            ev_status     = lv_status
        ).

        IF lv_status EQ 'S'.
          lv_number = |{ lv_nbr ALPHA = OUT }|.
        ENDIF.

        ls_e1edl20 = VALUE #( vbeln = lv_number
                              bolnr = ls_data-billoflading
                              lifex = ls_data-containerid
                              podat = ls_data-deliverydate ).
        ls_edidd = VALUE #( mandt  = sy-mandt
                            hlevel = '01'
                            segnam = 'E1EDL20'
                            sdata  = ls_e1edl20 ).

        APPEND ls_edidd TO lt_idoc_data.
        CLEAR: ls_edidd, lv_number, lv_nbr.
*        lv_segnum += 1.

        "Custom segment
        ls_ze1edl20 = VALUE #( invoice_reference  = ls_data-invoicerefno
                               bill_of_entry      = ls_data-billofentry
                               declaration_number = ls_data-declarationno
                               mode_of_shipment   = ls_data-modeofship ).
        ls_edidd = VALUE #( mandt  = sy-mandt
                            hlevel = '02'
                            segnam = 'ZE1EDL20'
                            sdata  = ls_ze1edl20 ).

        APPEND ls_edidd TO lt_idoc_data.
        CLEAR ls_edidd.
*        lv_segnum += 1.

        " Shipping point
        SELECT SINGLE FROM z_i_shippingpoint
        FIELDS vstel
        WHERE werks = @ls_data-plant
        INTO @ls_e1edl22-vstel_bez.
        IF sy-subrc EQ 0.
          ls_edidd = VALUE #( mandt  = sy-mandt
                              hlevel = '02'
                              segnam = 'E1EDL22'
                              sdata  = ls_e1edl22 ).

          APPEND ls_edidd TO lt_idoc_data.
          CLEAR ls_edidd.
*          lv_segnum += 1.
        ENDIF.

        ls_e1edl18 = VALUE #( qualf = 'ORI' ).
        ls_edidd = VALUE #( mandt  = sy-mandt
                            hlevel = '02'
                            segnam = 'E1EDL18'
                            sdata  = ls_e1edl18 ).

        APPEND ls_edidd TO lt_idoc_data.
        CLEAR ls_edidd.
*        lv_segnum += 1.

        ls_e1edt13 = VALUE #( qualf = '007'
                              ntanf = ls_data-deliverydate ).

        ls_edidd = VALUE #( mandt  = sy-mandt
                            hlevel = '02'
                            segnam = 'E1EDT13'
                            sdata  = ls_e1edt13 ).

        APPEND ls_edidd TO lt_idoc_data.
        CLEAR ls_edidd.
*        lv_segnum += 1..

      ENDIF.

      "filling segment E1EDL24 for line item
      ls_e1edl24 = VALUE #( posnr = lv_counter
                            matnr = ls_data-material
                            lfimg = lv_pack_qty" ls_data-packingqty
                            meins = ls_data-quantityunit
                            vgbel = ls_data-purchaseorder
                            vgpos = ls_data-orditm ).

      ls_edidd = VALUE #( mandt  = sy-mandt
                          hlevel = '02'
                          segnam = 'E1EDL24'
                          sdata  = ls_e1edl24 ).
      APPEND ls_edidd TO lt_idoc_data.
      CLEAR ls_edidd.
      lv_counter += 10.
*      lv_segnum += 1.

      "if serial number and handling unit is initial just create the IBD by passing line item
      IF lv_serial_no_passed IS NOT INITIAL.
        LOOP AT GROUP lo_po_grp INTO DATA(ls_srnr_data).
          ls_e1edl11-sernr = ls_srnr_data-serialno.
          ls_edidd = VALUE #( mandt  = sy-mandt
                              hlevel = '03'
                              segnam = 'E1EDL11'
                              sdata  = ls_e1edl11 ).
          APPEND ls_edidd TO lt_idoc_data.
          CLEAR ls_edidd.
*        lv_segnum += 1.
        ENDLOOP.
      ENDIF.


      ls_e1edl41 = VALUE #( quali = '001'
                            bstnr = ls_data-purchaseorder
                            posex = ls_data-orditm ).

      ls_edidd = VALUE #( mandt  = sy-mandt
                          hlevel = '03'
                          segnam = 'E1EDL41'
                          sdata  = ls_e1edl41 ).
      APPEND ls_edidd TO lt_idoc_data.
      CLEAR ls_edidd.
*      lv_segnum += 1.
      lv_posex += 10.
      IF lv_handlingunit_passed IS NOT INITIAL.
        LOOP AT GROUP lo_po_grp INTO DATA(ls_hu_data).


          IF ls_hu_data-huexternalid EQ lv_hu_id.
            DATA(lv_new_handling_unit)   = abap_false.
          ELSE.
            CLEAR: lv_nbr, lv_number.
            DATA(lo_huunit_nbr) = NEW zcl_ca_fact_wrap_numbr_get_nxt( ).
            lo_huunit_nbr->get_number_next( )->number_get_next(
              EXPORTING
                iv_nr_range      = '01'
                iv_object        = 'RV_VEKP'
                iv_quantity      = '1'
                iv_subobject     = space
                iv_toyear        = '0000'
                iv_ignore_buffer = space
              IMPORTING
                ev_number        = lv_nbr
                ev_quantity      = DATA(lv_quantity)
                ev_returncode    = DATA(lv_return)
            ).

            IF lv_return EQ ' '.
              lv_number = |{ lv_nbr ALPHA = OUT }|.
            ENDIF.
          ENDIF.

          ls_e1edl37 = VALUE #( exidv = lv_number "ls_data-huexternalid
                                vhilm = zcl_atg_ptp_constants=>gc_ptp_e0001_vhilm
                                vhart = zcl_atg_ptp_constants=>gc_ptp_e0001_vhart
                                veltp = zcl_atg_ptp_constants=>gc_ptp_e0001_veltp
                                vhilm_ku = zcl_atg_ptp_constants=>gc_ptp_e0001_vhilm
                                ).
          ls_edidd = VALUE #( mandt  = sy-mandt
                              hlevel = '02'
                              segnam = 'E1EDL37'
                              sdata  = ls_e1edl37 ).
          APPEND ls_edidd TO lt_hunit_data.
          CLEAR ls_edidd.
*        lv_segnum += 1.

          ls_e1edl44 = VALUE #( velin = zcl_atg_ptp_constants=>gc_ptp_e0001_velin
                                posnr = lv_huitem
                                exidv = lv_number " ls_data-huexternalid
                                vemng = ls_hu_data-packingqty
                                vemeh = ls_hu_data-quantityunit
                                werks = ls_hu_data-plant
                                 ).
          ls_edidd = VALUE #( mandt  = sy-mandt
                              hlevel = '03'
                              segnam = 'E1EDL44'
                              sdata  = ls_e1edl44 ).
          APPEND ls_edidd TO lt_hunit_data.
          CLEAR ls_edidd.

*        lv_segnum += 1.


          lv_hu_id = ls_hu_data-huexternalid.
        ENDLOOP.
        lv_huitem += 10.
      ENDIF.
      CLEAR: lv_serial_no_passed,  lv_handlingunit_passed.
    ENDLOOP.
    APPEND LINES OF lt_hunit_data TO lt_idoc_data.


    LOOP AT lt_idoc_data ASSIGNING FIELD-SYMBOL(<lf_data>).
      <lf_data>-segnum = lv_segnum.
      lv_segnum += 1.
    ENDLOOP.

    et_idoc_data = lt_idoc_data.

  ENDMETHOD.

  METHOD send_mail_with_attachment.
    DATA(lo_call) = NEW zcl_ptp_bg_email_send_ibd_stat(
      it_data     = it_idoc_status
      iv_receiver = sy-uname
    ).

    lo_call->send_email( ).
*    DATA lr_operation       TYPE REF TO if_bgmc_op_single.
*    DATA lr_process         TYPE REF TO if_bgmc_process_single_op.
*    DATA lr_process_factory TYPE REF TO if_bgmc_process_factory.
*    DATA lr_bgmc            TYPE REF TO cx_bgmc.
*
*    lr_operation = NEW zcl_ptp_bg_email_send_ibd_stat(
*      it_data     = it_idoc_status
*      iv_receiver = sy-uname
*    ).
*    TRY.
*        lr_process_factory = cl_bgmc_process_factory=>get_default( ).
*
*        lr_process = lr_process_factory->create( ).
*
*        lr_process->set_name( 'IBD Status Report'
*                 )->set_operation( lr_operation ).
*
*        lr_process->save_for_execution( ).
*
*
*      CATCH cx_bgmc INTO lr_bgmc.
*        DATA(lv_message) =  lr_bgmc->get_longtext( ).
*    ENDTRY.

  ENDMETHOD.

ENDCLASS.
