@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PHy Inv Count details snapshot'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RET_PHYINV_COUNT_DETAILS
  as select from    Z_I_RET_PHYSINVTORYINV_HEADER as header
    left outer join I_PhysInvtryDocItem           as item     on item.PhysicalInventoryDocument = header.PHYINV_DOC
    left outer join I_ProductText                 as prodtext on  prodtext.Product  = item.Material
                                                              and prodtext.Language = $session.system_language
    left outer join I_ProductUnitOfMeasureEAN     as UOM      on UOM.Product = item.Material
{
  key header.PHYINV_DOC     as STOCK_ID,
      header.STORE_ID,
      header.STORE_NAME,
      header.SCHEDULE_DATE,
      header.STATUS,
      item.Material         as MATERIAL,
      prodtext.ProductName  as MATERIAL_DESCRIPTION,
      prodtext.Product      as SUPPLIERMATERIALNUMBER,
      item.Material         as ITEM_ID,
      UOM.ProductStandardID as BARCODE,


      case
       when item.Batch is not null and item.Batch <> ''
       then item.Batch
       else ''
      end                   as BATCH
}

group by
  header.PHYINV_DOC,
  header.STORE_ID,
  header.STORE_NAME,
  header.SCHEDULE_DATE,
  header.STATUS,
  item.Material,
  prodtext.ProductName,
  prodtext.Product,
  UOM.ProductStandardID,
  item.Batch
