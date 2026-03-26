@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Delivery Document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_OTC_WAR_CERT_DELVFRM
  as select distinct from I_DeliveryDocument             as _delVdoc
    left outer join       I_CompanyCode                  as _cocode      on _cocode.CompanyCode = _delVdoc.SalesOrganization
    left outer join       I_Customer                     as _customer    on _customer.Customer = _delVdoc.SoldToParty
    left outer join       I_DeliveryDocumentItem         as _delvdocitem on  _delvdocitem.DeliveryDocument     = _delVdoc.DeliveryDocument
                                                                         and _delvdocitem.DeliveryDocumentItem = '000010'
    left outer join       I_SDDocumentMultiLevelProcFlow as _docflow     on  _docflow.SubsequentDocument     = _delvdocitem.DeliveryDocument
                                                                         and _docflow.SubsequentDocumentItem = _delvdocitem.DeliveryDocumentItem
    left outer join       I_SalesDocument                as _vbkd        on _docflow.PrecedingDocument = _vbkd.SalesDocument
  //                                                                         and _vbkd.SDDocumentCategory   = 'B'
    left outer join       I_ProductPlantBasic            as _PLANT       on  _PLANT.Plant   = _delvdocitem.Plant
                                                                         and _PLANT.Product = _delvdocitem.Product
    left outer join       I_ProfitCenterText             as _profittext  on  _profittext.ProfitCenter = _PLANT.ProfitCenter
                                                                         and _profittext.Language     = 'E'

{
  key _delVdoc.DeliveryDocument,
      _delVdoc.SalesOrganization,
      _customer.CustomerName,
      _cocode.CompanyCodeName,
      _docflow.PrecedingDocument as ReferenceDocumentNumber,
      _vbkd.PurchaseOrderByCustomer,
      _delvdocitem.Product,
      _profittext.ProfitCenter,
      _profittext.ProfitCenterName
}
