CLASS zcl_refx_apj_cust_noted_item DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

    TYPES:
      BEGIN OF gty_params,
        bukrs  TYPE bukrs,
        kunnr  TYPE kunnr,
        duedat TYPE datum,
        chq    TYPE dzuonr,
      END OF gty_params .

    CLASS-METHODS execute_job
      IMPORTING
        VALUE(is_params)  TYPE gty_params
      EXPORTING
        VALUE(ev_result)  TYPE zchar200
        VALUE(et_message) TYPE zrefxmessagelog_t .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_refx_apj_cust_noted_item IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.

    et_parameter_def = VALUE #(
      ( selname       = 'P_BUKRS'
        kind          = if_apj_dt_exec_object=>parameter
        mandatory_ind = abap_true
        datatype      = 'C'
        length        = 4
        decimals      = 0
        component_type = 'BUKRS'
        section_text  = 'Company Code'
        param_text    = 'CompanyCode'
        lowercase_ind = abap_false
        hidden_ind    = abap_false
        changeable_ind = abap_true
      )

      ( selname       = 'P_KUNNR'
        kind          = if_apj_dt_exec_object=>parameter
        mandatory_ind = abap_true
        datatype      = 'C'
        length        = 10
        decimals      = 0
        component_type = 'KUNNR'
        section_text  = 'Customer'
        param_text    = 'Customer'
        lowercase_ind = abap_false
        hidden_ind    = abap_false
        changeable_ind = abap_true
      )

      ( selname       = 'P_DUEDAT'
        kind          = if_apj_dt_exec_object=>parameter
        mandatory_ind = abap_true
        datatype      = 'DATS'
        length        = 8
        decimals      = 0
        component_type = ''
        section_text  = 'Due Date'
        param_text    = 'Due Date'
        lowercase_ind = abap_false
        hidden_ind    = abap_false
        changeable_ind = abap_true
      )

      ( selname       = 'P_CHQ'
        kind          = if_apj_dt_exec_object=>parameter
        mandatory_ind = abap_false
        datatype      = 'C'
        length        = 18
        decimals      = 0
        component_type = 'DZUONR'
        section_text  = 'Cheque Number'
        param_text    = 'Cheque Number'
        lowercase_ind = abap_true
        hidden_ind    = abap_false
        changeable_ind = abap_true
      )

    ).


    et_parameter_val = VALUE #(
        (   selname = 'P_BUKRS'
            kind    = if_apj_dt_exec_object=>parameter
            sign    = 'I'
            option  = 'EQ'
            low     = space
        )
        (   selname = 'P_KUNNR'
            kind    = if_apj_dt_exec_object=>parameter
            sign    = 'I'
            option  = 'EQ'
            low     = space
        )
        (   selname = 'P_DUEDAT'
            kind    = if_apj_dt_exec_object=>parameter
            sign    = 'I'
            option  = 'EQ'
            low     = space
        )
        (   selname = 'P_CHQ'
            kind    = if_apj_dt_exec_object=>parameter
            sign    = 'I'
            option  = 'EQ'
            low     = space
        )
    ).

  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
*&---------------------------------------------------------------------*
*& Method IF_APJ_RT_EXEC_OBJECT~EXECUTE                                *
*&---------------------------------------------------------------------*
*& Title        : This method is used to get the Parameters entered in
*                 Application Job and convert & post the
*                 accounting document for Noted Items.
*& Item Ref     : RE_REFX-E0012
*& Date         : 07/04/2025(MM/DD/YYYY)
*& Author       : Zuber Khan/TM6533
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*

    DATA: ls_params  TYPE gty_params,
          lv_result  TYPE zchar200,
          lt_message TYPE zrefxmessagelog_t,
          lv_msg     TYPE zchar200.


    TRY.
        " Map job parameters to our structure
        LOOP AT it_parameters INTO DATA(ls_param).
          CASE ls_param-selname.
            WHEN 'P_BUKRS'.
              ls_params-bukrs = ls_param-low.
            WHEN 'P_KUNNR'.
              ls_params-kunnr = ls_param-low.
              ls_params-kunnr = |{ ls_params-kunnr ALPHA = IN }|.
            WHEN 'P_DUEDAT'.
              ls_params-duedat = ls_param-low.
            WHEN 'P_CHQ'.
              ls_params-chq = ls_param-low.
            WHEN OTHERS.
          ENDCASE.
        ENDLOOP.

        " Execute the job logic
        IF NOT ls_param IS INITIAL.

          DATA(l_log) = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAJO_REFX_NOTED_ITEM'
                                                                                     subobject = 'ZAJO_REFX_SUBOBJ' ) ).

          "Add a free text to the log
          DATA(l_free_text) = cl_bali_free_text_setter=>create( severity = if_bali_constants=>c_severity_information
                                                                text = 'Job Started' ).

          l_log->add_item( item = l_free_text ).

          "Execute Actual Job Logic
          CLEAR lv_result.
          execute_job(
            EXPORTING
              is_params = ls_params
            IMPORTING
              ev_result = lv_result
              et_message = lt_message ).

          IF NOT lt_message IS INITIAL.
            LOOP AT lt_message INTO DATA(ls_msg).
              lv_msg = ls_msg-message.
              "Add Job Result as Text to the log
              CLEAR l_free_text.
              l_free_text = cl_bali_free_text_setter=>create( severity = ls_msg-msg_type
                                                              text     = lv_msg ).

              l_log->add_item( item = l_free_text ).
              CLEAR: lv_msg, ls_msg.
            ENDLOOP.
          ELSE.
            "Add Error as Text to the log
            CLEAR l_free_text.
            l_free_text = cl_bali_free_text_setter=>create( severity = if_bali_constants=>c_severity_error
                                                            text     = 'Error in posting Document' ).

            l_log->add_item( item = l_free_text ).
          ENDIF.




          "Add Job Finised Text to the log
          CLEAR l_free_text.
          l_free_text = cl_bali_free_text_setter=>create( severity = if_bali_constants=>c_severity_information
                                                          text     = 'Job Finished' ).

          l_log->add_item( item = l_free_text ).

        ENDIF.

        "Save the log into the database
        cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
        COMMIT WORK AND WAIT.

        " errors
      CATCH cx_root INTO DATA(lx_error).
        " Framework logs the exception message in the job log
        DATA(lv_message) = lx_error->get_text( ).
        RAISE EXCEPTION TYPE cx_sy_no_handler
          EXPORTING
            previous  = lx_error
            classname = 'ZCL_REFX_APJ_CUST_NOTED_ITEM'.
    ENDTRY.

  ENDMETHOD.


  METHOD execute_job.
*&---------------------------------------------------------------------*
*& Method EXECUTE_JOB                                                  *
*&---------------------------------------------------------------------*
*& Title        : This method is used to get the Customer Noted Items
*                 data from Application Job and convert & post the
*                 accounting document for Noted Items.
*& Item Ref     : RE_REFX-E0012
*& Date         : 07/04/2025(MM/DD/YYYY)
*& Author       : Zuber Khan/TM6533
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*

    CONSTANTS: lc_f TYPE umskz VALUE 'F'.

    DATA: lt_intab TYPE zrefxcustnoteditem_tt.

    CLEAR ev_result.

    IF is_params-duedat IS INITIAL.
      is_params-duedat = cl_abap_context_info=>get_system_date( ). " sy-datum.
    ENDIF.

    IF NOT is_params IS INITIAL.
      DATA(lo_obj) = NEW zcl_refx_customer_noted_items( ).

      SELECT * FROM z_i_refx_noted_item
        WHERE companycode    EQ @is_params-bukrs
          AND accountnumber  EQ @is_params-kunnr
          AND duedate        EQ @is_params-duedat
          AND splglindicator EQ @lc_f
        INTO TABLE @DATA(lt_data).
      IF sy-subrc EQ 0 .

        IF NOT is_params-chq IS INITIAL.
          DELETE lt_data WHERE assignment NE is_params-chq.
        ENDIF.

        lt_intab = VALUE #( FOR ls_data IN lt_data ( CORRESPONDING #( ls_data ) ) ).

        IF lo_obj IS BOUND AND NOT lt_intab IS INITIAL.

          CALL METHOD lo_obj->post_noted_items
            EXPORTING
              lt_intab   = lt_intab
            IMPORTING
              es_message = ev_result
              et_message = et_message.

        ELSE.
          ev_result = TEXT-001.

        ENDIF.

      ELSE.
        ev_result = TEXT-001.

      ENDIF.

    ENDIF.


  ENDMETHOD.
ENDCLASS.
