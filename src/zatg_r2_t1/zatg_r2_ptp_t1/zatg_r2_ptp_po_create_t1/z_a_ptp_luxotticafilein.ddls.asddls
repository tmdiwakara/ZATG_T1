@EndUserText.label: 'Luxottica File Input Strcture'
define root abstract entity Z_A_PTP_LuxotticaFileIn
{
  key FileName       : abap.char( 100 );
     
      PoLines       : composition [1..*] of Z_A_PTP_LuxotticaPOLine;

}
