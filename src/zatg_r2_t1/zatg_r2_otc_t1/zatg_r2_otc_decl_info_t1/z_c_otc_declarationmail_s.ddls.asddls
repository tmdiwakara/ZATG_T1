/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_OTC_DECLARATIONMAIL_S   ---------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250716  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Maintain Declaration Emails Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #M,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_DECLARATIONMAIL_S
  provider contract transactional_query
  as projection on Z_R_OTC_DECLARATIONMAIL_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _DeclarationEmails : redirected to composition child Z_C_OTC_DECLARATIONMAIL
  
}
