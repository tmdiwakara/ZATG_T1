@EndUserText.label: 'Form Input'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_OTC_WAR_CERT_PDF'
@ObjectModel.semanticKey: [ 'WCertNum' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}
define root custom entity Z_CE_OTC_PRINT_WAR_CERT_FORM
  with parameters
    WCertNo : zwcertno,
    Version : zwversion,
    WcertDate: zwcertstring,
    ProjectName: zwcertstring,
    Location : zwcertstring,
    Consultant : zwcertstring,
    MainContract : zwcertstring,
    SubContract : zwcertstring,
    OurRef : zwcertstring,
    RequiredText : zwcertstring,
    WarrantyType : zwcertstring,
    WarrantySdate : zwcertstring,
    WarrantyEdate  : zwcertstring,
    WarrantyMonths : zwcertstring,
    AdditionalText : zwcertstring
{
  key WCertNum    : zwcertno;
      WVersion : zwversion;
      FileStream : abap.string(0);
}
