/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PO_EXCEL --------------------------------------------*
*CDS Description : PO Excel Template Structure --------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251024     | DS4K905788        --*
*Description : Excel template structure matching PO upload template -----*
*Template v2 with 40 columns (Material Creation + PO Creation)           *
*------------------------------------------------------------------------*/
@EndUserText.label: 'PO Excel Template Structure'
define abstract entity Z_A_PTP_PO_EXCEL
{
  // Column 1 - Variant Material (Mandatory)
  @EndUserText.label: 'Variant Material'
  variant_material        : matnr;

  // Column 2 - Material Type (Mandatory)
  @EndUserText.label: 'Material Type'
  material_type           : mtart;

  // Column 3 - Merchandise Category (Mandatory)
  @EndUserText.label: 'Merchandise Category'
  merchandise_category    : matkl;

  // Column 4 - Brand (Mandatory)
  @EndUserText.label: 'Brand'
  brand                   : abap.char(4);

  // Column 5 - C/R of Origin (Optional)
  @EndUserText.label: 'C/R of Origin'
  country_of_origin       : land1;

  // Column 6 - Remaining Shelf Life (Optional)
  @EndUserText.label: 'Remaining Shelf Life'
  remaining_shelf_life    : mhdrz;

  // Column 7 - Serialization Required (Optional)
  @EndUserText.label: 'Serialization Required'
  serialization_required  : abap.char(1);

  // Column 8 - Serial No. Profile (Optional)
  @EndUserText.label: 'Serial No. Profile'
  serial_no_profile       : serail;

  // Column 9 - Description (Optional)
  @EndUserText.label: 'Description'
  description             : maktx;

  // Column 10 - Hierarchy Level 1 (O/A Relevance) (Mandatory)
  @EndUserText.label: 'Hierarchy Level 1 (O/A Relevance)'
  hierarchy_level_1       : abap.char(18);

  // Column 11 - Hierarchy Level 2 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 2'
  hierarchy_level_2       : abap.char(18);

  // Column 12 - Hierarchy Level 3 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 3'
  hierarchy_level_3       : abap.char(18);

  // Column 13 - Hierarchy Level 4 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 4'
  hierarchy_level_4       : abap.char(18);

  // Column 14 - Hierarchy Level 5 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 5'
  hierarchy_level_5       : abap.char(18);

  // Column 15 - Hierarchy Level 6 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 6'
  hierarchy_level_6       : abap.char(18);

  // Column 16 - Hierarchy Level 7 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 7'
  hierarchy_level_7       : abap.char(18);

  // Column 17 - Hierarchy Level 8 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 8'
  hierarchy_level_8       : abap.char(18);

  // Column 18 - Hierarchy Level 9 (Mandatory)
  @EndUserText.label: 'Hierarchy Level 9'
  hierarchy_level_9       : abap.char(18);

  // Column 19 - Requirement Segment (Optional)
  @EndUserText.label: 'Requirement Segment'
  requirement_segment     : abap.char(40);

  // Column 20 - Season Year (Mandatory)
  @EndUserText.label: 'Season Year'
  season_year             : abap.char(4);

  // Column 21 - Season (Mandatory)
  @EndUserText.label: 'Season'
  season                  : abap.char(10);

  // Column 22 - Collection (Mandatory)
  @EndUserText.label: 'Collection'
  season_collection       : abap.char(10);

  // Column 23 - Theme (Optional)
  @EndUserText.label: 'Theme'
  theme                   : abap.char(10);

  // Column 24 - Supplier (Mandatory)
  @EndUserText.label: 'Supplier'
  supplier                : elifn;

  // Column 25 - Supplier VPN (Mandatory)
  @EndUserText.label: 'Supplier VPN'
  supplier_vpn            : idnlf;

  // Column 26 - ATI VPN (Conditional)
  @EndUserText.label: 'ATI VPN'
  ati_vpn                 : abap.char(35);

  // Column 27 - Supplier Color (Optional)
  @EndUserText.label: 'Supplier Color'
  supplier_color          : abap.char(30);

  // Column 28 - Supplier Size (Optional)
  @EndUserText.label: 'Supplier Size'
  supplier_size           : abap.char(30);

  // Column 29 - ATI Color (Conditional)
  @EndUserText.label: 'ATI Color'
  ati_color               : abap.char(30);

  // Column 30 - ATI Size (Conditional)
  @EndUserText.label: 'ATI Size'
  ati_size                : abap.char(30);

  // Column 31 - EAN (Mandatory)
  @EndUserText.label: 'EAN'
  ean                     : ean11;

  // Column 32 - Assortment (Mandatory)
  @EndUserText.label: 'Assortment'
  assortment              : abap.char(100);

  // Column 33 - Net Price (Mandatory)
  @EndUserText.label: 'Net Price'
  net_price               : abap.dec(11,2);

  // Column 34 - Document Type (Mandatory)
  @EndUserText.label: 'Document Type'
  document_type           : bsart;

  // Column 35 - Purchase Org (Mandatory)
  @EndUserText.label: 'Purchase Org'
  purchase_org            : ekorg;

  // Column 36 - Purchase Group (Mandatory)
  @EndUserText.label: 'Purchase Group'
  purchase_group          : ekgrp;

  // Column 37 - Item Category (Optional)
  @EndUserText.label: 'Item Category'
  item_category           : pstyp;

  // Column 38 - Plant (Mandatory)
  @EndUserText.label: 'Plant'
  plant                   : werks_d;

  // Column 39 - Quantity (Mandatory)
  @EndUserText.label: 'Quantity'
  quantity                : abap.dec(13,3);

  // Column 40 - Reference PO Number (Optional)
  @EndUserText.label: 'Reference PO Number'
  reference_po            : ebeln;

  // Column 41 - OC Reference (Optional)
  @EndUserText.label:'OC Reference'
  oc_reference            : abap.string(0);

  // Column 42 - Manual Net Price (Optional)
  @EndUserText.label: 'Manual Net Price'
  manual_net_price        : abap.dec(11,2);
  
  
}
