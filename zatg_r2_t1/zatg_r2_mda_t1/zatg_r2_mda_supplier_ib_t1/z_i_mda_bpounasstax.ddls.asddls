@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass Vendor Portal Tax ID'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

//Assumption only 1 Tax entry
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity Z_I_MDA_BPOunassTax
  as select from I_Businesspartnertaxnumber as Tax
{
  key BusinessPartner,
      BPTaxType,
      BPTaxNumber
}
