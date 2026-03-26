class ZCL_OTC_CHECK_ITEM definition
  public
  final
  create public .

public section.

  class-methods GET_INSTANCE
    returning
      value(RO_INSTANCE) type ref to ZCL_OTC_CHECK_ITEM .
  methods COMPARE_ITEM_BU_SAVE
    importing
      !IT_SALESDOCUMENTITEMS type TDT_BD_SLS_ITEM
    changing
      !CT_MESSAGES type TDT_BD_SLS_MESSAGE .
  PROTECTED SECTION.

private section.

  class-data GR_INSTANCE type ref to ZCL_OTC_CHECK_ITEM .
  class-data GV_FIRST_ITEM_BU type Z_I_SETLEAF-SETID .
  constants GC_ERROR type SD_MESSAGE_TYPE value 'E' ##NO_TEXT.
  constants GC_CREATE type SD_DOCUMENT_PROCESSING_MODE value 'CREATE' ##NO_TEXT.
  constants GC_CHANGE type SD_DOCUMENT_PROCESSING_MODE value 'CHANGE' ##NO_TEXT.
  constants GC_FIRST_ITEM type POSNR value '000010' ##NO_TEXT.
ENDCLASS.



CLASS ZCL_OTC_CHECK_ITEM IMPLEMENTATION.


  METHOD get_instance.
    IF gr_instance IS NOT BOUND.
      gr_instance =  NEW zcl_otc_check_item( ).
    ENDIF.
    ro_instance = gr_instance.

  ENDMETHOD.


  METHOD compare_item_bu_save.

*------------------------------------------------------------------------
* Spec ID          : ENH-E00007
* Author           : AsiriM - Rizing
* Func owner       : Sahan N
* Date             : 30-04-2025
* TR Number        : DS4K901235
* Description      : Check exist of different BU

*------------------------------------------------------------------------
    TYPES: BEGIN OF lty_setvalmin,
             profitcenter TYPE setvalmin,
           END OF lty_setvalmin.


    DATA: lt_soitem_profitcenters TYPE STANDARD TABLE OF lty_setvalmin,
          ls_target               TYPE lty_setvalmin.

    IF lines( it_salesdocumentitems ) > 1.
*copy so item profit centers to caompaitable table FOR ALL ENTRIES
      LOOP AT it_salesdocumentitems INTO DATA(ls_source).
        ls_target-profitcenter = CONV setvalmin( ls_source-profitcenter ).
        IF ls_target-profitcenter IS NOT INITIAL.
          APPEND ls_target TO lt_soitem_profitcenters.
        ENDIF.
      ENDLOOP.

      IF lt_soitem_profitcenters IS NOT INITIAL.
* check setleaf for related BUs
        SELECT FROM z_i_setleaf AS setleaf FIELDS DISTINCT setleaf~setid , setleaf~setrangefromvalue
             FOR ALL ENTRIES IN @lt_soitem_profitcenters
             WHERE setleaf~setrangefromvalue  =  @lt_soitem_profitcenters-profitcenter
             INTO TABLE @DATA(lt_bu).

*There should by only one BU for Quotation
        IF lines( lt_bu ) > 1.
          APPEND VALUE #(
          messagetype = gc_error
          messagetext =  TEXT-001  " 'Products/Services with different BUs cannot be added to the same quotation.'
           )           TO ct_messages.
        ENDIF.
      ENDIF.
    ENDIF.





  ENDMETHOD.
ENDCLASS.
