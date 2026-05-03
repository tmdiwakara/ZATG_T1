@EndUserText.label: 'Custom CDS entity for OBD form print'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_RTR_OBD_PRINT_FORM'
@ObjectModel.semanticKey: [ 'WCertNum' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}

define root custom entity Z_CE_RTR_PRINT_OBD_FORM
  with parameters
    DeliveryNumber : vbeln
{
  key WCertNum   : zwcertno;
      WVersion   : zwversion;
      FileStream : abap.string(0);
}
