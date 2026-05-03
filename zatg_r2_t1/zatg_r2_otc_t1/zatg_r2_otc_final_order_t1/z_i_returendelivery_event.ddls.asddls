@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return Delivery Create'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RETURENDELIVERY_EVENT as select from I_DeliveryDocument
{
    key DeliveryDocument,
    SDDocumentCategory,
    DeliveryDocumentType,   
    IsBlockchainEnabled as BlockChain
 
}
