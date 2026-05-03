/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_INVENTORY_FILTER                  -------------------*
*CDS Description : Stock Inventory Filter View --------------------------*
*------------------------------------------------------------------------*
*Created/Changed by    | ----Date------| Change#/Transport---------------*
*Zuber Khab (TM6533)   |  20251016     | DS4K903123       ---------------*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/

@EndUserText.label: 'Stock Inventory Input'
define root abstract entity Z_A_PTP_INVTRY_STK_INPUT
{
  SendStock : abap_boolean;
  StockData : composition [1..*] of z_a_ptp_invtry_stk_params;
}
