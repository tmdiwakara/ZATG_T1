@EndUserText.label: 'Input paramters fpr excel processing'
define abstract entity Z_A_MDA_ProcessExcelIn
{
  key FileId   : sysuuid_x16;
  Department   : abap.char(20);
}
