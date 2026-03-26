/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_RTR_CUST_CORRESPONDENCE----------------------*
*CDS Description : Customer Correspondence Root View---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408-------DS4K901387---------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Correspondence RootView'
@Metadata.ignorePropagatedAnnotations: true

define root view entity Z_R_RTR_CUST_CORRESPONDENCE
  as select distinct from Z_I_RTR_CUST_CORRESPONDENCE
    inner join            Z_I_CA_PARAMETER as Parameter on(
      Parameter.PropertyVal2 = Z_I_RTR_CUST_CORRESPONDENCE.AccountingDocumentType
    )
{
  key Z_I_RTR_CUST_CORRESPONDENCE.CompanyCode,
  key Z_I_RTR_CUST_CORRESPONDENCE.AccountType,
  key Z_I_RTR_CUST_CORRESPONDENCE.AccountNumber,
  key Z_I_RTR_CUST_CORRESPONDENCE.DocumentNumber,
  key Z_I_RTR_CUST_CORRESPONDENCE.DocumentItem, //Added for IST3 Defect#3-12744 on 10/03/2025 by Zuber Khan
  key Z_I_RTR_CUST_CORRESPONDENCE.Correspondence,
      Z_I_RTR_CUST_CORRESPONDENCE.Currency,
      Z_I_RTR_CUST_CORRESPONDENCE.FiscalYear,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      Z_I_RTR_CUST_CORRESPONDENCE.Transaction_Amount,
      Z_I_RTR_CUST_CORRESPONDENCE.PostingDate,  //Added for PTP-OB-I0005 on 10/18/2025 by Zuber Khan
      Z_I_RTR_CUST_CORRESPONDENCE.Contract
}
where
  (
         Z_I_RTR_CUST_CORRESPONDENCE.Correspondence         = 'ZATG3'
    and  Parameter.PropName1                                = 'CORRESPONDENCE_TYPE'
    and(
         Z_I_RTR_CUST_CORRESPONDENCE.AccountingDocumentType = 'DR'
      or Z_I_RTR_CUST_CORRESPONDENCE.AccountingDocumentType = 'DG'
      or Z_I_RTR_CUST_CORRESPONDENCE.AccountingDocumentType = 'ER'
    )
  )
  or(
         Z_I_RTR_CUST_CORRESPONDENCE.Correspondence         = 'ZATG1'
    and  Parameter.PropName1                                = 'CORRESPONDENCE_TYPE'
  )

  //Start of Insertion for PTP-OB-I0005 by Zuber Khan on 26.082025
  or(
         Z_I_RTR_CUST_CORRESPONDENCE.Correspondence         = 'ZATG4'
    and  Parameter.PropName1                                = 'CORRESPONDENCE_TYPE'
  )
//End of Insertion for PTP-OB-I0005 by Zuber Khan on 26.082025
