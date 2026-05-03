@EndUserText.label: 'Table Function for wbs hierachy'
define table function Z_T_PPM_WBSITEMHIERACHY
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
  settlementcostcenter   : kostl;
  item: matnr;
  itemtext: abap.char(80);
  ebeln: ebeln;
  orgwtk:abap.curr(21,2);
  transactioncurrency:abap.cuky( 5 );
  projecttype : abap.char(2);
  

}
implemented by method
  zcl_ppm_projecthierachy=>GET_WBSITEMS;
