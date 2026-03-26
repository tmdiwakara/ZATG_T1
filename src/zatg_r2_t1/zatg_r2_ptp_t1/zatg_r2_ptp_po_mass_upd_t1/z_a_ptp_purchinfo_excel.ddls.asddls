/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PURCHINFO_EXCEL -------------------------------------*
*CDS Description : PIR Excel Upload Template Structure ------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251019     | DS4K905788        --*
*Description : Column layout for Purchase Info Record upload template ---*
*------------------------------------------------------------------------*/
define abstract entity Z_A_PTP_PURCHINFO_EXCEL
{
  @EndUserText.label : 'Info Record'
  info_record                  : infnr;

  @EndUserText.label : 'Info Record Category'
  purchasing_info_record_cat   : esokz;

  @EndUserText.label : 'Variant Material'
  variant_material             : matnr;

  @EndUserText.label : 'Supplier'
  supplier                     : lifnr;

  @EndUserText.label : 'Purchasing Organization'
  purchasing_organization      : ekorg;

  @EndUserText.label : 'Purchasing Group'
  purchasing_group             : ekgrp;

  @EndUserText.label : 'Plant'
  plant                        : werks_d;

  @EndUserText.label : 'ATI VPN'
  ati_vpn                      : urzzt;

  @EndUserText.label : 'Supplier VPN'
  supplier_vpn                 : idnlf;

  @EndUserText.label : 'Net Price Amount'
  net_price_amount             : abap.dec(11,2);

  @EndUserText.label : 'Price Unit'
  net_price_quantity           : bpumz;

  @EndUserText.label : 'Order Unit'
  order_unit                   : meins;
}
