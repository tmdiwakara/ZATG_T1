@EndUserText.label: 'Custom CDS view Entity for PO OTB Check'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_PTP_E0021_PO_OTB'
define custom entity Z_I_PTP_PO_OTB_CHECK
  with parameters
    IV_EBELN : ebeln
{
  key EBELN            : ebeln;
      EV_OTB_BREACH    : abap_boolean;
      EV_ERROR_MESSAGE : abap.string;

}
