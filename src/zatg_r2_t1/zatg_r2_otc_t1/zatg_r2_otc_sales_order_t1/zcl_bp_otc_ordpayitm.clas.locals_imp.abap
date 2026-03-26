CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_OTC_ORDPAYITM'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'OrderPaymentItemDet' table = 'ZOTC_ORDPAYITM' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_R_OTC_ORDPAYITM_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR OrderPaymentItemAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION OrderPaymentItemAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR OrderPaymentItemAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_R_OTC_ORDPAYITM_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_OTC_ORDPAYITM_S IN LOCAL MODE
    ENTITY OrderPaymentItemAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_OrderPaymentItemDet = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_OTC_ORDPAYITM_S IN LOCAL MODE
      ENTITY OrderPaymentItemAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_OTC_ORDPAYITM_S IN LOCAL MODE
      ENTITY OrderPaymentItemAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_ORDPAYITM' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_OTC_ORDPAYITM_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_OTC_ORDPAYITM_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-OrderPaymentItemAll INDEX 1 INTO DATA(all).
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
CLASS LHC_Z_I_OTC_ORDPAYITM DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR OrderPaymentItemDet~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR OrderPaymentItemDet
        RESULT result,
      COPYORDERPAYMENTITEMDET FOR MODIFY
        IMPORTING
          KEYS FOR ACTION OrderPaymentItemDet~CopyOrderPaymentItemDet,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR OrderPaymentItemDet
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR OrderPaymentItemDet
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_OTC_ORDPAYITM IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_OTC_ORDPAYITM_S.
    SELECT SINGLE TransportRequestID
      FROM ZOTC_ORDPAYI_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZOTC_ORDPAYITM'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-OrderPaymentItemDet ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYORDERPAYMENTITEMDET.
    DATA new_OrderPaymentItemDet TYPE TABLE FOR CREATE Z_R_OTC_ORDPAYITM_S\_OrderPaymentItemDet.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-OrderPaymentItemDet = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_OTC_ORDPAYITM_S IN LOCAL MODE
      ENTITY OrderPaymentItemDet
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_OrderPaymentItemDet)
      FAILED DATA(read_failed).

    LOOP AT ref_OrderPaymentItemDet ASSIGNING FIELD-SYMBOL(<ref_OrderPaymentItemDet>).
      DATA(key) = keys[ KEY draft %TKY = <ref_OrderPaymentItemDet>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_OrderPaymentItemDet>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_OrderPaymentItemDet>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_OrderPaymentItemDet> EXCEPT
            Changedat
            Changedby
            Createdat
            Createdby
            OrderType
            PaymentSeq
            PaymentType
            SalesOrder
            SalesOrg
            SingletonID
            TranscnType
        ) ) )
      ) TO new_OrderPaymentItemDet ASSIGNING FIELD-SYMBOL(<new_OrderPaymentItemDet>).
      <new_OrderPaymentItemDet>-%TARGET[ 1 ]-SalesOrder = to_upper( key-%PARAM-SalesOrder ).
      <new_OrderPaymentItemDet>-%TARGET[ 1 ]-OrderType = to_upper( key-%PARAM-OrderType ).
      <new_OrderPaymentItemDet>-%TARGET[ 1 ]-SalesOrg = to_upper( key-%PARAM-SalesOrg ).
      <new_OrderPaymentItemDet>-%TARGET[ 1 ]-TranscnType = key-%PARAM-TranscnType.
      <new_OrderPaymentItemDet>-%TARGET[ 1 ]-PaymentSeq = key-%PARAM-PaymentSeq.
      <new_OrderPaymentItemDet>-%TARGET[ 1 ]-PaymentType = key-%PARAM-PaymentType.
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_OTC_ORDPAYITM_S IN LOCAL MODE
      ENTITY OrderPaymentItemAll CREATE BY \_OrderPaymentItemDet
      FIELDS (
               SalesOrder
               OrderType
               SalesOrg
               TranscnType
               PaymentSeq
               PaymentType
               TranscnFname
               TranscnFval
             ) WITH new_OrderPaymentItemDet
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-OrderPaymentItemDet = mapped_create-OrderPaymentItemDet.
    INSERT LINES OF read_failed-OrderPaymentItemDet INTO TABLE failed-OrderPaymentItemDet.

    IF failed-OrderPaymentItemDet IS INITIAL.
      reported-OrderPaymentItemDet = VALUE #( FOR created IN mapped-OrderPaymentItemDet (
                                                 %CID = created-%CID
                                                 %ACTION-CopyOrderPaymentItemDet = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-OrderPaymentItemAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-OrderPaymentItemAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_ORDPAYITM' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyOrderPaymentItemDet = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyOrderPaymentItemDet = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
