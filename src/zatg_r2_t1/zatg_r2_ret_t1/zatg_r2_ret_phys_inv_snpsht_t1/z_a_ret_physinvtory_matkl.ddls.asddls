@EndUserText.label: 'Abstract View for Inv. Snpsht Mat Group'
define abstract entity Z_A_RET_PHYSINVTORY_MATKL
{
  @EndUserText.label: 'Material Group'
  mgroup : matkl;

  root   : association to parent Z_A_RET_PHYSINVTORY;
}
