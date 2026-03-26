CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_OTC_RETURNPICKUP'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'ReturnPickup' table = 'ZOTCRETURNPICKUP' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_R_OTC_RETURNPICKUP_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ReturnPickupAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ReturnPickupAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ReturnPickupAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_R_OTC_RETURNPICKUP_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_OTC_RETURNPICKUP_S IN LOCAL MODE
    ENTITY ReturnPickupAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_ReturnPickup = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_OTC_RETURNPICKUP_S IN LOCAL MODE
      ENTITY ReturnPickupAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_OTC_RETURNPICKUP_S IN LOCAL MODE
      ENTITY ReturnPickupAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_RETURNPICKUP' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_OTC_RETURNPICKUP_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_OTC_RETURNPICKUP_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-ReturnPickupAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_OTC_RETURNPICKUP'
                                                                                                        maintenance_object = 'Z_BCM_OTC_RETURNPICKUP' ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_OTC_RETURNPICKUP DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR ReturnPickup~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR ReturnPickup
        RESULT result,
      COPYRETURNPICKUP FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ReturnPickup~CopyReturnPickup,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ReturnPickup
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ReturnPickup
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_OTC_RETURNPICKUP IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_OTC_RETURNPICKUP_S.
    SELECT SINGLE TransportRequestID
      FROM ZOTCRETURNPI_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZOTCRETURNPICKUP'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-ReturnPickup ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYRETURNPICKUP.
    DATA new_ReturnPickup TYPE TABLE FOR CREATE Z_R_OTC_RETURNPICKUP_S\_ReturnPickup.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-ReturnPickup = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_OTC_RETURNPICKUP_S IN LOCAL MODE
      ENTITY ReturnPickup
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_ReturnPickup)
      FAILED DATA(read_failed).

    LOOP AT ref_ReturnPickup ASSIGNING FIELD-SYMBOL(<ref_ReturnPickup>).
      DATA(key) = keys[ KEY draft %TKY = <ref_ReturnPickup>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_ReturnPickup>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_ReturnPickup>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_ReturnPickup> EXCEPT

            CreatedAt
            CreatedBy
            Deliverytype
            LastChangedAt
            LastChangedBy
            SingletonID
        ) ) )
      ) TO new_ReturnPickup ASSIGNING FIELD-SYMBOL(<new_ReturnPickup>).
      <new_ReturnPickup>-%TARGET[ 1 ]-Deliverytype = to_upper( key-%PARAM-Deliverytype ).
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_OTC_RETURNPICKUP_S IN LOCAL MODE
      ENTITY ReturnPickupAll CREATE BY \_ReturnPickup
      FIELDS (
               Deliverytype
               Merchantcode
               Cbjnumber
               Pickupindicator
               Senttofe
             ) WITH new_ReturnPickup
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-ReturnPickup = mapped_create-ReturnPickup.
    INSERT LINES OF read_failed-ReturnPickup INTO TABLE failed-ReturnPickup.

    IF failed-ReturnPickup IS INITIAL.
      reported-ReturnPickup = VALUE #( FOR created IN mapped-ReturnPickup (
                                                 %CID = created-%CID
                                                 %ACTION-CopyReturnPickup = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-ReturnPickupAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-ReturnPickupAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_RETURNPICKUP' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyReturnPickup = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyReturnPickup = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
