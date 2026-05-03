/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_OTC_SO_PAYLOAD            -------------------------------*
*CDS Description : SO event Abstract View               -----------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Madhavi Kuruppu (TM6383)           |  20251114     | DS4K903577       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Abstract View for so event'
define abstract entity Z_A_OTC_SO_PAYLOAD
{
  key SONo              : abap.char(10);
      DeliveryNo        : abap.char(10);
      OMScode           : zchar20;
      DeliveryDocument  : abap.char(10);
      BillingDocument   : abap.char(10);
      SOCreate          : zchar1;
      ReturnOrderCancel : zchar1;

}
