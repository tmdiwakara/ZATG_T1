@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Doc Stock Details CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_MATDOC
  as select distinct from Z_I_PTP_STK_MATERIALDOC as Matdoc

    inner join            Z_I_CA_PARAMETER        as Param_Plant        on(
             Param_Plant.PropertyVal1 = Matdoc.Plant
           )

    inner join            Z_I_CA_PARAMETER        as Param_Stown        on(
             Param_Stown.PropertyVal1 = Matdoc.Zz1StownPlt
           )

    inner join            Z_I_CA_PARAMETER        as Param_MaterialType on(
      Param_MaterialType.PropertyVal1 = Matdoc.MaterialType
    )

    inner join            Z_I_CA_PARAMETER        as Param_SplStock     on(
          Param_SplStock.PropertyVal1 = Matdoc.SpecialStockType
        )

{
  key Matdoc.MaterialDocument,
  key Matdoc.MaterialDocumentItem,
  key Matdoc.Vendor,
      Matdoc.Material,
      Matdoc.Plant,
      Matdoc.GoodsMovementType,
      Matdoc.SpecialStockType,
      Matdoc.CreateDateTime,
      Matdoc.RAPModifyfield,
      //Matdoc.Vendor,
      Matdoc.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.InTransitQty,
      Matdoc.ThresholdQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.PutAwayStk,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.StockOnHand,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.NonSellableQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.TsfReservedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.TsfExpectedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.RtvQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Matdoc.CustomerResv,
      Matdoc.CrossListKuwait,
      Matdoc.CrossListSaudi,
      Matdoc.RefNo1,
      Matdoc.RefNo2,
      Matdoc.LocType,
      Matdoc.MaterialType,
      Matdoc.Zz1StownPlt,
      Matdoc._Plants
}
where
  (
        Param_Plant.PropName1        = 'PLANT'
    and Param_Plant.RicefID          = 'PTP-OB-I0024'
    and Param_Stown.PropName1        = 'ZZ1_STOWN_PLT'
    and Param_Stown.RicefID          = 'PTP-OB-I0024'
    and Param_MaterialType.RicefID   = 'PTP-OB-I0024'
    and Param_MaterialType.PropName1 = 'MTART'
    and Param_SplStock.RicefID       = 'PTP-OB-I0024'
    and Param_SplStock.PropName1     = 'SOBKZ'
  )
