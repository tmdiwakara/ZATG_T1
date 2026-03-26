/*
*------------------------------------------------------------------------
* Spec ID          : OTC-OB-I0030
* Author           : Vignesh Jayabal - Rizing
* Func owner       : Ajai Kumar
* Date             : 14-07-2025
* TR Number        : DS4K902565
* Description      : Extended BD for adding filters
*------------------------------------------------------------------------
*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for Ecomm sales orders'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_ecomsalesorder
  as select from I_SalesOrder
{

  key SalesOrder,
      @Event.context.attribute: 'xsapsotype'
      SalesOrderType,
      _Item.Plant

}
where
  OverallSDDocumentRejectionSts <> 'C'
