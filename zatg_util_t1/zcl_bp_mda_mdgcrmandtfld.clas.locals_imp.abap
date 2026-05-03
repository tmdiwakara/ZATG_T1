CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_MDA_MDGCRMANDTFLD'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'MdgCrMandatoryField' table = 'ZTMDA_CR_MFLD' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_MDA_MDGCRMANDTFLD_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR MdgCrMandatoryFiAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION MdgCrMandatoryFiAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR MdgCrMandatoryFiAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_MDA_MDGCRMANDTFLD_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_I_MDA_MdgCrMandtFld_S IN LOCAL MODE
    ENTITY MdgCrMandatoryFiAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_MdgCrMandatoryField = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_I_MDA_MdgCrMandtFld_S IN LOCAL MODE
      ENTITY MdgCrMandatoryFiAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_I_MDA_MdgCrMandtFld_S IN LOCAL MODE
      ENTITY MdgCrMandatoryFiAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_MDGCRMANDTFLD' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_I_MDA_MDGCRMANDTFLD_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_I_MDA_MDGCRMANDTFLD_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-MdgCrMandatoryFiAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_MDA_MDGCRMANDTFLD DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR MdgCrMandatoryField~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR MdgCrMandatoryField
        RESULT result,
      COPYMDGCRMANDATORYFIELD FOR MODIFY
        IMPORTING
          KEYS FOR ACTION MdgCrMandatoryField~CopyMdgCrMandatoryField,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR MdgCrMandatoryField
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR MdgCrMandatoryField
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_MDA_MDGCRMANDTFLD IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_I_MDA_MdgCrMandtFld_S.
    SELECT SINGLE TransportRequestID
      FROM ZTMDA_CR_MFL_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZTMDA_CR_MFLD'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-MdgCrMandatoryField ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYMDGCRMANDATORYFIELD.
    DATA new_MdgCrMandatoryField TYPE TABLE FOR CREATE Z_I_MDA_MdgCrMandtFld_S\_MdgCrMandatoryField.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-MdgCrMandatoryField = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_I_MDA_MdgCrMandtFld_S IN LOCAL MODE
      ENTITY MdgCrMandatoryField
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_MdgCrMandatoryField)
      FAILED DATA(read_failed).

    LOOP AT ref_MdgCrMandatoryField ASSIGNING FIELD-SYMBOL(<ref_MdgCrMandatoryField>).
      DATA(key) = keys[ KEY draft %TKY = <ref_MdgCrMandatoryField>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_MdgCrMandatoryField>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_MdgCrMandatoryField>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_MdgCrMandatoryField> EXCEPT
            Createdat
            Createdby
            Crtype
            Entity
            Field
            Lastchangedat
            Lastchangedby
            Locallastchangedat
            Model
            SingletonID
        ) ) )
      ) TO new_MdgCrMandatoryField ASSIGNING FIELD-SYMBOL(<new_MdgCrMandatoryField>).
      <new_MdgCrMandatoryField>-%TARGET[ 1 ]-Model = to_upper( key-%PARAM-Model ).
      <new_MdgCrMandatoryField>-%TARGET[ 1 ]-Crtype = to_upper( key-%PARAM-Crtype ).
      <new_MdgCrMandatoryField>-%TARGET[ 1 ]-Entity = to_upper( key-%PARAM-Entity ).
      <new_MdgCrMandatoryField>-%TARGET[ 1 ]-Field = to_upper( key-%PARAM-Field ).
    ENDLOOP.

    MODIFY ENTITIES OF Z_I_MDA_MdgCrMandtFld_S IN LOCAL MODE
      ENTITY MdgCrMandatoryFiAll CREATE BY \_MdgCrMandatoryField
      FIELDS (
               Model
               Crtype
               Entity
               Field
               FieldDesc
               Crstep
             ) WITH new_MdgCrMandatoryField
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-MdgCrMandatoryField = mapped_create-MdgCrMandatoryField.
    INSERT LINES OF read_failed-MdgCrMandatoryField INTO TABLE failed-MdgCrMandatoryField.

    IF failed-MdgCrMandatoryField IS INITIAL.
      reported-MdgCrMandatoryField = VALUE #( FOR created IN mapped-MdgCrMandatoryField (
                                                 %CID = created-%CID
                                                 %ACTION-CopyMdgCrMandatoryField = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-MdgCrMandatoryFiAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-MdgCrMandatoryFiAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_MDGCRMANDTFLD' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyMdgCrMandatoryField = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyMdgCrMandatoryField = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
