*&---------------------------------------------------------------------------*
*& Interface -     OTC-OB-I0004                                 *
*&---------------------------------------------------------------------------*
*& Title        :  Class to calculate COD Amount for out bound delivery      *
*& Item Ref     :  OTC-OB-I0004                                              *
*& Date         :  11/11/2025                                                *
*& Author       :  Deepthi G/TM6701                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&24/07/2025    Deepthi G    DS4K901106           Initial Development        *
*&---------------------------------------------------------------------------*
CLASS zcl_otc_so_get_cod_amount DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_OTC_SO_GET_COD_AMOUNT IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA : lt_data       TYPE STANDARD TABLE OF z_c_otc_outbdelivery WITH DEFAULT KEY,
           lv_create_amt TYPE zamount,
           lv_cancel_amt TYPE zamount,
           lv_paymenterm TYPE char60.

    MOVE-CORRESPONDING it_original_data TO lt_data.

    DATA(lt_tmp_data) = lt_data.
    SORT lt_tmp_data BY salesdocument.
    DELETE ADJACENT DUPLICATES FROM lt_tmp_data COMPARING salesdocument.
    IF lt_tmp_data IS NOT INITIAL.
      SELECT salesorder, transcntype, paymenttype,
        amount, currencycode
        FROM z_i_otc_ordpaymnt
        FOR ALL ENTRIES IN @lt_tmp_data
        WHERE salesorder = @lt_tmp_data-salesdocument
        INTO TABLE @DATA(lt_ordpaymnt).
    ENDIF.

    LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<lf_data>).
      CLEAR: lv_create_amt,
             lv_cancel_amt.
      LOOP AT lt_ordpaymnt ASSIGNING FIELD-SYMBOL(<lf_ordpaymnt>) WHERE salesorder = <lf_data>-salesdocument
                                                                   AND ( paymenttype = zcl_atg_otc_constants=>gc_otc_ob_i0004_cashod     "CASHOD
                                                                         OR paymenttype = zcl_atg_otc_constants=>gc_otc_ob_i0004_cod ).  "COD
        IF <lf_ordpaymnt>-transcntype = zcl_atg_otc_constants=>gc_otc_ob_i0004_create.       "'CREATE'.
          lv_create_amt += <lf_ordpaymnt>-amount.
           CONCATENATE lv_paymenterm <lf_ordpaymnt>-PaymentType INTO lv_paymenterm SEPARATED BY ','.
        ELSEIF <lf_ordpaymnt>-transcntype = zcl_atg_otc_constants=>gc_otc_ob_i0004_cancel.   "'CANCEL'.
          lv_cancel_amt += <lf_ordpaymnt>-amount.
        ENDIF.
        DATA(lv_currcode) = <lf_ordpaymnt>-currencycode.
      ENDLOOP.
      <lf_data>-codamount1 =  lv_create_amt - lv_cancel_amt.
      <lf_data>-codcurrency1 = lv_currcode.
      <lf_data>-Paymenterm1 = lv_paymenterm.
    ENDLOOP.
    MOVE-CORRESPONDING lt_data TO ct_calculated_data.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
  ENDMETHOD.
ENDCLASS.
