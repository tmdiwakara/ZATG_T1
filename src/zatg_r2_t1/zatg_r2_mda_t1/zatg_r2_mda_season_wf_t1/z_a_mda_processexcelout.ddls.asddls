@EndUserText.label: 'Output paramters for excel processing'
define abstract entity Z_A_MDA_ProcessExcelOut
{
    key FileId   : abap.char(30);
    FileStream  : abap.rawstring;
}
