/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_OTC_COPYDECLARATIONMAIL   -------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6382)  |  20251017  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mange Declaration emails'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType: {
  serviceQuality: #B,          // #A/#B/#C/#D/#P/#X  → choose as per usage
  sizeCategory : #M,           // #S/#M/#L/#XL/#XXL
  dataClass    : #TRANSACTIONAL // #MASTER/#TRANSACTIONAL/#ORGANIZATIONAL/#CUSTOMIZING/#META/#MIXED
}
define root view entity Z_C_OTC_MNGDECLMAIL
  provider contract transactional_query
  as projection on Z_R_OTC_MNGDECLMAIL
{
  key Carrier,
  key CaName,
  key Email,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      Active
}
