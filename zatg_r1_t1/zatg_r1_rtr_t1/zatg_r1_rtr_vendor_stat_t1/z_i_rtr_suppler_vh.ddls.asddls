/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLER_VH-------------------------------*
*CDS Description : Value help for Supplier-------------------*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250805  | DS4K903640 ----------------*
*Description : Value help for Supplier                    ---*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Supplier'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_SUPPLER_VH
  as select from I_Supplier as Supplier
{
      @EndUserText.label: 'Account Number'
  key Supplier,
      @EndUserText.label: 'Account Name'
      SupplierName

}
