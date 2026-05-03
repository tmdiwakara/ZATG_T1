@EndUserText.label: 'Template Structure for Material Seasons'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define abstract entity Z_A_MDA_MATERIALSEASONERROR
{

  ROW_ID         : abap.char(10);
  OLD_MATERIAL   : abap.char(40);
  old_reqsegment : abap.char(40);
  OLD_YEAR       : abap.char(10);
  OLD_SEASON     : abap.char(10);
  OLD_COLLECTION : abap.char(10);
  OLD_THEME      : abap.char(10);
  NEW_MATERIAL   : abap.char(40);
  NEW_REQSEGMENT : abap.char(40);
  NEW_YEAR       : abap.char(10);
  NEW_SEASON     : abap.char(10);
  NEW_COLLECTION : abap.char(10);
  NEW_THEME      : abap.char(10);
  ERROR_MESSAGE  : abap.string;


}
