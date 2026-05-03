CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_OTC_DECLARATIONMAIL'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'DeclarationEmails' table = 'ZOTCDECLEMAIL' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LCL_Z_R_OTC_DECLARATIONMAIL_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR DeclarationEmailAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION DeclarationEmailAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR DeclarationEmailAll
        RESULT result.
ENDCLASS.

CLASS LCL_Z_R_OTC_DECLARATIONMAIL_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_OTC_DECLARATIONMAIL_S IN LOCAL MODE
    ENTITY DeclarationEmailAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_DeclarationEmails = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_OTC_DECLARATIONMAIL_S IN LOCAL MODE
      ENTITY DeclarationEmailAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_OTC_DECLARATIONMAIL_S IN LOCAL MODE
      ENTITY DeclarationEmailAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_DECLARATIONMAIL' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_OTC_DECLARATIONMAIL_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_OTC_DECLARATIONMAIL_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-DeclarationEmailAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_OTC_DECLARATIONMAIL'
                                                                                                        maintenance_object = 'Z_BCM_OTC_DECLARATIONMAIL' ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_OTC_DECLARATIONMAIL DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR DeclarationEmails~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR DeclarationEmails
        RESULT result,
      COPYDECLARATIONEMAILS FOR MODIFY
        IMPORTING
          KEYS FOR ACTION DeclarationEmails~CopyDeclarationEmails,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR DeclarationEmails
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR DeclarationEmails
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_OTC_DECLARATIONMAIL IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_OTC_DECLARATIONMAIL_S.
    SELECT SINGLE TransportRequestID
      FROM ZOTCDECLEMAI_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZOTCDECLEMAIL'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-DeclarationEmails ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYDECLARATIONEMAILS.
    DATA new_DeclarationEmails TYPE TABLE FOR CREATE Z_R_OTC_DECLARATIONMAIL_S\_DeclarationEmails.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-DeclarationEmails = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_OTC_DECLARATIONMAIL_S IN LOCAL MODE
      ENTITY DeclarationEmails
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_DeclarationEmails)
      FAILED DATA(read_failed).

    LOOP AT ref_DeclarationEmails ASSIGNING FIELD-SYMBOL(<ref_DeclarationEmails>).
      DATA(key) = keys[ KEY draft %TKY = <ref_DeclarationEmails>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_DeclarationEmails>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_DeclarationEmails>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_DeclarationEmails> EXCEPT

            Carrier
            CaName
            Email
            SingletonID
        ) ) )
      ) TO new_DeclarationEmails ASSIGNING FIELD-SYMBOL(<new_DeclarationEmails>).
      <new_DeclarationEmails>-%TARGET[ 1 ]-Carrier = to_upper( key-%PARAM-Carrier ).
*      <new_DeclarationEmails>-%TARGET[ 1 ]-CaName = to_upper( key-%PARAM-CaName ).
      <new_DeclarationEmails>-%TARGET[ 1 ]-Email = key-%PARAM-Email.
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_OTC_DECLARATIONMAIL_S IN LOCAL MODE
      ENTITY DeclarationEmailAll CREATE BY \_DeclarationEmails
      FIELDS (
               Carrier
               CaName
               Email
               CreatedBy
               CreatedAt
               LastChangedBy
               LastChangedAt
               Active
             ) WITH new_DeclarationEmails
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-DeclarationEmails = mapped_create-DeclarationEmails.
    INSERT LINES OF read_failed-DeclarationEmails INTO TABLE failed-DeclarationEmails.

    IF failed-DeclarationEmails IS INITIAL.
      reported-DeclarationEmails = VALUE #( FOR created IN mapped-DeclarationEmails (
                                                 %CID = created-%CID
                                                 %ACTION-CopyDeclarationEmails = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-DeclarationEmailAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-DeclarationEmailAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_DECLARATIONMAIL' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyDeclarationEmails = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyDeclarationEmails = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
