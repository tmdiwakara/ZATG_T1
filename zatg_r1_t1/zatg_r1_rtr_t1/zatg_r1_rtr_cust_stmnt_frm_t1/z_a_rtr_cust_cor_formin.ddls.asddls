/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_RTR_CUST_COR_FORMIN--------------------------*
*CDS Description : Customer Correspondence Form Input -------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Customer Cor Form Input'
define root abstract entity Z_A_RTR_CUST_COR_FORMIN
{
  key FormName    : abap.char( 100 );
      SendEmail   : abap_boolean;
      SendInvoice : abap_boolean;
      FormData    : composition [1..*] of z_a_rtr_cust_cor_params;

}
