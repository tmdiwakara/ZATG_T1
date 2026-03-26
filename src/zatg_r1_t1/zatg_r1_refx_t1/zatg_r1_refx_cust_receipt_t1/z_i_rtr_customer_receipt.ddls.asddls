/*-----------------------------------------------------------*
*CDS-View Interface View for Customer Receipt----------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_CUSTOMER_RECEIPT-------------------------*
*CDS Description : Customer Receipt--------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Tharindu Jayawardana (TM6847)  |  20250602  | DS4K901387----*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR-RE-F001 Customer Receipt Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_Customer_Receipt
  as select distinct from  I_JournalEntry             as bkpf
    inner join             I_OperationalAcctgDocItem  as bseg        on(
             bkpf.CompanyCode            = bseg.CompanyCode
             and bkpf.FiscalYear         = bseg.FiscalYear
             and bkpf.AccountingDocument = bseg.AccountingDocument
           )
    left outer join        I_CompanyCode              as compAddr    on(
         bkpf.CompanyCode = compAddr.CompanyCode
       )
       
  //Whichever KUNNR we find from one line, should spread to all lines
    left outer to one join I_OperationalAcctgDocItem  as bseg_kunnr  on(
       bseg_kunnr.CompanyCode            =  bseg.CompanyCode
       and bseg_kunnr.FiscalYear         =  bseg.FiscalYear
       and bseg_kunnr.AccountingDocument =  bseg.AccountingDocument
       and bseg_kunnr.Customer           is not null
       and bseg_kunnr.Customer           <> ''
     )
    left outer join        I_BPCurrentDefaultAddress  as BUT020      on(
           bseg_kunnr.Customer = BUT020.BusinessPartner
         )
    left outer join        I_AddrOrgNamePostalAddress as addr        on(
             BUT020.AddressID = addr.AddressID
           )
                      
    //Start of Added by Zuber Khan on 26.06.2025 based on Defect FUT_268
     left outer join        I_BusinessPartner  as BUT000      on(
           bseg_kunnr.Customer = BUT000.BusinessPartner
         )
         
     left outer join        Z_I_RTR_REVERSAL_REASON  as RevReason    on(
           bkpf.ReversalReason = RevReason.ReversalReason
         )
         
      left outer join I_CountryText as Country on( addr.Country = Country.Country )
    //End of Added by Zuber Khan on 26.06.2025 based on Defect FUT_268
    
    left outer join        Z_I_RECONTRACTBASIC        as contrabasic on(
      bseg.CompanyCode       = contrabasic.CompanyCode
      and bseg.AssetContract = contrabasic.RealEstateContract
    )
    
    left outer join        Z_I_CustReceipt_ObjAssign  as contrdetl   on(
      contrabasic.CompanyCode            = contrdetl.CompanyCode
        and contrabasic.ObjectInternalID = contrdetl.REStatusObjectSource
      )
      
  //Sometimes we need only the first KOART=D line for each BSEG-BELNR without exploding results
    left outer to one join I_OperationalAcctgDocItem  as bseg_d      on(
           bseg_d.CompanyCode              = bkpf.CompanyCode
           and bseg_d.FiscalYear           = bkpf.FiscalYear
           and bseg_d.AccountingDocument   = bkpf.AccountingDocument
           and bseg_d.FinancialAccountType = 'D'
         )
         
  //Sometimes we need only the first KOART=S line for each BSEG-BELNR without exploding results
    left outer to one join I_OperationalAcctgDocItem  as bseg_s      on(
           bseg_s.CompanyCode              = bkpf.CompanyCode
           and bseg_s.FiscalYear           = bkpf.FiscalYear
           and bseg_s.AccountingDocument   = bkpf.AccountingDocument
           and bseg_s.FinancialAccountType = 'S'
         )
    left outer join        I_PaymentMethod            as payMeth     on(
          compAddr.Country         = payMeth.Country
          and bseg_d.PaymentMethod = payMeth.PaymentMethod //This should only go from KOART=D BSEG line
        )
    
  association to Z_I_REFX_PAYMT_SYNC as _sf_sync on(
    _sf_sync.Companycode            = bseg.CompanyCode
    and _sf_sync.Fiscalyear         = bseg.FiscalYear
    and _sf_sync.Accountingdocument = bseg.AccountingDocument
    and _sf_sync.Customer           = bseg.Customer
    and _sf_sync.Assetcontract      = bseg.AssetContract
  )
        
{
  key bkpf.CompanyCode,
  key bkpf.FiscalYear,
  key bkpf.AccountingDocument,
  key case 
        when bseg_s.AccountingDocumentItem is not null
            then bseg_s.AccountingDocumentItem
        else bseg_d.AccountingDocumentItem   
        end
                                                             as AccountingDocumentItem,
      //Tenant No. - BSEG-KUNNR
      bseg_kunnr.Customer,
      
      //Tenant Name - ADRC-NAME1
      //addr.AddresseeName1,
      BUT000.BusinessPartnerName as AddresseeName1,

      //Address Related Data
      addr.AddressID,
      addr.PostalCode,
      addr.StreetName,
      addr.CityName,
      
      //Start of Changes by Zuber Khan on 26.06.2025 based on Defect FUT_268
      //addr._Country._Text[ Language = 'E' ].CountryShortName,
      Country.CountryName as CountryShortName,
      //End of Changes by Zuber Khan on 26.06.2025 based on Defect FUT_268
      
      //Lease No. BSEG-VERTN
      bseg.AssetContract,

      //Lease Rental Unit - VIBDRO-XMENR & XMETXT
      contrdetl.RERentalObject,
      contrdetl.RERentalObjectName,

      //Lease Rental Building - VIBDBU-SGENR & XGETXT
      contrdetl.RealEstateBuilding,
      contrdetl.REBuildingName,

      //Contract Start & End - VICNCN-RECNBEG & RECNENDABS
      contrabasic.ContractStartDate,
      contrabasic.ContractEndDate,

      // Item Level Data Below

      //Receipt Date - BSEG-H_BLDAT
      bseg.DocumentDate,

      //Cheque Due Date - BSEG-ZBFDT
      case
          when bseg.PaymentMethod = 'C'
            then bseg_d.DueCalculationBaseDate
          else cast( '00000000' as abap.dats )
      end                                                                     as DueCalculationBaseDate,

      case  //Details - Milestone Info - BSEG-SGTXT
          when bseg.PaymentMethod = 'C' and bseg.SpecialGLCode = 'F'
            then bseg_d.DocumentItemText
          else bseg_s.DocumentItemText
      end                                                                     as DocumentItemText,

      //Payment Method - T042Z-TEXT1
      payMeth.PaymentMethodName,

      case  //Cheque Number - BSEG-ZUONR
          when bseg.PaymentMethod = 'C' and bseg.SpecialGLCode = 'F'
            then bseg_d.AssignmentReference
          when bseg.PaymentMethod = 'C' and ( bseg.SpecialGLCode is null or bseg.SpecialGLCode <> 'F' )
            then bseg_s.AssignmentReference
          //else bseg_s.AssignmentReference
      end                                                                     as AssignmentReference,

      //Remarks - BKPF-BKTXT
      bkpf.AccountingDocumentHeaderText,

      //Amount in Company Code Currency - BSEG-DMBTR
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'CompanyCodeCurrency'} }
      case
          when bseg.PaymentMethod = 'C' and bseg.SpecialGLCode = 'F'
            then bseg_d.AbsoluteAmountInCoCodeCrcy
          when bseg.PaymentMethod = 'C' and ( bseg.SpecialGLCode is null or bseg.SpecialGLCode <> 'F' )
            then bseg_s.AbsoluteAmountInCoCodeCrcy
          else bseg_s.AbsoluteAmountInCoCodeCrcy
      end                                                                     as AbsoluteAmountInCoCodeCrcy,
      bseg.CompanyCodeCurrency,


      //-----------------------------------------------------------------------------------------------------------------------//
      //Requested by RE-OB-I0009 - Not going to PDF or Consumption
      //-----------------------------------------------------------------------------------------------------------------------//

      //Line No - BSEG_BUZEI - Is this needed? this will explode the table to line level

      //GL Date i.e. Posting Date - BSEG-H_BUDAT
      bseg.PostingDate,

      //Last Changed Date from BKPF-LAST_CHANGE_DATETIME
      cast( cast( bkpf.JournalEntryLastChangeDateTime as abap.char(17) ) as abap.dats ) as LastChangeDate,

      //Reversal Reason - BKPF-STGRD
      bkpf.ReversalReason,
      
//Start - Added by Zuber Khan on 27.06.2025
      //Reversal Reason Text
      RevReason.ReveralReasonText,
//End - Added by Zuber Khan on 27.06.2025

      //Reversal Document - BKPF-STBLG
      bkpf.ReverseDocument,

      //Reversal Indicator - BKPF-XREVERSING
      bkpf.IsReversal,

      //Reversal Ref. No. - FSD is wrong going for XREVERSING again??????????????????????
      //      bkpf.ReversalReferenceDocument,

      // Entered on Date - BKPF-CPUDT
      bkpf.AccountingDocumentCreationDate,

      //Void Reason Code - BKPF-STGRD (from original document or reversal document, depending
      case
          when bseg.SpecialGLCode = 'A' //Cheque Realized and then voided
            then bseg._ClearingJournalEntry.ReversalReason      //Go take from the reversal document
          when bseg.SpecialGLCode <> '' //Cheque voided before realization (not 'A' but also not empty)
            then bkpf.ReversalReason                            //Stay and take from this document
      //Due Dated cheques, cash, Bank Transfers
          else bkpf.ReversalReason                              //Stay and take from this document
      end                                                                     as VoidReasonCode,

      //Void Reason Code - BKPF-CPUDT (from original document or reversal document, depending
      case
          when bseg.SpecialGLCode = 'A' //Cheque Realized and then voided
            then bseg._ClearingJournalEntry.AccountingDocumentCreationDate      //Go take from the reversal document
          when bseg.SpecialGLCode <> '' //Cheque voided before realization (not 'A' but also not empty)
            then bkpf.AccountingDocumentCreationDate                            //Stay and take from this document
      //Due Dated cheques, cash, Bank Transfers
          else bkpf.AccountingDocumentCreationDate                              //Stay and take from this document
      end                                                                     as VoidDate,

      case
        when $projection.VoidReasonCode <> ''
        then 'X'
        else ''
        end                                                                   as VoidMark,
        
        _sf_sync.Status as SF_Status,
        _sf_sync.Message as SF_Message,

      //-----------------------------------------------------------------------------------------------------------------------//

      //Utility Columns - Not passed to Consumption Level
      bkpf.DocumentReferenceID,
      bseg.PaymentMethod,
      bseg.SpecialGLCode

}
where
          bkpf.AccountingDocumentType =  'DZ'
  and     bseg.AssetContract          is not null
  and     bseg.AssetContract          <> ''
  //----------------------------------------------------------------------//
  //  If ZLSCH <> 'C' then let'em come with no issue
  //  If ZLSCH = 'C' then UMSKZ should be 'F' or EMPTY
  //  So, when ZLSCH = 'C' but UMSKZ is neither 'F' nor EMPTY, then drop those entries 
  and ( 
        ( bseg.PaymentMethod = 'C' and ( bseg.SpecialGLCode <> 'F' or bseg.SpecialGLCode is not null ) )
        or 
        ( bseg.PaymentMethod <> 'C' )
      )
      
  and Country.Language = $session.system_language
