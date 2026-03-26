CLASS zcl_ptp_apj_bslo_po_edi_output  DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ptp_apj_bslo_po_edi_output IMPLEMENTATION.

  METHOD if_apj_dt_exec_object~get_parameters.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : PTP-OB-I0022                                                    *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Arun Kumar-Rizing                                               *&
*& Date             : 25/04/2025                                                      *&
*& Description      : Application Job Business logic class for                        *&
*&                    send PO data to EDI vendors                                     *&
*&------------------------------------------------------------------------------------*&

    " Design/Create application job selection screen paramaters. Return the supported selection parameters here.
    " When creating selection parameteres use parameter name length maximum as 8
    et_parameter_def = VALUE #(
      ( selname = 'P_IDOCTY' kind = if_apj_dt_exec_object=>parameter datatype       = 'C'         length = 30     param_text = 'IDoc Type'                lowercase_ind = abap_true changeable_ind = abap_true )
      ( selname = 'P_MSGTY'  kind = if_apj_dt_exec_object=>parameter datatype       = 'C'         length = 30     param_text = 'Message Type'             lowercase_ind = abap_true changeable_ind = abap_true )
      ( selname = 'P_UPDDTE' kind = if_apj_dt_exec_object=>select_option datatype   = 'DATS'      length = 8      param_text = 'Last Changed On'          lowercase_ind = abap_true changeable_ind = abap_true )
      ( selname = 'P_IDONO'  kind = if_apj_dt_exec_object=>parameter datatype       = 'INT4'      length = 10     param_text = 'Maximum Number of IDocs'  lowercase_ind = abap_true changeable_ind = abap_true )
    ).

    " Return the default parameters values here
    et_parameter_val = VALUE #(
        ( selname = 'P_IDOCTY'  kind = if_apj_dt_exec_object=>parameter sign = 'I' option = 'EQ' low = 'FSHORD03' )
        ( selname = 'P_MSGTY'   kind = if_apj_dt_exec_object=>parameter sign = 'I' option = 'EQ' low = 'ORDERS' )
        ( selname = 'P_IDONO'   kind = if_apj_dt_exec_object=>parameter sign = 'I' option = 'EQ' low = '2000' )
    ).

  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : PTP-OB-I0022                                                    *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Arun Kumar-Rizing                                               *&
*& Date             : 25/04/2025                                                      *&
*& Description      : Application Job Business logic class for                        *&
*&                    send PO data to EDI vendors                                     *&
*&------------------------------------------------------------------------------------*&

*Pass selection screen values to class ZCL_PTP_PO_EDI_IDOC_PROCESS to execute program RSEOUT00

    DATA(lo_sch) = NEW zcl_ptp_po_edi_idoc_process( ).
    lo_sch->call_rseout00( it_sel_data = it_parameters  ).

  ENDMETHOD.
ENDCLASS.
