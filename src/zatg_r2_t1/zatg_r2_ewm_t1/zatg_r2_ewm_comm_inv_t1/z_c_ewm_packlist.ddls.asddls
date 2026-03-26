/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_EWM_PACKLIST         ------------------------------------*
*CDS Description : Consumption View for Packing list         ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_EWM_PACKLIST'
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory : #M,
  dataClass    : #TRANSACTIONAL
}
@ObjectModel.semanticKey: [ 'InvoiceNo', 'OrderNo', 'FromLoc', 'ToLoc' ]
define root view entity Z_C_EWM_PACKLIST
  provider contract transactional_query
  as projection on Z_R_EWM_PACKLIST
{
  key InvoiceNo,
  key OrderNo,
  key FromLoc,
  key ToLoc,
      TotQty,
      Meins,
      Pallets,
      NoOfCartons,
      GrossWeight,
      Gewei,
      Volum,
      Voleh,
      Length,
      Width,
      Height,
      Meabm,
      LastChangedAt

}
