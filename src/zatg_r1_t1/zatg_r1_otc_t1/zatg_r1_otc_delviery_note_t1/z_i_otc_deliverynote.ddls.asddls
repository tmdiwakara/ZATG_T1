@AbapCatalog.viewEnhancementCategory: [#NONE]
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AbapCatalog.sqlViewName: 'Z_I_OTC_DELIVERY'

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery Note Layout'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
    }

define view Z_I_OTC_DELIVERYNOTE
  as select distinct from I_DeliveryDocument        as likp

    inner join       I_DeliveryDocumentItem    as _lips on _lips.DeliveryDocument = likp.DeliveryDocument
    left outer join       I_Product                 as _mat  on _mat.Product = _lips.Material
    left outer join       I_BusinessPartnerCustomer as _kna1 on _kna1.Customer = likp.ShipToParty
{
  key likp.DeliveryDocument,
      likp.SalesOrganization,
      likp.ShippingPoint,
      likp.ShipToParty,
      likp.ActualGoodsMovementDate,
      _lips.DeliveryDocumentItem,        
      _lips.ReferenceSDDocument,
      _lips.Material,
      _lips.DeliveryDocumentItemText,      
      _lips.Batch,
      _lips.ActualDeliveryQuantity,
      _lips.DeliveryQuantityUnit,

      _mat.ProductStandardID,
      
      _kna1.AddressID
     

}
