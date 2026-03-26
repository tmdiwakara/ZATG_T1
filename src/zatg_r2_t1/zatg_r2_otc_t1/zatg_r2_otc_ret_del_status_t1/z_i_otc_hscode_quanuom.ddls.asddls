/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_HSCODE_QUANUOM               ------------------------*
*CDS Description : Integration view for HS Code and Quantity UOM  -------*
*------------------------------------------------------------------------*
*Created/Changed by   | ----Date------| Change#/Transport              --*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HS Code and Quantity UOM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_HSCODE_QUANUOM 
  as select distinct from I_DeliveryDocumentItem as _lips
  inner join I_Plant as _t001w
  on _lips.Plant = _t001w.Plant
  inner join Z_I_PRODUCTTRDCLASSFCTN_T2 as _prdclfn
  on _lips.Material = _prdclfn.Product
  and _prdclfn.TrdClassfctnNmbrSchm = _t001w.CountryCode
  and _prdclfn.ValidityStartDate    <= $session.system_date
  and _prdclfn.ValidityEndDate      >= $session.system_date
  left outer join Z_I_TrdClassfctnNmbr_T2 as _clfnumb
  on _prdclfn.TrdClassfctnNmbrSchm = _clfnumb.TrdClassfctnNmbrSchmCntnt
  and _prdclfn.TrdClassfctnNmbr = _clfnumb.TrdClassfctnNmbr
  
{
    key _lips.DeliveryDocument,
    key _lips.DeliveryDocumentItem,
        _lips.Material,
        _prdclfn.TrdClassfctnNmbr as CustomHSCode,
        _clfnumb.CustomsUnitOfMeasure as DeliveryQuantityUnit
}
