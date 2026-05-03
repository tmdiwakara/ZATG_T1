/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_RET_DELIVERY-----------------------------------------*
*CDS Description : Return Outbound Delivery---------------------*
*------------------------------------------------------------------------*
*Created/Changed by         | ----Date------| Change#/Transport--*
*Karthik M (TM6382)         |  20250702     | DS4K902348
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Return Outbound Delivery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
 }
define view entity Z_I_OTC_RET_DELIVERY
  as select distinct from I_DeliveryDocument
  association [1..*] to Z_I_SDDocPartners_T2         as _partners on  _partners.SDDocument = $projection.DeliveryDocument
  association [1..*] to Z_I_CA_PARAMETER             as _param    on  _param.ActionCode = 'DISPLAY'
                                                                  and _param.RicefID    = 'OTC-OB-I0016'
  association [1..*] to I_DeliveryDocumentItem       as _item     on  _item.DeliveryDocument = $projection.DeliveryDocument
  association [1..1] to Z_I_OTC_RET_DELIVERY_PRIOR   as _prodType on  _prodType.DeliveryDocument = $projection.DeliveryDocument
  association [1..1] to Z_I_RDPSLSDOCCOMPLETEPARTNER as _vbap     on  _vbap.SDDocument      = $projection.DeliveryDocument
                                                                  and _vbap.PartnerFunction = 'RC'

{
  key DeliveryDocument,
      SDDocumentCategory,
      DeliveryDocumentType,
      CreatedByUser,
      CreationDate,
      CreationTime,
      TransactionCurrency,
      CustomerGroup,
      _prodType.min_priority,
      _vbap.Customer,
      DeliveryPriority,
      /* Associations */
      _vbap,
      _partners,
      _param,
      ZZ1_FULLFILMENT_ID_DLH
}
