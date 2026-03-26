/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_EWM_INVOICE_OUT      ------------------------------------*
*CDS Description : Abstract view for output                  ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: ' Output Structure'
define root abstract entity Z_A_EWM_INVOICE_OUT
{
  Status    : abap.char(1);
  OrderNo   : vbeln_vl;
  Message   : abap.char(60);
  InvoiceNo : abap.char(16);
}
