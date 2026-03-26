@EndUserText.label: 'Abstract View for Inv. Snapshot Mat Type'
define abstract entity Z_A_RET_PHYSINVTORY_MTART
{
  @EndUserText.label: 'Material Type'
  mtype : mtart;

  root  : association to parent Z_A_RET_PHYSINVTORY;
}
