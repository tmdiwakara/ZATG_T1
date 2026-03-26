@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery Document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_DELIVERYDOCUMENT
  as select distinct from I_DeliveryDocument       as Header

    inner join            I_DeliveryDocumentItem   as Item                on(
                     Item.DeliveryDocument = Header.DeliveryDocument
                   )

    left outer join       Z_R_OTC_THRSHLD_QTY      as Threshold           on(
                Threshold.Article = Item.Material
              )

    inner join            Z_I_PTP_MARC_EXT         as MaterialPlant       on(
            MaterialPlant.Matnr = Item.Material
            and Item.Plant      = MaterialPlant.Werks
          )

    left outer join       Z_I_PTP_CDS_MKOL         as SpecialStock        on(
             SpecialStock.matnr     = Item.Material
             and SpecialStock.werks = Item.Plant
           )

    left outer join       Z_I_PTP_STK_PUTAWAY      as PutAway             on(
                  PutAway.matnr     = Item.Material
                  and PutAway.werks = Item.Plant
                  and PutAway.lifnr = SpecialStock.lifnr
                )

    left outer join       Z_I_PTP_STK_ONHAND       as SpecialStock_OnHand on(
      SpecialStock_OnHand.matnr     = Item.Material
      and SpecialStock_OnHand.werks = Item.Plant
      and SpecialStock_OnHand.lifnr = SpecialStock.lifnr
    )

    left outer join       Z_I_PTP_STK_NONSELL      as NonSellable         on(
              NonSellable.matnr     = Item.Material
              and NonSellable.werks = Item.Plant
              and NonSellable.lifnr = SpecialStock.lifnr
            )

    left outer join       Z_I_PTP_STK_RESRV        as Reserve             on(
                  Reserve.DeliveryDocument         = Header.DeliveryDocument
                  and Reserve.DeliveryDocumentItem = Item.DeliveryDocumentItem
                  and Reserve.Material             = Item.Material
                  and Reserve.Plant                = Item.Plant
                  and Reserve.StoreVendor          = Item.ZZ1_VENDOR_DLI //Added as part of FUT Defect#559 on 17.09.2025 by Zuber
                )

    left outer join       Z_I_PTP_STK_EXPECTED     as Expected            on(
                 Expected.DeliveryDocument         = Header.DeliveryDocument
                 and Expected.DeliveryDocumentItem = Item.DeliveryDocumentItem
                 and Expected.Material             = Item.Material
                 and Expected.Plant                = Header.ReceivingPlant
                 and Expected.StoreVendor          = Item.ZZ1_VENDOR_DLI //Added as part of FUT Defect#559 on 17.09.2025 by Zuber
               )

    left outer join       Z_I_PTP_STK_RTV_QTY      as Returned            on(
                 Returned.DeliveryDocument         = Header.DeliveryDocument
                 and Returned.DeliveryDocumentItem = Item.DeliveryDocumentItem
                 and Returned.Material             = Item.Material
                 and Returned.Plant                = Item.Plant
                 and Returned.ShipToParty          = Header.ShipToParty //Added as part of FUT Defect#559 on 17.09.2025 by Zuber
               )

    left outer join       Z_I_PTP_STK_CUST_QTY     as Customer_Qty        on(
             Customer_Qty.DeliveryDocument         = Header.DeliveryDocument
             and Customer_Qty.DeliveryDocumentItem = Item.DeliveryDocumentItem
             and Customer_Qty.Material             = Item.Material
             and Customer_Qty.Plant                = Item.Plant
           )

  //Begin of Addition as part of FUT Defect#559 on 17.09.2025 by Zuber

    left outer join       I_Plant                  as Plants              on(
                   Plants.Plant = Item.Plant
                 )

    left outer join       Z_I_PTP_CROSSLIST_KUWAIT as CrossList_K         on(
              CrossList_K.Matnr     = Item.Material
              and CrossList_K.Werks = Item.Plant
              and CrossList_K.Vkorg = Plants.SalesOrganization
            )

    left outer join       Z_I_PTP_CROSSLIST_SAUDI  as CrossList_S         on(
              CrossList_S.Matnr     = Item.Material
              and CrossList_S.Werks = Item.Plant
              and CrossList_S.Vkorg = Plants.SalesOrganization
            )

    left outer join       Z_I_PTP_REFERENCE_1      as Ref1                on(
                     Ref1.Matnr     = Item.Material
                     and Ref1.Werks = Item.Plant
                     and Ref1.Vkorg = Plants.SalesOrganization
                   )

    left outer join       Z_I_PTP_REFERENCE_2      as Ref2                on(
                     Ref2.Matnr     = Item.Material
                     and Ref2.Werks = Item.Plant
                     and Ref2.Vkorg = Plants.SalesOrganization
                   )

  //End of Addition as part of FUT Defect#559 on 17.09.2025 by Zuber

  association [1..*] to Z_I_PTP_PLANTS as _Plants on _Plants.Matnr = Item.Material
{
  key Header.DeliveryDocument,
  key Item.DeliveryDocumentItem,
      Header.DeliveryDocumentType,
      Item.Material,
      Item.Plant,
      Item.MaterialTypePrimary                     as MaterialType,
      Item.GoodsMovementType,
      Item.InventorySpecialStockType               as SpecialStockType,
      concat(Item.CreationDate, Item.CreationTime) as CreateDateTime,
      ''                                           as RAPModifyfield,
      SpecialStock.lifnr                           as Vendor,
      SpecialStock.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialPlant.Trame                          as InTransitQty,
      Threshold.ThresholdQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      PutAway.slabs                                as PutAwayStk,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      SpecialStock_OnHand.Stock_On_Hand            as StockOnHand,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      NonSellable.Non_Sellable_Qty                 as NonSellableQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Reserve.TSF_RESERVED_QTY                     as TsfReservedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Expected.TSF_EXPECTED_QTY                    as TsfExpectedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Returned.RTV_QTY                             as RtvQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      Customer_Qty.CUSTOMER_RESV_QTY               as CustomerResv,

      //Begin of Changes as part of FUT Defect#559 on 17.09.2025 by Zuber Khan
      //''                                           as CrossListKuwait,
      //''                                           as CrossListSaudi,
      //''                                           as RefNo1,
      //''                                           as RefNo2,

      case
      when CrossList_K.ZudaValueid = '000001' then 'N'
      when CrossList_K.ZudaValueid = '000002' then 'Y'
      else ''
      end                                          as CrossListKuwait,

      case
      when CrossList_S.ZudaValueid = '000001' then 'N'
      when CrossList_S.ZudaValueid = '000002' then 'Y'
      else ''
      end                                          as CrossListSaudi,

      case
      when Ref1.ZudaValueid = '000001' then 'N'
      when Ref1.ZudaValueid = '000002' then 'Y'
      else ''
      end                                          as RefNo1,

      case
      when Ref2.ZudaValueid = '000001' then 'N'
      when Ref2.ZudaValueid = '000002' then 'Y'
      else ''
      end                                          as RefNo2,

      case
        when Plants.PlantCategory = 'A' then 'S'
        when Plants.PlantCategory = 'B' then 'W'
        else ' '
      end                                          as LocType,

      MaterialPlant.Zz1StownPlt,
      //End of Changes as part of FUT Defect#559 on 17.09.2025 by Zuber Khan

      _Plants

}
