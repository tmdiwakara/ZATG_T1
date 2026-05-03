/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_RTR_CUST_COR_FORMOUT-------------------------*
*CDS Description : Customer Correspondence form output-------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Customer Correspondence form output'
define abstract entity z_a_rtr_cust_cor_formout
{
  FileStream  : zdefilestream;
  SentEmail   : abap.char( 1 );
  SentInvoice : abap.char(1);
  EmailError  : abap.char(200);
}
