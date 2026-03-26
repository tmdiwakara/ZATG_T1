@EndUserText.label: 'Template Structure for Material Seasons'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define abstract entity Z_A_MDA_MaterialSeasonTemplate
{

  OLD_MATERIAL   : matnr;
  OLD_REQSEGMENT : abap.char(40);
  OLD_YEAR       : abap.char(4);
  OLD_SEASON     : abap.char(10);
  OLD_COLLECTION : abap.char(10);
  OLD_THEME      : abap.char(10);
  NEW_MATERIAL   : matnr;
  NEW_REQSEGMENT : abap.char(40);
  NEW_YEAR       : abap.char(4);
  NEW_SEASON     : abap.char(10);
  NEW_COLLECTION : abap.char(10);
  NEW_THEME      : abap.char(10);


}
