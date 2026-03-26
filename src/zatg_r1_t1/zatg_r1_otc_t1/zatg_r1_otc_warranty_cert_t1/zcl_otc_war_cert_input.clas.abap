CLASS zcl_otc_war_cert_input DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_rap_query_provider .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_otc_war_cert_input IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
  DATA lt_out TYPE STANDARD TABLE OF Z_CE_OTC_WAR_CERT_FORM.
      io_request->get_paging(  ).
      io_request->get_filter(  ).

    lt_out = VALUE #( ( DeliveryDocument = 'xxx' Version = 'yyy'  ) ).
    io_response->set_data(  it_data = lt_out ).
    io_response->set_total_number_of_records( 1 ).
  ENDMETHOD.
ENDCLASS.
