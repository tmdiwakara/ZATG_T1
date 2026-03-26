/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PO_RESULT                                            *
*CDS Description : PO Upload Action Result                               *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251024     | DS4K905788        --*
*Description : Output entity for PO ProcessExcel action                  *
*------------------------------------------------------------------------*/
@EndUserText.label: 'PO Upload Result'
define abstract entity Z_A_PTP_PO_RESULT
{
  @EndUserText.label     : 'Row Number'
  row_number             : abap.int4;

  @EndUserText.label     : 'Serial Number'
  serial_number          : ebelp;

  @EndUserText.label     : 'PO Number'
  po_number              : ebeln;

  @EndUserText.label     : 'PO Item'
  po_item                : ebelp;

  // ===== ALL EXCEL INPUT FIELDS (Template v2 - 41 Columns) =====

  @EndUserText.label     : 'Variant Material'
  variant_material       : matnr;

  @EndUserText.label     : 'Material Type'
  material_type          : mtart;

  @EndUserText.label     : 'Merchandise Category'
  merchandise_category   : matkl;

  @EndUserText.label     : 'Brand'
  brand                  : abap.char(4);

  @EndUserText.label     : 'Country of Origin'
  country_of_origin      : land1;

  @EndUserText.label     : 'Remaining Shelf Life'
  remaining_shelf_life   : mhdrz;

  @EndUserText.label     : 'Serialization Required'
  serialization_required : abap.char(1);

  @EndUserText.label     : 'Serial No. Profile'
  serial_no_profile      : serail;

  @EndUserText.label     : 'Description'
  description            : maktx;

  @EndUserText.label     : 'Hierarchy Level 1'
  hierarchy_level_1      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 2'
  hierarchy_level_2      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 3'
  hierarchy_level_3      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 4'
  hierarchy_level_4      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 5'
  hierarchy_level_5      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 6'
  hierarchy_level_6      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 7'
  hierarchy_level_7      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 8'
  hierarchy_level_8      : abap.char(18);

  @EndUserText.label     : 'Hierarchy Level 9'
  hierarchy_level_9      : abap.char(18);

  @EndUserText.label     : 'Requirement Segment'
  requirement_segment    : abap.char(40);

  @EndUserText.label     : 'Season Year'
  season_year            : abap.char(4);

  @EndUserText.label     : 'Season'
  season                 : abap.char(10);

  @EndUserText.label     : 'Collection'
  season_collection      : abap.char(10);

  @EndUserText.label     : 'Theme'
  theme                  : abap.char(10);

  @EndUserText.label     : 'Supplier'
  supplier               : elifn;

  @EndUserText.label     : 'Supplier VPN'
  supplier_vpn           : idnlf;

  @EndUserText.label     : 'ATI VPN'
  ati_vpn                : abap.char(35);

  @EndUserText.label     : 'Supplier Color'
  supplier_color         : abap.char(30);

  @EndUserText.label     : 'Supplier Size'
  supplier_size          : abap.char(30);

  @EndUserText.label     : 'ATI Color'
  ati_color              : abap.char(30);

  @EndUserText.label     : 'ATI Size'
  ati_size               : abap.char(30);

  @EndUserText.label     : 'EAN'
  ean                    : ean11;

  @EndUserText.label     : 'Assortment'
  assortment             : abap.char(100);

  @EndUserText.label     : 'Net Price'
  net_price              : abap.dec(11,2);

  @EndUserText.label     : 'Document Type'
  document_type          : bsart;

  @EndUserText.label     : 'Purchase Org'
  purchase_org           : ekorg;

  @EndUserText.label     : 'Purchase Group'
  purchase_group         : ekgrp;

  @EndUserText.label     : 'Item Category'
  item_category          : abap.char(1);

  @EndUserText.label     : 'Plant'
  plant                  : werks_d;

  @EndUserText.label     : 'Quantity'
  quantity               : abap.dec(13,3);

  @EndUserText.label     : 'Reference PO'
  reference_po           : ebeln;

  @EndUserText.label     : 'OC Reference'
  oc_reference           : abap.string(0);

  @EndUserText.label     : 'Manual Net Price'
  manual_net_price       : abap.dec(11,2);

  // ===== RESULT/OUTPUT FIELDS =====

  @EndUserText.label     : 'MDG Result'
  mdg_result             : abap.char(50);

  @EndUserText.label     : 'Status'
  status                 : abap.char(1);

  @EndUserText.label     : 'Message Type'
  message_type           : abap.char(1);

  @EndUserText.label     : 'Message'
  message                : abap.char(300);

  @EndUserText.label     : 'Field Name'
  field_name             : abap.char(30);


  @EndUserText.label     : 'listing Ok'
  listing_ok             : abap_boolean;

  @EndUserText.label     : 'PIR Ok'
  pir_ok                 : abap_boolean;

  @EndUserText.label     : 'Material Ok'
  material_ok            : abap_boolean;

  @EndUserText.label     : 'PO Ok'
  po_ok                  : abap_boolean;

  @EndUserText.label     : 'COO Ok'
  coo_ok                 : abap_boolean;

  _uploadFile            : association to parent Z_A_PTP_PO_VLDTN_RSLT;
}
