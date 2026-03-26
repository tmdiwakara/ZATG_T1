@EndUserText.label: 'Abstract View for Inv. Snapshot'
define root abstract entity Z_A_RET_PHYSINVTORY
{
  @EndUserText.label: 'Material Marked for Deletion'
  ustock     : abap.char( 1 ); //abap_boolean; // boolean;

  @EndUserText.label: 'Planned Count Date'
  @UI.connectedFields: [{criticality: 'plctdt'}]
  plctdt     : gidat;

  @EndUserText.label: 'Physical Inventory Reference'
  @UI.connectedFields: [{criticality: 'Pirefdt'}]
  Pirefdt    : xblnr1;

  @EndUserText.label: 'Snapshot Create Mode'
  CreateMode : zcreatemode;

  //Not support for OData V2
  //@EndUserText.label: 'Material'
  Materials  : composition [1..*] of Z_A_RET_PHYSINVTORY_MATNR;

  Plants     : composition [1..*] of Z_A_RET_PHYSINVTORY_WERKS;

  Slocations : composition [1..*] of Z_A_RET_PHYSINVTORY_LGORT;

  mtypes     : composition [1..*] of Z_A_RET_PHYSINVTORY_MTART;

  mgroups    : composition [1..*] of Z_A_RET_PHYSINVTORY_MATKL;

  stbins     : composition [1..*] of Z_A_RET_PHYSINVTORY_LGPBE;

}
