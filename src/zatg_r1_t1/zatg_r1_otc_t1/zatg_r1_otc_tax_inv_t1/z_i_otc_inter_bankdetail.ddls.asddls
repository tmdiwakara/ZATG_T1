@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Parameter Table Values'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_OTC_INTER_BANKDETAIL
  as select from Z_I_CA_PARAMETER
{
  cast(PropertyVal1 as bukrs) as CompanyCode
}
where
      RicefID      = 'OTC-F0001'
  and ActionCode   = 'INTER_BANKDETAILS'
  and PropName1    = 'COMPCODE'
  and PropertyVal1 is not initial
group by
  PropertyVal1
