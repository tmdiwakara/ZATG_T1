class zcl_ptp_sit_shrtg_post definition
  public
  final
  create public .

  public section.

    types:
      begin of gty_post_str,
        goodsmovementcode       type i_materialdocumenttp-goodsmovementcode,
        material                type i_materialdocumentitem_2-material,
        plant                   type i_materialdocumentitem_2-plant,
        storagelocation101      type i_materialdocumentitem_2-storagelocation,
        storagelocation301      type i_materialdocumentitem_2-storagelocation,
        goodsmvtyp101           type i_materialdocumentitem_2-goodsmovementtype,
        goodsmvtyp301           type i_materialdocumentitem_2-goodsmovementtype,
        quantityinentryunit     type i_materialdocumentitem_2-quantityinentryunit,
        entryunit               type i_materialdocumentitem_2-entryunit,
        iscompletelydelivered   type i_materialdocumentitem_2-iscompletelydelivered,
        materialdocitemtext101  type i_materialdocumentitem_2-materialdocumentitemtext,
        materialdocitemtext301  type i_materialdocumentitem_2-materialdocumentitemtext,
        goodsmovementreasoncode type mb_grbew,
        purchaseorder           type i_materialdocumentitem_2-purchaseorder,
        purchaseorderitem       type i_materialdocumentitem_2-purchaseorderitem,
        deliverydocument        type i_materialdocumentitem_2-deliverydocument,
        deliverydocumentitem    type i_materialdocumentitem_2-deliverydocumentitem,
      end of gty_post_str .
    types:
      gtt_param type standard table of z_i_ca_parameter .

    class-data gt_param type gtt_param .
    class-data gv_elikz type elikz.
    class-data gv_active type abap_boolean.
    class-data gv_reas101 type grtxt .
    class-data gv_reas301 type grtxt .

    methods process_sit
      importing
        !is_materialdocument type i_materialdocumentitem_2 .
    methods check_frmwrk_active
      returning
        value(rv_active) type abap_boolean .

    methods validations
      importing
        iv_deliverydocument  type gty_post_str-deliverydocument
        iv_purchaseorder     type gty_post_str-purchaseorder
        iv_purchaseorderitem type gty_post_str-purchaseorderitem
      exporting
        ev_flag              type abap_boolean.

  protected section.
  private section.

    methods post_discrepancy
      importing
        !is_post type gty_post_str.
    methods check_discrepancy
      importing
        !is_materialdocument type i_materialdocumentitem_2
      exporting
        !es_post             type gty_post_str
      returning
        value(rv_flag)       type abap_boolean .

    methods create_goodsmvt
      importing
        iv_goodsmttype       type i_materialdocumentitem_2-goodsmovementtype
        iv_materialdocitmtxt type i_materialdocumentitem_2-materialdocumentitemtext
        iv_stgloc            type i_materialdocumentitem_2-storagelocation
        is_post              type gty_post_str
      returning
        value(rv_flag)       type abap_boolean .

    methods bapi_create_goodsmvt
      importing
        iv_goodsmttype       type i_materialdocumentitem_2-goodsmovementtype
        iv_materialdocitmtxt type i_materialdocumentitem_2-materialdocumentitemtext
        iv_stgloc            type i_materialdocumentitem_2-storagelocation
        is_post              type gty_post_str
      returning
        value(rv_flag)       type abap_boolean .

    methods update_indelivery
      importing
        is_post type gty_post_str.

    methods update_po
      importing
        is_post type gty_post_str.


endclass.



class zcl_ptp_sit_shrtg_post implementation.


  method bapi_create_goodsmvt.

    data :ls_header  type zif_wrap_bapi_goodsmvt_create=>ty_goodsmvt_header,
          ls_mvt_hdr type zif_wrap_bapi_goodsmvt_create=>ty_goodsmvt_headret,
          lv_matdoc  type zif_wrap_bapi_goodsmvt_create=>ty_goodsmvt_headret-mat_doc,
          lv_year    type zif_wrap_bapi_goodsmvt_create=>ty_goodsmvt_headret-doc_year,
          lt_returns type zif_wrap_bapi_goodsmvt_create=>tt_return,
          lt_item    type zif_wrap_bapi_goodsmvt_create=>tt_item,
          ls_item    type zif_wrap_bapi_goodsmvt_create=>ty_item_create,
          ls_gmvcode type zif_wrap_bapi_goodsmvt_create=>ty_goodsmvt_code.

    ls_gmvcode-gm_code = is_post-goodsmovementcode.
    ls_header-doc_date = cl_abap_context_info=>get_system_date( ).
    ls_header-pstng_date = cl_abap_context_info=>get_system_date( ).

    ls_header = value #( doc_date =  cl_abap_context_info=>get_system_date( )
                        pstng_date = cl_abap_context_info=>get_system_date( ) ).

    lt_item =  value #( ( material = is_post-material
                        plant    = is_post-plant
                        stge_loc = iv_stgloc
                        move_type = iv_goodsmttype
                        entry_qnt = is_post-quantityinentryunit
                        entry_uom = is_post-entryunit
                        po_number = is_post-purchaseorder
                        po_item   = is_post-purchaseorderitem
                        deliv_numb = is_post-deliverydocument
                        deliv_item = is_post-deliverydocumentitem
                        item_text = iv_materialdocitmtxt ) ).

    zcl_wrap_factory_gr_create=>create_gr_instance( )->create_gr(
      exporting
        is_gmvt_hdr   = ls_header
        is_gmvt_code  = ls_gmvcode
      importing
        es_gmvt_hdr   = ls_mvt_hdr
        ev_matdoc     = lv_matdoc
        ev_matdocyear = lv_year
        et_returns    = lt_returns
      changing
        ct_item       = lt_item
    ).


  endmethod.


  method check_discrepancy.

    data :lv_shrt_qty type i_materialdocumentitem_2-quantityinbaseunit.

    "Calculate Shortage Quantity
    lv_shrt_qty = is_materialdocument-quantityinbaseunit - is_materialdocument-quantityinentryunit.

    "Check any shortage quantity and Deliverycompleted indicator enabled
    if lv_shrt_qty gt 0 and is_materialdocument-iscompletelydelivered is not initial.

      if me->gt_param is not initial.
        es_post-goodsmovementcode       = value #(   me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_goodsreceipt ]-propertyval1 optional ). "#EC CI_CONV_OK
        es_post-goodsmvtyp301           = value #(   me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_bwart301 ]-propertyval1 optional ). "#EC CI_CONV_OK
        es_post-goodsmvtyp101           = value #(   me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_bwart101 ]-propertyval1 optional ). "#EC CI_CONV_OK
        es_post-goodsmovementreasoncode = value #(   me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_reasoncode ]-propertyval1 optional ). "#EC CI_CONV_OK
        es_post-storagelocation101      = value #(   me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_receive_sl ]-propertyval1 optional ). "#EC CI_CONV_OK
        es_post-storagelocation301      = value #(   me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_receive_sl ]-propertyval1 optional ). "#EC CI_CONV_OK


        es_post = value #( material = is_materialdocument-material
                        plant = is_materialdocument-plant
                        quantityinentryunit  = lv_shrt_qty
                        entryunit = is_materialdocument-entryunit
                        deliverydocument = is_materialdocument-deliverydocument
                        deliverydocumentitem = is_materialdocument-deliverydocumentitem
                        purchaseorder = is_materialdocument-purchaseorder
                        purchaseorderitem = is_materialdocument-purchaseorderitem
                        materialdocitemtext101 = |STO { es_post-purchaseorder }/{ es_post-purchaseorderitem } Shortage GR of { es_post-quantityinentryunit } { es_post-entryunit } to { es_post-plant } { es_post-storagelocation101  }|
                  materialdocitemtext301 = |STO { es_post-purchaseorder }/{ es_post-purchaseorderitem } Shortage Qty Transfer of { es_post-quantityinentryunit } { es_post-entryunit } to Supplying Plan { es_post-plant } { es_post-storagelocation101  }| ) .


        rv_flag = 'X'.
      endif.
    endif.

  endmethod.


  method check_frmwrk_active.

    "Check Ricef Id is active or not to run the enhancement
    rv_active =  zcl_enhfrmwrk_utils=>validate_input( exporting
                                         im_enhid = zcl_atg_ptp_constants=>gc_ptp_e0023 ).

  endmethod.


  method create_goodsmvt.

    "BOIF -Material Document Interface BDEF for to create GR postings
*    modify entities of i_materialdocumenttp
*    entity materialdocument
*    create from value #( ( %cid = 'DOC_ID'
*    goodsmovementcode = is_post-goodsmovementcode
*    postingdate = cl_abap_context_info=>get_system_date( )
*    documentdate = cl_abap_context_info=>get_system_date( )
*    %control-goodsmovementcode = cl_abap_behv=>flag_changed
*    %control-postingdate = cl_abap_behv=>flag_changed
*    %control-documentdate = cl_abap_behv=>flag_changed
*    ) )
*    entity materialdocument
*    create by \_materialdocumentitem
*    from value #( (
*    %cid_ref = 'DOC_ID'
*    %target = value #( ( %cid = 'DOC_ID_001'
*    plant = is_post-plant
*    material = is_post-material
*    goodsmovementtype = iv_goodsmttype
*    storagelocation = iv_stgloc
*    quantityinentryunit = is_post-quantityinentryunit
*    entryunit = is_post-entryunit
*    materialdocumentitemtext = iv_materialdocitmtxt
*    goodsmovementreasoncode = is_post-goodsmovementreasoncode
*    purchaseorder = is_post-purchaseorder
*    purchaseorderitem = is_post-purchaseorderitem
*    deliverydocument = is_post-deliverydocument
*    deliverydocumentitem = is_post-deliverydocumentitem
*
*    %control-plant = cl_abap_behv=>flag_changed
*    %control-material = cl_abap_behv=>flag_changed
*    %control-goodsmovementtype = cl_abap_behv=>flag_changed
*    %control-storagelocation = cl_abap_behv=>flag_changed
*    %control-quantityinentryunit = cl_abap_behv=>flag_changed
*    %control-entryunit = cl_abap_behv=>flag_changed
*    %control-materialdocumentitemtext = cl_abap_behv=>flag_changed
*    %control-goodsmovementreasoncode  = cl_abap_behv=>flag_changed
*    %control-purchaseorder  = cl_abap_behv=>flag_changed
*    %control-purchaseorderitem  = cl_abap_behv=>flag_changed
*    %control-deliverydocument  = cl_abap_behv=>flag_changed
*    %control-deliverydocumentitem = cl_abap_behv=>flag_changed
*    ) )
* ) )
* mapped data(lt_mapped)
* failed data(lt_failed)
* reported data(lt_reported).
**
*    commit entities begin response of i_materialdocumenttp
*    failed data(ls_commit_failed)
*    reported data(ls_commit_reported).
**
*LOOP AT mapped-materialdocument ASSIGNING FIELD-SYMBOL(<keys_header>).
*
* CONVERT KEY OF i_materialdocumentTp
* FROM <keys_header>-%pid
* TO <keys_header>-%key.
*ENDLOOP.
*
*LOOP AT mapped-materialdocumentitem ASSIGNING FIELD-SYMBOL(<keys_item>).
*
* CONVERT KEY OF i_materialdocumentitemtp
* FROM <keys_item>-%pid
* TO <keys_item>-%key.
*ENDLOOP.
*
*
*    if  sy-subrc eq 0.
*      rv_flag = 'X'.
*    endif.
*    commit entities end.
  endmethod.


  method post_discrepancy.

    "Recieveing plant Discrepancy qty 101 movementtype
    "Call BO -EML inside for to create GR "Commented for internal testing
*    data(lv_101_post) = me->create_goodsmvt( exporting
*                                               iv_goodsmttype = is_post-goodsmvtyp101
*                                               iv_materialdocitmtxt = is_post-materialdocitemtext101
*                                               iv_stgloc  = is_post-storagelocation101
*                                               is_post        = is_post ).

    "Call BAPI inside TO create GR
    data(lv_101_post) = me->bapi_create_goodsmvt( exporting
                                               iv_goodsmttype = is_post-goodsmvtyp101
                                               iv_materialdocitmtxt = is_post-materialdocitemtext101
                                               iv_stgloc  = is_post-storagelocation101
                                               is_post        = is_post ).
    if lv_101_post is not initial.
      "Supplying plant Discrepancy qty 301 movementtype
*      data(lv_301_post) = me->create_goodsmvt( exporting
*                                                iv_goodsmttype = is_post-goodsmvtyp301
*                                                iv_materialdocitmtxt = is_post-materialdocitemtext301
*                                                iv_stgloc = is_post-storagelocation301
*                                                is_post        = is_post ).
      "Call BAPI inside TO create GR
      data(lv_301_post) = me->bapi_create_goodsmvt( exporting
                                                   iv_goodsmttype = is_post-goodsmvtyp301
                                                   iv_materialdocitmtxt = is_post-materialdocitemtext301
                                                   iv_stgloc = is_post-storagelocation301
                                                   is_post        = is_post ).

    endif.

    if lv_301_post is not initial.

      "Update Purchase Order
      me->update_po( exporting
                             is_post        = is_post ).

      "Update Inbound Delivery
      me->update_indelivery( exporting
                             is_post        = is_post ).

    endif.


  endmethod.


  method process_sit.

    data :ls_post_item type gty_post_str.

    "Check any shortage qty exists or not
    data(lv_shrtge) = me->check_discrepancy( exporting is_materialdocument = is_materialdocument
                                             importing es_post   =  ls_post_item ).

    if lv_shrtge is not initial.

      "Process operation for shortage Qty
      me->post_discrepancy( exporting is_post = ls_post_item ).
    endif.

  endmethod.


  method update_indelivery.

    data:ls_header         type zif_ptp_wrap_bapi_inbdeliv_chg=>ty_header_data,
         ls_header_control type zif_ptp_wrap_bapi_inbdeliv_chg=>ty_header_control,
         lt_item_data      type zif_ptp_wrap_bapi_inbdeliv_chg=>tt_item_data,
         lt_return1        type zif_ptp_wrap_bapi_inbdeliv_chg=>tt_return.

    ls_header-deliv_numb = is_post-deliverydocument.

    lt_item_data = value #( ( deliv_numb =  is_post-deliverydocument
                              deliv_item = is_post-deliverydocumentitem ) ).

    "Update inbound Delivery with Delivery Completed Indicator
    zcl_ptp_wrap_factory_inbdeliv=>create_ibd_instance( )->change_inbound_delivery( exporting
     is_header         = ls_header
     is_header_control = ls_header_control
     it_item_data      = lt_item_data
     importing
     et_returns        = lt_return1 ).

  endmethod.


  method update_po.

    data :ls_header     type zif_ptp_wrap_bapi_po_change=>ty_poheader,
          lt_poitem     type zif_ptp_wrap_bapi_po_change=>tt_poitem,
          lt_return     type zif_ptp_wrap_bapi_po_change=>tt_return,
          ls_exheader   type zif_ptp_wrap_bapi_po_change=>ty_poheader,
          ls_expoheader type zif_ptp_wrap_bapi_po_change=>ty_expoheader.

    ls_header-po_number = is_post-purchaseorder.
    lt_poitem = value #( ( po_item = is_post-purchaseorderitem  ) ).

    "Update purchase Order with Delivery Completed Indicator
    zcl_ptp_wrap_factory_po=>create_po_instance( )->change_po( exporting
                                                               is_header = ls_header
                                                               it_poitem = lt_poitem
                                                               importing
                                                               es_exheader = ls_exheader
                                                               es_expoheader = ls_expoheader
                                                               et_returns    =  lt_return  ).


  endmethod.


  method validations.

    "Get Fixed values from parameter table from the RicefID
    select * from z_i_ca_parameter                        "#EC CI_SUBRC
                   where ricefid = @zcl_atg_ptp_constants=>gc_ptp_e0023
                   into table @me->gt_param.

    data(lv_301)          = value #( me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_bwart301 ]-propertyval1 optional ). "#EC CI_CONV_OK
    data(lv_101)          = value #( me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_bwart101 ]-propertyval1 optional ). "#EC CI_CONV_OK
    data(lv_reasoncode)   = value #( me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_reasoncode ]-propertyval1 optional ). "#EC CI_CONV_OK
    data(lv_lgort101)     = value #( me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_receive_sl ]-propertyval1 optional ). "#EC CI_CONV_OK
    data(lv_lgort301)     = value #( me->gt_param[ propname1 = zcl_atg_ptp_constants=>gc_supply_sl ]-propertyval1 optional ). "#EC CI_CONV_OK

    select single a~supplier as suppl_plant,
                  b~plant as recv_plant,
                  c~storagelocation as suppl_loc,
                  d~storagelocation as recv_loc
         from i_deliverydocument  as a
         left outer join i_deliverydocumentitem as b
         on b~deliverydocument = a~deliverydocument
         and b~purchaseorder = @iv_purchaseorder
         and b~purchaseorderitem = @iv_purchaseorderitem
         left outer join i_storagelocation as c
         on c~plant = a~supplier
         and c~storagelocation = @lv_lgort301
         left outer join i_storagelocation as d
         on d~plant = b~plant
         and d~storagelocation = @lv_lgort101
         where a~deliverydocument = @iv_deliverydocument
         into @data(ls_check_loc).

    if ls_check_loc is not initial.
      if ls_check_loc-recv_loc is initial.
        ev_flag = abap_true.
        message e004(zatg_ptp) with  lv_lgort101  ls_check_loc-recv_plant
                           into data(lv_msgtxt).
      endif.

      if ls_check_loc-suppl_loc is initial.
        ev_flag = abap_true.
        message e003(zatg_ptp) with  lv_lgort301  ls_check_loc-suppl_plant
                          into data(lv_msgtxt1).
      endif.

    else.
      message e005(zatg_ptp) into data(lv_msgtxt2).
    endif.

    "Get Reason code text
    select single a~goodsmovementreasonname as reason101,
           b~goodsmovementreasonname as reason301
           from i_goodsmovementreasoncodetext as a
           left outer join i_goodsmovementreasoncodetext as b
           on b~language = 'E'
           and b~goodsmovementtype = @lv_301
           and b~goodsmovementreasoncode = @lv_reasoncode
           where a~language = 'E'
           and a~goodsmovementtype = @lv_101
           and a~goodsmovementreasoncode = @lv_reasoncode
           into @data(ls_reasoncode).

    if ls_reasoncode-reason101 is initial.
      ev_flag = abap_true.
      message e006(zatg_ptp) with  lv_101  lv_reasoncode
                        into data(lv_msgtxt3).
    endif.
    if ls_reasoncode-reason301 is initial.
      ev_flag = abap_true.
      message e006(zatg_ptp) with  lv_301  lv_reasoncode
                        into data(lv_msgtxt4).
    endif.

  endmethod.
endclass.
