@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Table Function for getting Project Cost Item'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define table function Z_T_PPM_ProjectCostItem 
returns
{
  client                : mandt;
  psphi                 : zps_psphi;
  zhcvrnum              : zhcvrnum;
  zccvrwbs1             : zps_posnr;
  zccvrwbs2             : zps_posnr;
  zccvrwbs3             : zps_posnr;
  ebeln                 : ebeln;
  zccvrtc               : abap.curr(21,2);
  zccvrrb               : abap.curr(21,2);
  zccvrpfac             : abap.curr(21,2);
  zccvracpo             : abap.curr(21,2);
  zccvracso             : abap.curr(21,2);
  zccvrpoc              : abap.curr(21,2);
  zccvrtpc              : abap.curr(21,2);
  zccvrctc              : abap.curr(21,2);
  zccvrpfc              : abap.curr(21,2);
  zccvrvar              : abap.curr(21,2);
  zccvrtxt              : abap.char(80);
  zccvritem             : matkl;
  zccvritxt             : abap.char(80);
  orgwtk                : abap.curr(21,2);
  zccvruc               : abap.curr(21,2);
  zccvroc               : abap.curr(21,2);
  zccvrptl              : abap.curr(21,2);
  zccvrmm               : abap.curr(21,2);
  waerk                 : waerk;
  hierarchylevel        : abap.int4;
  counter               : abap.int4;
}
implemented by method
zcl_ppm_projecthierachy=>get_cost_item;
