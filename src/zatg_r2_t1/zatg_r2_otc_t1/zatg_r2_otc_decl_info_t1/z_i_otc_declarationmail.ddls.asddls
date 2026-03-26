/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_OTC_DECLARATIONMAIL   -----------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250716  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Declaration Emails'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #M,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DECLARATIONMAIL
  as select from zotcdeclemail
  association to parent Z_R_OTC_DECLARATIONMAIL_S as _DeclarationEmailAll on $projection.SingletonID = _DeclarationEmailAll.SingletonID
{
  key carrier as Carrier,
  key ca_name as CaName,
  key email as Email,
  created_by as CreatedBy,
  created_at as CreatedAt,
  last_changed_by as LastChangedBy,
  last_changed_at as LastChangedAt,
  active as Active,
  1 as SingletonID,
  _DeclarationEmailAll
  
}
