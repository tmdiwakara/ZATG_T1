CLASS zcl_otc_pdf_wrnty_certificate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  interfaces IF_RAP_QUERY_PROVIDER .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_otc_pdf_wrnty_certificate IMPLEMENTATION.
METHOD if_rap_query_provider~select.

    DATA lt_out TYPE STANDARD TABLE OF z_ce_otc_print_war_cert_form.
    DATA ls_wcert_header TYPE zotcwcertificate_s.
    DATA ls_wcert_item TYPE zotcwcertificateitem_s.

    io_request->get_paging(  ).
    io_request->get_filter(  ).

*Get Parameters from Fiori Application
    DATA(lt_parameters) = io_request->get_parameters(  ).

*Pass the parameters selected in fiori app to the input paramter for getting form RAW value
    Data(lv_wcert_no) = VALUE #( lt_parameters[ parameter_name ='WCERTNO' ]-value OPTIONAL ).
    data(lv_wcert_ver) = VALUE #( lt_parameters[ parameter_name ='VERSION' ]-value OPTIONAL ).

**Get Adobe form Details in RAW format
*    data(lv_xstring) = new zcl_otc_warty_certificate( )->get_wcertificate_form( EXPORTING is_header = VALUE #(  ) it_item = VALUE #(  )  ).
*
**Pass the value to the Fiori app for printing the form in PDF format
*    lt_out = VALUE #( ( orderid = '1' filestream = lv_xstring  ) ).
*    io_response->set_data(  it_data = lt_out ).
*    io_response->set_total_number_of_records( 1 ).



ENDMETHOD.
ENDCLASS.
