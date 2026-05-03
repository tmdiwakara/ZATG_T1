@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Turnkey Tender Value'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_TurnkeyTenderValue
  as select from Z_I_CostTotalsExtPostings
{
  key objnr,
  key twaer,

      @Semantics.amount.currencyCode: 'twaer'
      ( sum(  wkg001)+
      sum(    wkg002)+
      sum(    wkg003)+
      sum(    wkg004)+
      sum(    wkg005)+
      sum(    wkg006)+
      sum(    wkg007)+
      sum(    wkg008)+
      sum(    wkg009)+
      sum(    wkg010)+
      sum(    wkg011)+
      sum(    wkg012)+
      sum(    wkg013)+
      sum(    wkg014)+
      sum(    wkg015)+
      sum(    wkg016) ) as TurnkeyTenderValue

}

where
      
      kstar >= '0040000000'
  and kstar <= '0040070000'
  and lednr =  '00'

group by
  objnr,
  twaer
