/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_RET_IMGURL_PARAM---------------------------------------*
*CDS Description : Root view for Return Order Image URL Parameters---------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Return Order Image URL Parameters'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_RET_IMGURL_PARAM
  as select from I_CustomerReturn               as CustomerReturn
    inner join   I_CustomerReturnItem           as CustomerReturnItem on CustomerReturnItem.CustomerReturn = CustomerReturn.CustomerReturn
    inner join   I_SDDocumentMultiLevelProcFlow as SubsequentDocument on  SubsequentDocument.SubsequentDocument          = CustomerReturnItem.CustomerReturn
                                                                      and SubsequentDocument.SubsequentDocumentItem      = CustomerReturnItem.CustomerReturnItem
                                                                      and SubsequentDocument.SubsequentDocumentCategory  = 'H'
                                                                      and SubsequentDocument.PrecedingDocumentCategory = 'C'
    inner join   I_SalesDocumentItem            as SalesDocumentItem  on  SalesDocumentItem.SalesDocument     = SubsequentDocument.PrecedingDocument
                                                                      and SalesDocumentItem.SalesDocumentItem = SubsequentDocument.PrecedingDocumentItem
    inner join   I_SalesDocument                as SalesDocument      on SalesDocument.SalesDocument = SalesDocumentItem.SalesDocument

  association [0..1] to Z_I_CA_PARAMETER as _parameter on  _parameter.RicefID      = 'EWM-IB-I0053-1'
                                                       and _parameter.ActionCode   = 'BRAND_VALIDATION'
                                                       and _parameter.PropName1    = 'ORDER_TYPE'
                                                       and _parameter.PropertyVal1 = SalesDocument.SalesDocumentType
                                                       and _parameter.PropName2    = 'BRAND'
{
  key   CustomerReturn.CustomerReturn,
  key   CustomerReturnItem.CustomerReturnItem,
        SalesDocument.SalesDocument,
        SalesDocumentItem.Product,
        SalesDocument.SalesDocumentType,
        SalesDocument.PurchaseOrderByCustomer,
        SalesDocumentItem._Product.ProductStandardID as UPCNumber,
        SalesDocumentItem._Plant.CountryCode,
        _parameter.PropertyVal2                      as Brand
}
