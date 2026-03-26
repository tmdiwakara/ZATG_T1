CLASS lhc_z_r_otc_mngdeclmail DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_otc_mngdeclmail RESULT result.
*    METHODS mydefaultactionforcreate FOR MODIFY
*      IMPORTING keys FOR ACTION z_r_otc_mngdeclmail~mydefaultactionforcreate.

ENDCLASS.

CLASS lhc_z_r_otc_mngdeclmail IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

*  METHOD MyDefaultActionForCreate.
*
*    DATA:lt_active_create TYPE TABLE FOR CREATE Z_R_OTC_MNGDECLMAIL,
*         ls_active_create TYPE STRUCTURE FOR CREATE Z_R_OTC_MNGDECLMAIL.
*
*  LOOP AT keys INTO DATA(key).
*      " Set default data for Employee
*       ls_active_create = VALUE #(
*        %cid = key-%cid
*        %data-Active = 'X'
*        %control = VALUE #( Active = if_abap_behv=>mk-on )
*       ).
*      APPEND  ls_active_create TO lt_active_create.
*  ENDLOOP.
*
*  "Create new instance of Employee
*    MODIFY ENTITIES OF Z_R_OTC_MNGDECLMAIL  IN LOCAL MODE
*    ENTITY MaintDecEMail
*    CREATE FROM lt_active_create
*     MAPPED DATA(mapped_create).
*
*    mapped-maintdecemail = mapped_create-maintdecemail.
*
*  ENDMETHOD.

ENDCLASS.
