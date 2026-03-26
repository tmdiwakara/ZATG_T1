@EndUserText.label: 'Excel import table type'
define abstract entity Z_A_MDM_STOCKOWN_EXCELIMPORT
{
  @EndUserText.label  : 'Hierarchy Level 6 Description'
  HierarchyLevel6Desc : abap.char(40);
  
  @EndUserText.label  : 'Brand Name'
  BrandName           : abap.char(30);
  
  @EndUserText.label  : 'Vendor Name'
  VendorName          : abap.char(35);
  
  @EndUserText.label  : 'Location'
  Location            : abap.char(4);
  
  @EndUserText.label  : 'Stockownership Type'
  StockownershipType  : abap.char(2);
  
  @EndUserText.label  : 'Cluster Mapping'
  ClusterMapping      : abap.char(230);
  
  @EndUserText.label  : 'Floor Mapping'
  FloorMapping        : abap.char(230);
  
  @EndUserText.label  : 'Valid From'
  validfrom           : abap.char(10);
  
  @EndUserText.label  : 'Valid To'
  validto             : abap.char(10);
  
  @EndUserText.label  : 'Function'
  function            : abap.char(1);
}
