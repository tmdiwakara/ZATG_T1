/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_PTP_STO  ------------------------------------------------*
*CDS Description : Stock Transport Order Root View ----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251021     | DS4K905788       --*
*Description : Root view for STO mass upload/download -------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'Purchase Info Record Root View'
@Metadata.allowExtensions: true
define root view entity Z_I_PTP_PURCHINFO
  as select from I_PurchasingInfoRecordApi01 as InfoRecord
    association [0..*] to I_PurgInfoRecdOrgPlntDataApi01 as _PurgInfoRecdOrgPlntDataApi01
      on $projection.PurchasingInfoRecord = _PurgInfoRecdOrgPlntDataApi01.PurchasingInfoRecord
{
  key InfoRecord.PurchasingInfoRecord                            as PurchasingInfoRecord,
  key InfoRecord.Supplier                                        as Supplier,
  key InfoRecord.Material                                        as Material,
  key _PurgInfoRecdOrgPlntDataApi01.Plant                        as Plant,
  key _PurgInfoRecdOrgPlntDataApi01.PurchasingOrganization       as PurchasingOrganization,
  key _PurgInfoRecdOrgPlntDataApi01.PurchasingGroup              as PurchasingGroup,
      _PurgInfoRecdOrgPlntDataApi01.PurchasingInfoRecordCategory as PurchasingInfoRecordCategory,
      @Semantics.amount: { currencyCode: 'Currency' }
      _PurgInfoRecdOrgPlntDataApi01.NetPriceAmount               as NetPriceAmount,
      @Semantics.quantity: { unitOfMeasure: 'PurchaseOrderPriceUnit' }
      _PurgInfoRecdOrgPlntDataApi01.MaterialPriceUnitQty         as NetPriceQuantity,
      _PurgInfoRecdOrgPlntDataApi01.Currency                     as Currency,
      _PurgInfoRecdOrgPlntDataApi01.PurchaseOrderPriceUnit       as PurchaseOrderPriceUnit,
      
      InfoRecord.SuplrCertOriginClassfctnNumber as atiVPN,
      InfoRecord.SupplierMaterialNumber as SupplierVPN
}
where InfoRecord.IsDeleted <> 'X'
