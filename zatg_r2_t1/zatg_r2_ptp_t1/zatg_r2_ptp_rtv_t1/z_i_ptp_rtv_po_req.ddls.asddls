@EndUserText.label: 'PTP RTV PO Processing (Root)'
define abstract entity Z_I_PTP_RTV_PO_REQ {
  key UUID                   : abap.char(32);  // generated

  PurchaseOrderType          : abap.char(4);
  CompanyCode                : abap.char(4);
  PurchasingOrganization     : abap.char(4);
  PurchasingGroup            : abap.char(3);
  Supplier                   : abap.char(10);
  DocumentCurrency           : abap.cuky;

  HeaderNote                 : abap.char(125);
  Ref1                       : abap.char(125);
  Ref2                       : abap.char(125);
  Ref3                       : abap.char(125);

  _Items : composition [0..*] of Z_I_PTP_RTV_PO_ITEM;   
}
