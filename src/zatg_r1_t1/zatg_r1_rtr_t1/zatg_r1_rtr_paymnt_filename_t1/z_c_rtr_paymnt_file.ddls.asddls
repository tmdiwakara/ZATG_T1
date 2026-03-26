@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment File Name Projection View'
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_C_RTR_PAYMNT_FILE
    provider contract transactional_query
    as projection on Z_R_RTR_PAYMNT_FILE
    
{
  key BankName,
  key SequenceNumber,
      DataType,
      DataText,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
