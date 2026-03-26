@EndUserText.label: 'Incident in Detail'
@AbapCatalog.dataMaintenance: #RESTRICTED
@AccessControl.authorizationCheck: #NOT_REQUIRED
define table function Z_I_PTP_INCIDENTINDETAILS
returns
{
  client     : mandt;
  IncidentID : zincident_id;
  Createdby  : abp_creation_user;

}
implemented by method
  ZCL_PTP_INCIDENTINDETAIL=>GETINCIDENTINDETAIL;
