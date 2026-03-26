@EndUserText.label: 'Copy MDG Change Request Attachment Handling'
define abstract entity Z_A_MDA_CopyMDGCrAttach
{
  @EndUserText.label: 'New Model'
  Model : abap.char( 2 );
  @EndUserText.label: 'New BoundaryApp'
  BoundaryApp : abap.char( 10 );
  @EndUserText.label: 'New DmsDoctyp'
  DmsDoctyp : abap.char( 3 );
  @EndUserText.label: 'New Counter'
  Counter : abap.numc( 3 );
  
}
