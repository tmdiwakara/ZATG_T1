@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for warranty cert items version'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define view entity Z_C_OTC_WAR_CERT_ITEM_VERS 
as projection on Z_I_OTC_WAR_CERT_ITEM_VERS
{
    key WcertNo,
    key Version,
    key DelNo,
    key Item,
    Version_2,
    DelNo_2,
    DelItemNo,
    WarrantyType,
    WarrantyMonths,
    WarrantySdate,
    WarrantyEdate,
    _deliItem._Product.ProductStandardID as UnitOrModel,
    _deliItem._Product._Text[ 1:Language = $session.system_language ].ProductName as Description,
     @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
    _deliItem.ActualDeliveryQuantity as Qty,
    _deliItem._Product._BrandText[1:Language = $session.system_language].BrandName as BrandId,
    _deliItem._DeliveryDocument.ActualGoodsMovementDate as DateOfDelivery,
    _deliItem.DeliveryQuantityUnit,
    _deliItem._Product.Product as Product,
    _deliItem._Product.ProductOldID as ProductOldID,
    /* Associations */
    _Head : redirected to parent Z_C_OTC_WAR_CERT_VERS
    
}
