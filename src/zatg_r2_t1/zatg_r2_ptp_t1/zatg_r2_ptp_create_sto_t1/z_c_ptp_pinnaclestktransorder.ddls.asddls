@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Stock Transfer Order'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PTP_PinnacleStkTransOrder as select distinct from Z_I_PTP_PinnacleStkTransOrder
{
    key StockTransferOrderNo,
    key StockTransferOrderItemNo,
    Material,
    SupplyingPlant,
    ReceivingPlant,
    StorageLocation,
    POType,
    Brand,
    PurOrg,
    Gender,
    MaterialHierarchyCategory,
    MaterialDescription,
    cast(concat(Material, Colour) as abap.char(255)) as ProductImgName,
    Colour,
    ColorSize,
    Season,
    Class,
    COO,
    CreatedBy,
    CreatedDate,
    StudioIssuanceDate,
    StudioReceivedDate
}
