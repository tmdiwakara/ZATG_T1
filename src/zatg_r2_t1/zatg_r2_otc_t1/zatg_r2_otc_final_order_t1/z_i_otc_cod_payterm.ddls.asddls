@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for COD&Paymentterm'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_COD_PAYTERM as select from I_SalesDocument as vbak
left outer join Z_I_OTC_ORDPAYMNT as OrdPaymnt
on vbak.SalesDocument = OrdPaymnt.SalesOrder
{
    key vbak.SalesDocument,
       
// COD Amount (if exists, else 0)
    case
      when OrdPaymnt.TranscnType = 'CREATE'
       and ( OrdPaymnt.PaymentType = 'CASHOD' or OrdPaymnt.PaymentType = 'COD' )
      then cast( OrdPaymnt.Amount as abap.dec(15,2) )
      else cast( 0 as abap.dec(15,2) )
    end as CODAmount,
    
     case
      when OrdPaymnt.TranscnType = 'CREATE'
      then OrdPaymnt.PaymentType
      end as PaymentTypes
    
    
    
    
}
