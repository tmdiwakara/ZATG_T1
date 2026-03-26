@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment File Name Interface view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}

define view entity Z_I_RTR_PAYMNT_FILE 
    as select from zrtr_pymnt_file
{
        @EndUserText.label: 'Bank Name'
    key bank_key        as BankName,
        @EndUserText.label: 'Sequence Number'
    key file_seq_no     as SequenceNumber,
    key channel,
        @EndUserText.label: 'Data Type'
        type            as DataType,
        @EndUserText.label: 'Data Text'
        text            as DataText,
        created_by      as CreatedBy,
        created_at      as CreatedAt,
        last_changed_by as LastChangedBy,
        last_changed_at as LastChangedAt
}
