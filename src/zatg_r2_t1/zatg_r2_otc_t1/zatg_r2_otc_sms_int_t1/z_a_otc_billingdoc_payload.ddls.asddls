/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_OTC_BILLINGDOC_PAYLOAD    -------------------------------*
*CDS Description : Billing Document Abstract View       -----------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Madhavi Kuruppu (TM6383)           |  20251114     | DS4K903577       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Abstract View for billing event'
define abstract entity Z_A_OTC_BILLINGDOC_PAYLOAD
{
  key BillingDocNo      : abap.char(10);
      DeliveryNo        : abap.char(10);
      OMScode           : zchar20;
      SONo              : abap.char(10);
      SalesDocument     : abap.char(10);
      DeliveryDocument  : abap.char(10);
      SOCreate          : zchar1;
      ReturnOrderCancel : zchar1;
}
