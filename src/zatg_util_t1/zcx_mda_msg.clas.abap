CLASS zcx_mda_msg DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_t100_message .
    INTERFACES if_t100_dyn_msg .
    INTERFACES if_abap_behv_message .

    TYPES: BEGIN OF gty_textid,
             msgid    TYPE symsgid,
             msgno    TYPE symsgno,
             severity TYPE if_abap_behv_message~t_severity,
           END OF gty_textid.

    CONSTANTS: gc_mdm_msgid TYPE symsgid VALUE 'ZATG_MDM'.

    CONSTANTS:
      BEGIN OF gc_dyn_msg,
        msgid    TYPE gty_textid-msgid VALUE gc_mdm_msgid,
        msgno    TYPE gty_textid-msgno VALUE '008',
        severity TYPE gty_textid-severity VALUE if_abap_behv_message=>severity-none,
      END OF gc_dyn_msg,

      BEGIN OF gc_missing_input_param,
        msgid    TYPE gty_textid-msgid VALUE gc_mdm_msgid,
        msgno    TYPE gty_textid-msgno VALUE '024',
        severity TYPE gty_textid-severity VALUE if_abap_behv_message=>severity-error,
      END OF gc_missing_input_param.

    METHODS constructor
      IMPORTING
        !is_textid   TYPE gty_textid
        !io_previous LIKE previous OPTIONAL
        !iv_severity LIKE if_abap_behv_message~m_severity OPTIONAL.

    METHODS get_message
      RETURNING
        VALUE(rs_return) TYPE bapiret2 .
    METHODS set_vars
      IMPORTING
        !iv_var1       TYPE scx_attrname
        !iv_var2       TYPE scx_attrname
        !iv_var3       TYPE scx_attrname
        !iv_var4       TYPE scx_attrname
      RETURNING
        VALUE(ro_self) TYPE REF TO zcx_mda_msg .
    METHODS set_severity
      IMPORTING
        !iv_severity   TYPE if_abap_behv_message~t_severity
      RETURNING
        VALUE(ro_self) TYPE REF TO zcx_mda_msg .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcx_mda_msg IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    CALL METHOD super->constructor
      EXPORTING
        previous = io_previous.
    CLEAR me->textid.
    IF is_textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = CORRESPONDING #( is_textid ) .
    ENDIF.

    IF iv_severity IS INITIAL.
      if_abap_behv_message~m_severity = is_textid-severity.
    ELSE.
      if_abap_behv_message~m_severity = iv_severity.
    ENDIF.

  ENDMETHOD.


  METHOD get_message.
    rs_return = VALUE #( id = if_t100_message~t100key-msgid number = if_t100_message~t100key-msgno type = if_abap_behv_message~m_severity message_v1  = if_t100_dyn_msg~msgv1 message_v2  = if_t100_dyn_msg~msgv2  message_v3  =
          if_t100_dyn_msg~msgv3 message_v4 = if_t100_dyn_msg~msgv4   ).

  ENDMETHOD.

  METHOD set_vars.
    if_t100_message~t100key-attr1 = COND #( WHEN iv_var1 IS NOT INITIAL THEN 'IF_T100_DYN_MSG~MSGV1' ).
    if_t100_message~t100key-attr2 = COND #( WHEN iv_var2 IS NOT INITIAL THEN 'IF_T100_DYN_MSG~MSGV2' ).
    if_t100_message~t100key-attr3 = COND #( WHEN iv_var3 IS NOT INITIAL THEN 'IF_T100_DYN_MSG~MSGV3' ).
    if_t100_message~t100key-attr4 = COND #( WHEN iv_var4 IS NOT INITIAL THEN 'IF_T100_DYN_MSG~MSGV4' ).

    if_t100_dyn_msg~msgv1 = iv_var1.
    if_t100_dyn_msg~msgv2 = iv_var2.
    if_t100_dyn_msg~msgv3 = iv_var3.
    if_t100_dyn_msg~msgv4 = iv_var4.

    ro_self = me.
  ENDMETHOD.

  METHOD set_severity.
    if_abap_behv_message~m_severity = iv_severity.
    ro_self = me.
  ENDMETHOD.

ENDCLASS.
