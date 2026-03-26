/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_INVENTORY_FILTER                  -------------------*
*CDS Description : Stock Inventory Filter View --------------------------*
*------------------------------------------------------------------------*
*Created/Changed by    | ----Date------| Change#/Transport---------------*
*Zuber Khab (TM6533)   |  20250815     | DS4K903123       ---------------*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/

@EndUserText.label: 'Stock Inventory Filter'
define abstract entity Z_A_PTP_INVENTORY_FILTER
{  
  @Event.context.attribute: 'xsaptype'
  DeliveryDocumentType : lfart;
  
  @Event.context.attribute: 'xsapplant'
  Plant       : werks_d;
  
  @Event.context.attribute: 'xsapsplstock'
  SpecialStockType : sobkz;
    
  @Event.context.attribute: 'xsapmatnrtype'
  MaterialType : mtart;
}
