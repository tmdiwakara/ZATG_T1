@EndUserText.label: 'GeneratePIR Parameters'
define abstract entity Z_A_PTP_GENERATEPIR_PARAM
{
  Plant         : werks_d;
  Product       : matnr;
  MRPController : dispo;
  MaterialScope : zchar1;
  PlanningMode  : zchar1;
  REGENPLN      : zchar1;
  SCHEDUL       : zchar1;
}
