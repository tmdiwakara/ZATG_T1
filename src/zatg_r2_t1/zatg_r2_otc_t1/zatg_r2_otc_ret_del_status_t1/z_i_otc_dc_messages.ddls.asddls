/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : z_i_otc_dc_messages                   -----------------------*
*CDS Description : Cipher Message Interface View       ------------------*
*------------------------------------------------------------------------*
*Created/Changed by   | ----Date------| Change#/Transport              --*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dubai Customs Response Messages'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_otc_dc_messages 
  as select from zotc_dc_messages 
  association to parent Z_R_OTC_DC_CIPHER as _Cipher on $projection.DeliveryDocument = _Cipher.DeliveryDocument
                                                     and $projection.WricefNumber    = _Cipher.WricefNumber
                                                     and $projection.SequenceNumber  = _Cipher.SequenceNumber

{
    key delivery         as DeliveryDocument,
    key wricef_no        as WricefNumber,
    key sequence_no      as SequenceNumber,
    key item_sequence_no as ItemSequenceNo,
    cipher_msg           as CipherMsg,
    message_status       as MessageStatus,
    response_code        as ResponseCode,
    response_description as ResponseDescription,
    reference            as Reference,
    created_by           as CreatedBy,
    created_on           as CreatedOn,
    created_at           as CreatedAt,
    // Associations
    _Cipher
}
