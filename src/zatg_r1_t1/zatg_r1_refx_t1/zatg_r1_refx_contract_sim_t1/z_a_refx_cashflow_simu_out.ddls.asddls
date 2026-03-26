@EndUserText.label: 'Abstract view for Cashflow Simulation Out'
define root abstract entity Z_A_REFX_CASHFLOW_SIMU_OUT 
{
key  OfferID               : abap.char(13); 
     ContractId            : abap.char(13);
     SyncStatus            : abap.char(30);
     SyncFailedDetail      : abap.char(255); 
     _CashflowDetail       : composition [1..*] of Z_A_REFX_CASHFLOW_DET;
    
}
