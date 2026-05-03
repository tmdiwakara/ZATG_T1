*&-------------------------------------------------------------------------------*
*& Enhancement: Proxy Utility.               *
*&-------------------------------------------------------------------------------*
*& Title        :  Proxy Utility Methods
*& Item Ref     :  ABAP Utility
*& Date         :  05-Feb-2025
*& Author       :  Thushara Samaradiwakara / TM6389
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer    Request #     Description                          *
*&-------------------------------------------------------------------------------*
*& 05-Feb-2025  TM6389        DS4K900586    DEV:ABAP-Utility Classses
*&-------------------------------------------------------------------------------*
CLASS zcl_ca_proxy_utility DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-METHODS request_for_read
      IMPORTING
        !is_srv_info    TYPE zca_proxyinfo_s
        !iv_object_key  TYPE data OPTIONAL
      EXPORTING
        !et_read_result TYPE STANDARD TABLE
        !ev_read_result TYPE data .
    CLASS-METHODS request_for_create
      IMPORTING
        !is_srv_info      TYPE zca_proxyinfo_s
        !iv_business_data TYPE data
      EXPORTING
        !ev_create_result TYPE data .
    CLASS-METHODS request_for_action
      IMPORTING
        !is_srv_info      TYPE zca_proxyinfo_s
        !iv_object_key    TYPE data OPTIONAL
        !iv_parameters    TYPE any OPTIONAL
      EXPORTING
        !ev_action_result TYPE data .
    CLASS-METHODS request_for_update
      IMPORTING
        !is_srv_info          TYPE zca_proxyinfo_s
        !iv_business_data     TYPE data
        !iv_object_key        TYPE data
        !it_provided_property TYPE /iwbep/if_cp_runtime_types=>ty_t_property_path OPTIONAL
        !iv_if_match_required TYPE abap_boolean DEFAULT 'X'
      EXPORTING
        !ev_update_result     TYPE data .
  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ca_proxy_utility IMPLEMENTATION.


  METHOD request_for_action.

    DATA: lv_proxy_client      TYPE REF TO /iwbep/if_cp_client_proxy,
          lo_client_proxy      TYPE REF TO /iwbep/if_cp_client_proxy,
          lo_action_response   TYPE REF TO /iwbep/if_cp_response_action,
          lo_entity_resource   TYPE REF TO /iwbep/if_cp_resource_entity,
          lo_action_resource   TYPE REF TO /iwbep/if_cp_resource_action,
          lo_action_request    TYPE REF TO /iwbep/if_cp_request_action,
          ro_function_resource TYPE REF TO /iwbep/if_cp_resource_function,
          lv_function_name     TYPE /iwbep/if_cp_runtime_types=>ty_operation_name,
          ro_resource          TYPE REF TO /iwbep/if_cp_resource_function,
          ro_function_request  TYPE REF TO /iwbep/if_cp_request_function,
          ro_response          TYPE REF TO /iwbep/if_cp_response_function.
    TRY.
        lv_proxy_client = zcl_ca_proxy_utility_t3=>get_proxy_client( EXPORTING   is_srv_info = is_srv_info ).

        "ODATA Version 4
        IF is_srv_info-odata_ver = 'V4'.
          lo_entity_resource = lv_proxy_client->create_resource_for_entity_set( is_srv_info-target_entity )->navigate_with_key( iv_object_key ).
          lo_action_resource = lo_entity_resource->bind_action( is_srv_info-action_name ).
          lo_action_request = lo_action_resource->create_request(  ).
          lo_action_response  = lo_action_request->execute(  ).

          CHECK lo_action_response->has_business_data(  ) = abap_true.
          lo_action_response->get_business_data( IMPORTING ea_business_data = ev_action_result ).

          "ODATA Version 2
        ELSEIF is_srv_info-odata_ver = 'V2'.
          lv_function_name = is_srv_info-action_name.
          ro_function_resource = lv_proxy_client->create_resource_for_function( iv_function_name = lv_function_name ).
          ro_resource = ro_function_resource->set_parameter( is_parameter = iv_parameters ).
          ro_function_request = ro_resource->create_request( ).
          ro_function_request = ro_function_request->set_if_match( '*' ).
          ro_response = ro_function_request->execute( ).

          CHECK ro_response->has_business_data(  ) = abap_true.
          ro_response->get_business_data( IMPORTING ea_response_data = ev_action_result ).
        ENDIF.
      CATCH /iwbep/cx_gateway INTO FINAL(lx_gateway).
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD request_for_read.
    DATA: lv_proxy_client TYPE REF TO /iwbep/if_cp_client_proxy.

    TRY.
        lv_proxy_client = zcl_ca_proxy_utility_t3=>get_proxy_client( EXPORTING   is_srv_info = is_srv_info ).
        IF iv_object_key IS INITIAL.
          DATA(lv_request_list) = lv_proxy_client->create_resource_for_entity_set( is_srv_info-target_entity )->create_request_for_read( ).
          DATA(lv_response_list) = lv_request_list->execute( ).
          lv_response_list->get_business_data( IMPORTING et_business_data = et_read_result ).
        ELSE.
          DATA(lv_request_single) = lv_proxy_client->create_resource_for_entity_set( is_srv_info-target_entity )->navigate_with_key( iv_object_key )->create_request_for_read( ).
          DATA(lv_response_single) = lv_request_single->execute( ).
          lv_response_single->get_business_data( IMPORTING es_business_data = ev_read_result ).
        ENDIF.
      CATCH /iwbep/cx_gateway INTO FINAL(lx_gateway).
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD request_for_create.
    DATA: lv_proxy_client TYPE REF TO /iwbep/if_cp_client_proxy,
          lv_request      TYPE REF TO /iwbep/if_cp_request_create,
          lv_response     TYPE REF TO /iwbep/if_cp_response_create.

    TRY.
        lv_proxy_client = zcl_ca_proxy_utility_t3=>get_proxy_client( is_srv_info =  is_srv_info ).
        lv_request = lv_proxy_client->create_resource_for_entity_set( is_srv_info-target_entity )->create_request_for_create( ).
        lv_request->set_business_data( iv_business_data ).
        lv_response = lv_request->execute(  ).
        lv_response->get_business_data( IMPORTING es_business_data = ev_create_result ).

      CATCH /iwbep/cx_gateway INTO FINAL(lx_gateway).
    ENDTRY.

  ENDMETHOD.


  METHOD request_for_update.
    DATA: lv_proxy_client TYPE REF TO /iwbep/if_cp_client_proxy,
          lv_response     TYPE REF TO /iwbep/if_cp_response_update,
          lv_target       TYPE REF TO /iwbep/if_cp_resource_list,
          ro_request      TYPE REF TO /iwbep/if_cp_request_update,
          lv_resorce      TYPE REF TO /iwbep/if_cp_resource_entity,
          lv_request      TYPE REF TO /iwbep/if_cp_request_update.

    TRY.
        lv_proxy_client = zcl_ca_proxy_utility_t3=>get_proxy_client( is_srv_info = is_srv_info ).
        lv_target = lv_proxy_client->create_resource_for_entity_set( is_srv_info-target_entity ).

        IF is_srv_info-iv_navigation_property_name IS INITIAL.
          lv_resorce = lv_target->navigate_with_key( iv_object_key ).
          lv_request = lv_resorce->create_request_for_update( iv_semantic = is_srv_info-iv_semantic ).
          ro_request = lv_request->set_business_data( is_business_data = iv_business_data it_provided_property = it_provided_property ).

          IF iv_if_match_required IS NOT INITIAL.
            ro_request->set_if_match( iv_etag = '*' ).
          ENDIF.

          lv_response = ro_request->execute(  ).
        ELSE.
          DATA(lv_resorce_many) = lv_target->navigate_with_key( iv_object_key )->navigate_to_many( is_srv_info-iv_navigation_property_name ).
          DATA(ro_request_many) = lv_resorce_many->create_request_for_create(  ).
          DATA(lv_response_many) = ro_request_many->set_business_data( is_business_data = iv_business_data it_provided_property = it_provided_property ).
          lv_response_many->execute(  ).
        ENDIF.

      CATCH /iwbep/cx_gateway INTO FINAL(lx_gateway).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
