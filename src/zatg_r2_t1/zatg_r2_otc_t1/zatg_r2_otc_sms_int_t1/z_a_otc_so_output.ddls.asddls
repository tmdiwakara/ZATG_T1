/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_OTC_SO_OUTPUT             -------------------------------*
*CDS Description :SO Output Abstract View                   -------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Madhavi Kuruppu (TM6383)           |  20251114     | DS4K903577       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Abstract View for SO input'
define abstract entity Z_A_OTC_SO_OUTPUT
{
  key SalesDocument        : abap.char(10);
      ContactKey           : abap.char(256);
      SalesOrderType       : abap.char(4);
      OrderNo              : abap.char(35);      
      ShipmentId           : abap.char(35);
      SiteLanguage         : abap.char(10);
}
