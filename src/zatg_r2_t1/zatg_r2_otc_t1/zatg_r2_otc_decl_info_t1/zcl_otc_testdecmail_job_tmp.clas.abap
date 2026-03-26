*&---------------------------------------------------------------------*
*& Enhancement zcl_otc_testdecmail_job_tmp                             *
*&---------------------------------------------------------------------*
*& Title        :  Declaration info from S4H to LMD
*& Item Ref     :  ATG-OTC-I0009-Declaration info from S4H to LMD
*& Date         :  07/17/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
CLASS zcl_otc_testdecmail_job_tmp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    TYPES : gtt_templ_val TYPE if_apj_rt_exec_object=>tt_templ_val.
    DATA : gt_sel_data TYPE gtt_templ_val.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_OTC_TESTDECMAIL_JOB_TMP IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
*&---------------------------------------------------------------------*
*& Method if_oo_adt_classrun~main      .                               *
*&---------------------------------------------------------------------*
*& Title        :  Test Class created for debuging purposes only
*& Item Ref     :  ATG-OTC-I0009-Declaration info from S4H to LMD
*& Date         :  07/17/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
    DATA : lo_obj1 TYPE REF TO if_apj_rt_exec_object.

    DATA : ls_data LIKE LINE OF gt_sel_data.
*    ls_data-selname = 'P_COMP'.
*    ls_data-sign = 'I'.
*    ls_data-option = 'EQ'.
*    ls_data-low = '3000'.
*    APPEND ls_data TO gt_sel_data.
*
**    ls_data-selname = 'P_COMP'.
**    ls_data-sign = 'I'.
**    ls_data-option = 'EQ'.
**    ls_data-low = '1050'.
**    APPEND ls_data TO gt_sel_data.

    ls_data-selname = 'P_DATE'.
    ls_data-sign = 'I'.
    ls_data-option = 'EQ'.
    ls_data-low = '20251012'.
    APPEND ls_data TO gt_sel_data.


*    lo_obj1 = NEW zcl_otc_apj_declaration_info( ).
*    lo_obj1->execute( it_parameters = gt_sel_data  ).

  ENDMETHOD.
ENDCLASS.
