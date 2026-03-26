/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_DC_MESSAGES                   -------------------------*
*CDS Description : Cipher Message Consumption View-----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dubai Customs Messages Consumption view'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_C_OTC_DC_MESSAGES 
  as projection on z_i_otc_dc_messages
{
    key DeliveryDocument,
    key WricefNumber,
    key SequenceNumber,
    key ItemSequenceNo,
    CipherMsg,
    MessageStatus,
    ResponseCode,
    ResponseDescription,
    Reference,
    CreatedBy,
    CreatedOn,
    CreatedAt,
    
    /* Associations */
    _Cipher : redirected to parent Z_C_OTC_DC_CIPHER  
}
