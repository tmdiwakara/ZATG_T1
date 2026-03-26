/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_EWM_DELV_INPUT      ------------------------------------*
*CDS Description : Abstract view for CDS-Form donwnload      ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Delivery Structure'
define root abstract entity Z_A_EWM_DELV_INPUT
{
  key InvoicePrefix  : abap.char(6);
      DelvLines      : composition [1..*] of Z_A_EWM_DELV_CHECK;
      InvoiceNo      : zewminvno;
      ConsigneeName  : abap.char(40);
      ConsigneeAddrs : abap.string(300);
      DeliveryAddrs  : abap.string(300);
      Contact        : abap.char(40);
      ContactNo      : abap.char(20);
}
