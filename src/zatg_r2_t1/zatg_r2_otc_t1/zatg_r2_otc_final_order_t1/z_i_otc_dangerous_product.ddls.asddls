@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for to get Dangerous /Non Goods'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DANGEROUS_PRODUCT 
as select distinct from I_DeliveryDocumentItem as _lips
  inner join I_DeliveryDocument as _likp
  on _likp.DeliveryDocument = _lips.DeliveryDocument
   left outer join Z_I_OTC_CHARCBASIC as _ausp
    on _ausp.ClfnObjectID = lpad(_lips.Material, 18, '0')  // pad MATNR to 18 digits
   and _ausp.ClassType = '001'
   and _ausp.CharcInternalID = '0000000898'
  left outer join Z_I_ZMDM_MARA_UDA as _mda_mara
   on _mda_mara.Zvarmat = _lips.Material
   and _mda_mara.Vkorg  = _likp.SalesOrganization
   and _mda_mara.Vtweg = '20'
   and _mda_mara.Zudaid = '000067'
   and _mda_mara.Werks = _lips.Plant
  left outer join Z_I_MDA_VALUEID as _mda_valueid
  on _mda_valueid.Zudaid = _mda_mara.Zudaid 
  and _mda_valueid.ZudaValueid = '000001'
{
  key _lips.DeliveryDocument,
  key _lips.Material,
      case
        when _ausp.CharcValue = 'YES' then 'DG'
        when _ausp.CharcValue = 'NO'  then 'NDG'
        when _mda_valueid.ZudaValueid = '000001' then 'FUR'
        else ''
      end as ProductType

}
