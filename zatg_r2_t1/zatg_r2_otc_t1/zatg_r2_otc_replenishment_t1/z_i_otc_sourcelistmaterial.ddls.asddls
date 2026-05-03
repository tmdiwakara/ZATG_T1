@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Source List Create Materials'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_OTC_SOURCELISTMATERIAL
  as select from    I_Product             as _mara
    inner join      I_ProductPlantBasic   as _marc            on _mara.Product = _marc.Product

    inner join      Z_I_RET_WRFMATGRPPROD as _WRF_MATGRP_PROD on  _mara.Product               = _WRF_MATGRP_PROD.Matnr
                                                              and _WRF_MATGRP_PROD.Deleteflag is initial
  //inner join      Z_I_MDM_STOCKOWN_HIERNODE as _hirenode        on _WRF_MATGRP_PROD.HierId = _hirenode.HierId

    left outer join I_Plant               as _Plant           on _Plant.PlantCategory = 'B'
  //    left outer join I_Plant                   as _PlantB          on  _PlantB.PlantCategory      = 'A'
  //                                                                  and _Plant.DistributionChannel = '20'
  //    left outer join Z_I_RET_WRFMATGRPPROD     as _WRF_MATGRP_PROD on _mara.Product = _WRF_MATGRP_PROD.Matnr
  //    left outer join Z_I_MDM_STOCKOWN_HIERNODE as _hirenode        on _WRF_MATGRP_PROD.HierId = _hirenode.HierId
{
  key       _mara.Product,
  key       _mara.Brand,
  key       _marc.Plant,
  key       _WRF_MATGRP_PROD.Hiernode2 as HierNode2,
  key       _WRF_MATGRP_PROD.Hiernode6 as HierNode6,
            //key    _hirenode.HierId           as HierId,
  key       _WRF_MATGRP_PROD.HierId    as HierId,
            @ObjectModel.text.element: ['SupplyingName']
  key       _Plant.Plant               as SupplyingDC,
            _Plant.PlantName           as SupplyingName

            //      _PlantB.PlantName          as DigitalTradingLoc,
            //      _WRF_MATGRP_PROD.Hiernode2 as HierNode2,
            //      _WRF_MATGRP_PROD.Hiernode6 as HierNode6,
            //      _hirenode.HierId           as HierId
}
where
  _mara.Brand is not initial
