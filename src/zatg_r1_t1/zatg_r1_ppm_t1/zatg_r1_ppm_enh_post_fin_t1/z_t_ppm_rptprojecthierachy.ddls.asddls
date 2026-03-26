@EndUserText.label: 'Table Function for wbs hierachy'
define table function Z_T_PPM_RPTPROJECTHIERACHY
with parameters
  //p_project : abap.char(24)
  p_report : zhcvrnum

returns
{

  mandt                  : abap.clnt;
  counter                : abap.int4;
  nodeid                 : abap.char(60);
  nodetype               : abap.char(20);
  hierarchylevel         : abap.int4;
  parentcounter          : abap.int4;
  parentnodeid           : abap.char(60);
  description            : abap.char(60);
  project                : abap.char(24);
  projectdescription     : abap.char(60);
  projectobjectnumber    : abap.char(22);
  wbselement             : abap.char(24);
  wbsinternalid : abap.numc(8);
  wbselementdescription  : abap.char(60);
  wbselementobjectnumber : abap.char(22);
  projecttype : abap.char(2);
  

}
implemented by method
  zcl_ppm_projecthierachy=>REPORT_PROJECT_HIERACHY
