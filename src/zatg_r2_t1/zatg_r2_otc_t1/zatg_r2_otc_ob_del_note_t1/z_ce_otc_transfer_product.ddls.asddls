@EndUserText.label: 'Custom Entity for Print Delv Note'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_OTC_TRAN_PROD_PRINT'
@ObjectModel.semanticKey: [ 'PO' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}

define custom entity Z_CE_OTC_TRANSFER_PRODUCT
  with parameters
    PurchaseOrder : ebeln
{
  key PO : ebeln;
      FileStream    : abap.string;
      formtype: abap.char( 3 );
}
