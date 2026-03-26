@EndUserText.label: 'Abstract View for Inv. Snapshot SLOC'
define abstract entity Z_A_RET_PHYSINVTORY_LGORT
{
  @EndUserText.label: 'Storage Location'
  Slocation : lgort_d;

  root      : association to parent Z_A_RET_PHYSINVTORY;
}
