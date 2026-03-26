
@EndUserText.label: 'PO Creation Parameters'
define abstract entity Z_A_PTP_VARIANTS {

  // PO Header Parameters
  @EndUserText.label: 'Document Type'
  PurchaseOrderType      : bsart;

  @EndUserText.label: 'Company Code'
  CompanyCode     : bukrs;

  @EndUserText.label: 'Purchasing Organization'
  PurchaseOrganization     : ekorg;

  @EndUserText.label: 'Purchasing Group'
  PurchaseGroup     : ekgrp;

  @EndUserText.label: 'Currency'
  Currency     : waers;

  @EndUserText.label: 'Supplier Vendor'
  SupplierVendor    : lifnr;

  @EndUserText.label: 'Supplier Plant'
  SupplierPlant    : werks_d;

//  // PO Item Parameters
//  @EndUserText.label: 'PO Item Number'
//  PoItem       : ebelp;

  @EndUserText.label: 'Material Number'
  VariantMaterial     : matnr;

  @EndUserText.label: 'Plant'
  Plant        : werks_d;

  @EndUserText.label: 'Storage Location'
  StorageLocation      : lgort_d;

  @EndUserText.label: 'PO Unit'
  PoUnit       : meins;

  @EndUserText.label: 'Quantity'
  @Semantics.quantity.unitOfMeasure: 'PoUnit'
  Quantity     : menge_d;

//  @EndUserText.label: 'Item Category'
//  ProdItemCategory     : pstyp;

}
