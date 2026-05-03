@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Phy Inv Header snapshot'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RET_PHYSINVTORYINV_HEADER
  as select from    I_PhysInvtryDocHeader
    left outer join I_Plant                             on I_PhysInvtryDocHeader.Plant = I_Plant.Plant
    left outer join Z_I_RET_INV_LINE_COUNT as itemcount on  itemcount.PhysicalInventoryDocument = I_PhysInvtryDocHeader.PhysicalInventoryDocument
                                                        and itemcount.FiscalYear                = I_PhysInvtryDocHeader.FiscalYear
{
  key I_PhysInvtryDocHeader.PhysicalInventoryDocument                                           as PHYINV_DOC, // Physical Inventory Document
      I_PhysInvtryDocHeader.FiscalYear                                                          as FiscalYear,
      I_PhysInvtryDocHeader.Plant                                                               as STORE_ID, // Plant
      I_Plant.PlantName                                                                         as STORE_NAME,  // Plant Name
      I_Plant.PlantName                                                                         as DESCRIPTION, // Description
      I_PhysInvtryDocHeader.PhysInventoryPlannedCountDate                                       as SCHEDULE_DATE, // Planned Count Date
      cast('DUMMY' as abap.char(5))                                                             as TYPE,          // Dummy Field
      case
      when I_PhysInvtryDocHeader.PhysicalInventoryCountStatus = '' then 1
       when I_PhysInvtryDocHeader.PhysicalInventoryCountStatus = 'X' then 2
      //    else ''
       end                                                                                      as STATUS,
      cast(' ' as abap.dats(8))                                                                 as START_TIME,
      cast(' ' as abap.dats(8))                                                                 as UPDATE_DATE_TIME,
      I_PhysInvtryDocHeader.StorageLocation                                                     as STORAGELOCATION,
      I_PhysInvtryDocHeader.PhysInventoryReferenceNumber                                        as STOCK_COUNT_ID, //INVREFNUM,

      //            concat(
      //            concat(I_PhysInvtryDocHeader.Plant, I_Plant.PlantName),
      //            I_PhysInvtryDocHeader.PhysInventoryPlannedCountDate
      //            )                                                   as PRODUCT_GROUP_SCHEDULE_ID,
      concat(I_PhysInvtryDocHeader.Plant, I_PhysInvtryDocHeader.PhysInventoryPlannedCountDate ) as PRODUCT_GROUP_SCHEDULE_ID,
      itemcount.LineItemCount                                                                   as TOTAL_ITEM_COUNT

}
group by
  I_PhysInvtryDocHeader.PhysicalInventoryDocument,
  I_PhysInvtryDocHeader.FiscalYear,
  I_PhysInvtryDocHeader.Plant,
  I_Plant.PlantName,
  I_PhysInvtryDocHeader.PhysInventoryPlannedCountDate,
  I_PhysInvtryDocHeader.StorageLocation,
  I_PhysInvtryDocHeader.PhysicalInventoryCountStatus,
  I_PhysInvtryDocHeader.PhysInventoryReferenceNumber,
  itemcount.LineItemCount
