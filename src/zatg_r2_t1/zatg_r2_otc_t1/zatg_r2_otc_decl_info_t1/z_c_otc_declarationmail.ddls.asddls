/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_OTC_DECLARATIONMAIL   -----------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250716  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Maintain Declaration Emails'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #M,
    dataClass: #MIXED
}
define view entity Z_C_OTC_DECLARATIONMAIL
  as projection on Z_I_OTC_DECLARATIONMAIL
{
  key Carrier,
  key CaName,
  key Email,
  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt,
  Active,
  @Consumption.hidden: true
  SingletonID,
  _DeclarationEmailAll : redirected to parent Z_C_OTC_DECLARATIONMAIL_S
  
}
