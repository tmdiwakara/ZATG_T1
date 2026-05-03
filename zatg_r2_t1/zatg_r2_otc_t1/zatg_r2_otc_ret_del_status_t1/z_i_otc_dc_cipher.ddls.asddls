/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_DC_CIPHER                   -------------------------*
*CDS Description : Dubai Customs Cipher Message   -----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dubai Customs Cipher Message'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_otc_dc_cipher
  as select from zotc_dc_cipher
{
    key delivery         as DeliveryDocument,
    key wricef_no        as WricefNumber,
    key sequence_no      as SequenceNumber,
    cipher_msg           as CipherMsg,
    transactiontype      as TransactionType,
    salesorder_no        as SalesOrderNo,
    ecomso_no            as EcomOrderNo,
    returnorder_no       as ReturnOrderNo,
    ecomreturnso_no      as EcomReturnSONo,
    is_initial           as IsInitial,
    created_by           as CreatedBy,
    created_on           as CreatedOn,
    created_at           as CreatedAt
}
