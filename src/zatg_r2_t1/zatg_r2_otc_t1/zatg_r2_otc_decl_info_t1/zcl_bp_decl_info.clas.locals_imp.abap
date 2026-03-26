CLASS lcl_decinfo DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR decinfo RESULT result.

    METHODS sendemail FOR MODIFY
      IMPORTING keys FOR ACTION decinfo~sendemail.
    METHODS schedulejob FOR MODIFY
      IMPORTING keys FOR ACTION decinfo~schedulejob.

ENDCLASS.

CLASS lcl_decinfo IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD sendemail.
    DATA: lo_decl_email_obj TYPE REF TO zcl_otc_declaration_email,
          ls_declarat_info  TYPE zotcdeclarainfo_s,
          lt_declarat_info  TYPE zotcdeclarainfo_t.

    READ ENTITIES OF z_r_otc_decl_info IN LOCAL MODE
    ENTITY decinfo
    FIELDS ( carrier invopiceno awbnumber declarationnum declarationdate declarationstatus remarks ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result).

    lt_declarat_info = CORRESPONDING #( lt_result ).

    CREATE OBJECT lo_decl_email_obj.

    " Call excel attachment sending part with declaration Info
    lo_decl_email_obj->process_declaration_excel(
      it_declarat_info = lt_declarat_info
      iv_isbg          = ''
    ).


  ENDMETHOD.

  METHOD schedulejob.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_otc_decl_info DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_otc_decl_info IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
