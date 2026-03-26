@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment File Name Root View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}

define root view entity Z_R_RTR_PAYMNT_FILE 
    as select from Z_I_RTR_PAYMNT_FILE
{
  key BankName,
  key SequenceNumber,
      DataType,
      DataText,
      
      @Semantics.user.createdBy: true
      CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      CreatedAt,

      @Semantics.user.lastChangedBy: true
      LastChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt
}
