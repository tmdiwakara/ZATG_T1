/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_REORDER_PO_EXCEL                                     *
*CDS Description : Re-Order PO Excel Template Structure                  *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251030     | DS4K905788        --*
*Description : Excel template structure for ReOrder PO upload (13 cols)  *
*NO MDG - Existing materials only                                        *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Re-Order PO Excel Template Structure'
define abstract entity Z_A_PTP_REORDER_PO_EXCEL
{
  // Column 1 - Variant Material (Mandatory)
  @EndUserText.label:'Variant Material'
  variant_material : matnr;

  // Column 2 - Brand (Optional)
  @EndUserText.label:'Brand'
  brand            : abap.char(4);

  // Column 3 - Supplier (Mandatory)
  @EndUserText.label:'Supplier'
  supplier         : elifn;

  // Column 4 - Supplier VPN (Optional)
  @EndUserText.label:'Supplier VPN'
  supplier_vpn     : idnlf;

  // Column 5 - EAN (Optional)
  @EndUserText.label:'EAN'
  ean              : ean11;

  // Column 6 - Manual Net Price (Optional)
  @EndUserText.label:'Manual Net Price'
  manual_net_price : abap.dec(11,2);

  // Column 7 - Document Type (Mandatory)
  @EndUserText.label:'Document Type'
  document_type    : bsart;

  // Column 8 - Purchase Org (Mandatory)
  @EndUserText.label:'Purchase Org'
  purchase_org     : ekorg;

  // Column 9 - Purchase Group (Mandatory)
  @EndUserText.label:'Purchase Group'
  purchase_group   : ekgrp;

  // Column 10 - Item Category (Optional)
  @EndUserText.label:'Item Category'
  item_category    : pstyp;

  // Column 11 - Plant (Mandatory)
  @EndUserText.label:'Plant'
  plant            : werks_d;

  // Column 12 - Quantity (Mandatory)
  @EndUserText.label:'Quantity'
  quantity         : abap.dec(13,3);

  // Column 13 - Reference PO Number (Optional)
  @EndUserText.label:'Reference PO Number'
  reference_po     : ebeln;

  // Column 14 - OC Reference (Optional)
  @EndUserText.label:'OC Reference'
  oc_reference     : abap.string(0);
}
