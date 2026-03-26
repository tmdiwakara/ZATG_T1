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
@EndUserText.label: 'Re-Order PO Upload Result'
define abstract entity Z_A_PTP_REORDER_PO_RESULT
{
  @EndUserText.label: 'Row Number'
  row_number        : abap.int4;

  // Template Fields (for error correction and re-upload)
  @EndUserText.label: 'Variant Material'
  variant_material  : matnr;

  @EndUserText.label: 'Brand'
  brand             : abap.char(4);

  @EndUserText.label: 'Supplier'
  supplier          : elifn;

  @EndUserText.label: 'Supplier VPN'
  supplier_vpn      : idnlf;

  @EndUserText.label: 'EAN'
  ean               : ean11;

  @EndUserText.label: 'Manual Net Price'
  manual_net_price  : abap.dec(11,2);

  @EndUserText.label: 'Document Type'
  document_type     : bsart;

  @EndUserText.label: 'Purchase Org'
  purchase_org      : ekorg;

  @EndUserText.label: 'Purchase Group'
  purchase_group    : ekgrp;

  @EndUserText.label: 'Item Category'
  item_category     : pstyp;

  @EndUserText.label: 'Plant'
  plant             : werks_d;

  @EndUserText.label: 'Quantity'
  quantity          : abap.dec(13,3);

  @EndUserText.label: 'Reference PO Number'
  reference_po      : ebeln;

  @EndUserText.label: 'OC Reference'
  oc_reference      : abap.char(35);

  // Result Fields (PO creation output)
  @EndUserText.label: 'Serial Number'
  serial_number     : ebelp;

  @EndUserText.label: 'PO Number'
  po_number         : ebeln;

  @EndUserText.label: 'PO Item'
  po_item           : ebelp;

  @EndUserText.label: 'Vendor'
  vendor            : elifn;

  @EndUserText.label: 'Material'
  material          : matnr;

  @EndUserText.label: 'Status'
  status            : abap.char(1);

  @EndUserText.label: 'Message Type'
  message_type      : abap.char(1);

  @EndUserText.label: 'Message'
  message           : abap.char(220);

  @EndUserText.label: 'Field Name'
  field_name        : abap.char(30);
}
