@EndUserText.label: 'Abstract View for Inv. Snapshot SBIN'
define abstract entity Z_A_RET_PHYSINVTORY_LGPBE
{
  @EndUserText.label: 'Storage BIN Description'
  stbin : lgpbe;

  root  : association to parent Z_A_RET_PHYSINVTORY;
}
