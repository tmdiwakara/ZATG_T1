CLASS zcl_bp_otc_outbdelivery DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_outbdelivery.
  PUBLIC SECTION.
    TYPES: gty_event_info          TYPE TABLE FOR EVENT z_r_otc_outbdelivery~gistatuschange,
           gty_gistatuscomplete    TYPE TABLE FOR EVENT z_r_otc_outbdelivery~gistatuscompleted,
           gty_createchanged_event TYPE TABLE FOR EVENT z_r_otc_outbdelivery~createchanged,
           gty_create TYPE TABLE FOR EVENT z_r_otc_outbdelivery~Create,
*           gty_returnDelivery_Create TYPE TABLE FOR EVENT z_r_otc_outbdelivery~ReturnDeliveryCreate,
           gty_retDel_MaterialInspecWh TYPE TABLE FOR EVENT z_r_otc_outbdelivery~ReturnDeliveryMaterialInspecWh.

    CLASS-METHODS: raise_event IMPORTING it_event_info TYPE gty_event_info,
      raise_gistatuscomplete IMPORTING it_event_info TYPE gty_gistatuscomplete,
      raise_event_createchanged IMPORTING it_event_info TYPE gty_createchanged_event,
      raise_event_create IMPORTING it_event_info TYPE gty_create,
*      raise_event_returnDelivery importing  it_event_info TYPE  gty_returnDelivery_Create,
      raise_event_returnDelivery importing  it_event_info TYPE gty_retDel_MaterialInspecWh.
ENDCLASS.

CLASS zcl_bp_otc_outbdelivery IMPLEMENTATION.
  METHOD raise_event.
    lcl_event_handler=>on_pgi_event( it_pgi_event = it_event_info  ).
  ENDMETHOD.

  METHOD raise_gistatuscomplete.
    lcl_event_handler=>on_gistatuscomplete( it_event_info = it_event_info  ).
  ENDMETHOD.

  METHOD raise_event_createchanged.
    lcl_event_handler=>on_createchanged( it_event_info = it_event_info ).
  ENDMETHOD.

    METHOD raise_event_create.
    lcl_event_handler=>on_create( it_event_info = it_event_info ).
  ENDMETHOD.

  METHOD raise_event_returndelivery.   "Trigger during Material Inspection for Return delivery OTC-OB-I0022
    lcl_event_handler=>on_retdel_materialinpecwh( it_event_info = it_event_info ).
  ENDMETHOD.

ENDCLASS.
