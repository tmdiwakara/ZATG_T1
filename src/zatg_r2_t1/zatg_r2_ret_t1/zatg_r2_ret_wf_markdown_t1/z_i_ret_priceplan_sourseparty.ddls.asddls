@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for pick source party data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RET_PRICEPLAN_SOURSEPARTY
  as select from zotc_source_prty
{
  key webcod             as Webcod,
  key region             as Region,
  key source             as Source,
      soutyp             as Soutyp,
      prioty             as Prioty,
      conwks             as Conwks,
      createdby          as Createdby,
      createddate        as Createddate,
      lastchangedby      as Lastchangedby,
      lastchangedat      as Lastchangedat,
      locallastchangedat as Locallastchangedat
}
