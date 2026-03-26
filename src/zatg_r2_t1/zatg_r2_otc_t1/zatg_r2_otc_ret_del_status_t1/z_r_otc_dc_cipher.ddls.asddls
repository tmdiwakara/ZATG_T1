/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_DC_CIPHER                   -------------------------*
*CDS Description : Cipher Message Root View       -----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cipher Message Root View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_DC_CIPHER 
  as select from z_i_otc_dc_cipher as Cipher
  composition [0..*] of z_i_otc_dc_messages as _Messages
{
    key Cipher.DeliveryDocument as DeliveryDocument,
    key Cipher.WricefNumber     as WricefNumber,
    key Cipher.SequenceNumber   as SequenceNumber,
    Cipher.CipherMsg            as CipherMsg,
    Cipher.TransactionType      as TransactionType,
    Cipher.SalesOrderNo         as SalesOrderNo,
    Cipher.EcomOrderNo          as EcomOrderNo,
    Cipher.ReturnOrderNo        as ReturnOrderNo,
    Cipher.EcomReturnSONo       as EcomReturnSONo,
    Cipher.IsInitial            as IsInitial,
    Cipher.CreatedBy            as CreatedBy,
    Cipher.CreatedOn            as CreatedOn,
    Cipher.CreatedAt            as CreatedAt,
    
    //association
    _Messages
}
