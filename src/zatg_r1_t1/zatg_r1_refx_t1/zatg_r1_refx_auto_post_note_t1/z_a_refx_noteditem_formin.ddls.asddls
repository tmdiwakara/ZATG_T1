@EndUserText.label: 'Customer Noted Item'

define root abstract entity z_a_refx_noteditem_formin
{

  key FormName      : abap.char( 100 );
      FormData      : composition [1..*] of z_a_refx_noteditem_params;
    
}
