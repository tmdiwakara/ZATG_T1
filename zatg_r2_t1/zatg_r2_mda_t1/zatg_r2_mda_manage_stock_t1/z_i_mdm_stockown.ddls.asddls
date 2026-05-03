@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for Manage stock ownership'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDM_STOCKOWN
  as select from zmda_stockown
  association [0..1] to Z_I_MDM_STOCKOWN_BRAND     as _BrandDt  on  $projection.BrandID = _BrandDt.Brand
  association [0..1] to Z_I_MDA_MATASSORT_VENNAME  as _VendorDt on  $projection.VendorNumber = _VendorDt.Supplier
  association [0..1] to Z_I_MDM_STOCKOWN_HIERVALID as _HierLev6 on  $projection.HierarchyLevel6Code = _HierLev6.Node
                                                                and $projection.HierarchyTopNode    = _HierLev6.HierId
{
  key zmathierlevl6        as HierarchyLevel6Code,
  key zhiertopnode         as HierarchyTopNode,
  key zbrandid             as BrandID,
  key zvendor              as VendorNumber,
  key zz1_stown_plt        as StockOwnershipType,
  key zbrandtype           as BrandType,
  key zlocation            as Location,
      _HierLev6.Ltext      as HierarchyLevel6Desc,

      //      zhierlev6desc        as HierarchyLevel6Desc,


      //      zbrandname    as BrandName,
      _BrandDt.BrandName   as BrandName,
      //_BrandDt.BrandType   as BrandType,
      //zbrandtype           as BrandType,
      //zlocation            as Location,

      _VendorDt.VendorName as VendorName,
      //      zvendorname        as VendorName,

      zcluster             as ClusterMapping,
      zfloormap            as FloorMapping,
      zidentifier          as RowIdentifier,
      zusername            as UserID,
      zdate                as CreatedDate,
      zvalidfrom           as ValidFrom,
      zvalidto             as ValidTo,
      zchgdate             as ChangedDate,
      zchguser             as ChangedUser
}
