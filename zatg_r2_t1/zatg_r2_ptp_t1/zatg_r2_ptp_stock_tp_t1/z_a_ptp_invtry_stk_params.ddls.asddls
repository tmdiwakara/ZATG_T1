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

@EndUserText.label: 'Abstract Input Inventory Stocks'
define abstract entity z_a_ptp_invtry_stk_params
{
  key Material : matnr;
  key Plant    : werks_d;
  key Vendor   : lifnr;
      Stock    : association to parent Z_A_PTP_INVTRY_STK_INPUT;
}
