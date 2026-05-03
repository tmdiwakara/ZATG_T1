/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_DC_MESSAGES                   -------------------------*
*CDS Description : Cipher Message Root View       -----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dubai Customs Messages Root View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_DC_MESSAGES 
  as select from z_i_otc_dc_messages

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
    _Cipher
    
    //_association_name // Make association public
}
