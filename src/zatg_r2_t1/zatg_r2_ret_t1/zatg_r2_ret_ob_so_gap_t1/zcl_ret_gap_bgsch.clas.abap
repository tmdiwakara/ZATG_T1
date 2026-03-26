CLASS zcl_ret_gap_bgsch DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.
  PROTECTED SECTION.
  PRIVATE SECTION.
  METHODS: execute_job_logic.
ENDCLASS.



CLASS ZCL_RET_GAP_BGSCH IMPLEMENTATION.


 METHOD if_apj_rt_exec_object~execute.
*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : RTL-OB-I0033                                                    *&
*& Program Name     : -                                                               *&
*& Author           : Sandeep-Rizing(TM6702)                                          *&
*& Func owner       : Pavan Pola -Rizing                                              *&
*& Date             : 17/09/2025                                                      *&
*& Description      : Application Job Business logic class for                        *&
*&                    sending SOD, SD, Sales, Inventory, Loc & Div to GAP B2B         *&
*&------------------------------------------------------------------------------------*&

    DATA: lo_country TYPE RANGE OF land1,
          ls_country LIKE LINE OF lo_country.

    DATA(lt_param) = it_parameters.

    LOOP AT lt_param INTO DATA(ls_param).
      CASE  ls_param-selname.
        WHEN 'P_CTRY'.
          ls_country-sign   = ls_param-sign.
          ls_country-option = ls_param-option.
          ls_country-low    = ls_param-low. "#EC CI_CONV_OK
          APPEND ls_country TO lo_country.
          clear ls_country.
      ENDCASE.
    ENDLOOP.

    "delete duplicate entries
    SORT lo_country by low.
    DELETE ADJACENT DUPLICATES FROM lo_country COMPARING ALL FIELDS.

    SELECT Plant as Plant, Material as Material, BillingDocument as BillingDocument,
           BillingItem as BillingItem, BillingDate as BillingDate, SoldToParty as SoldToParty,
           Country as Country, UnrestrictedStock as UnrestrictedStock, Currency as Currency,
           InvoicedQty as InvoicedQty, subtotal1 as subtotal1, MovingPrice as MovingPrice,
           TransitStock as TransitStock
           FROM z_r_ret_ob_so_gap
          WHERE Country IN @lo_country INTO TABLE @DATA(lt_so_gap).    "#EC CI_DB_OPERATION_OK

    IF sy-subrc = 0.
     DATA lo_so_gap TYPE REF TO zcl_ret_ob_so_gap.
      lo_so_gap = NEW zcl_ret_ob_so_gap( ).
      CALL METHOD lo_so_gap->send_sod_gap( EXPORTING it_so_gap = lt_so_gap ).
    ENDIF.
ENDMETHOD.


 METHOD if_apj_dt_exec_object~get_parameters.
*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : RTL-OB-I0033                                                    *&
*& Program Name     : -                                                               *&
*& Author           : Sandeep-Rizing(TM6702)                                          *&
*& Func owner       : Pavan Pola -Rizing                                              *&
*& Date             : 17/09/2025                                                      *&
*& Description      : Application Job Business logic class for                        *&
*&                    sending SOD, SD, Sales, Inventory, Loc & Div to GAP B2B         *&
*&------------------------------------------------------------------------------------*&
   et_parameter_def = VALUE #( ( selname        = 'P_CTRY'
                                 kind           = if_apj_dt_exec_object=>parameter
                                 mandatory_ind  = abap_false
                                 datatype       = 'C'
                                 length         = 3
                                 decimals       = 0
                                 component_type = 'LAND1'
                                 section_text   = 'Country'  ##NO_TEXT
                                 param_text     = 'Country'  ##NO_TEXT
                                 lowercase_ind  = abap_false
                                 hidden_ind     = abap_false
                                changeable_ind  = abap_true ) ).

 ENDMETHOD.


METHOD execute_job_logic.

ENDMETHOD.
ENDCLASS.
