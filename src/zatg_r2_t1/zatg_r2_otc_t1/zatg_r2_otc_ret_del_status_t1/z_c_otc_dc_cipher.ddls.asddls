/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_DC_CIPHER                   -------------------------*
*CDS Description : Cipher Message Consumption View-----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cipher Message Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_DC_CIPHER 
  provider contract transactional_query
  as projection on Z_R_OTC_DC_CIPHER
{
    key DeliveryDocument,
    key WricefNumber,
    key SequenceNumber,
    CipherMsg,
    TransactionType,
    CreatedBy,
    CreatedOn,
    CreatedAt,
    
    //association
    _Messages : redirected to composition child Z_C_OTC_DC_MESSAGES
}
