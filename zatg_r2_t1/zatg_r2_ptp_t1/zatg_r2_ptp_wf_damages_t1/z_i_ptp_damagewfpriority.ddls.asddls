@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Priority'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #MASTER
@ObjectModel.usageType.sizeCategory: #M

define view entity Z_I_PTP_DAMAGEWFPRIORITY
  as select from Z_I_CA_PARAMETER
{
  PropertyVal1  as Priority,
  PropertyDesc1 as Description,
  1             as IndexNo
}
where
      RicefID      = 'PTP-W0011'
  and ActionCode   = 'VALUE_LIST'
  and PropName1    = 'PRIORITY'
  and PropertyVal1 is not initial

union select from Z_I_CA_PARAMETER
{
  PropertyVal2  as Priority,
  PropertyDesc2 as Description,
  2             as IndexNo
}
where
      RicefID      = 'PTP-W0011'
  and ActionCode   = 'VALUE_LIST'
  and PropName2    = 'PRIORITY'
  and PropertyVal2 is not initial

union select from Z_I_CA_PARAMETER
{
  PropertyVal3  as Priority,
  PropertyDesc3 as Description,
  3             as IndexNo
}
where
      RicefID      = 'PTP-W0011'
  and ActionCode   = 'VALUE_LIST'
  and PropName3    = 'PRIORITY'
  and PropertyVal3 is not initial

union select from Z_I_CA_PARAMETER
{
  PropertyVal4  as Priority,
  PropertyDesc4 as Description,
  4             as IndexNo
}
where
      RicefID      = 'PTP-W0011'
  and ActionCode   = 'VALUE_LIST'
  and PropName4    = 'PRIORITY'
  and PropertyVal4 is not initial

union select from Z_I_CA_PARAMETER
{
  PropertyVal5  as Priority,
  PropertyDesc5 as Description,
  5             as IndexNo
}
where
      RicefID      = 'PTP-W0011'
  and ActionCode   = 'VALUE_LIST'
  and PropName5    = 'PRIORITY'
  and PropertyVal5 is not initial
