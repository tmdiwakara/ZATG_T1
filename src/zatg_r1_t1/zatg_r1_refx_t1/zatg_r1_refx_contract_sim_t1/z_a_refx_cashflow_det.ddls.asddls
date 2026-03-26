@EndUserText.label: 'Abstract view for Cashflow Simulation Details'
define abstract entity Z_A_REFX_CASHFLOW_DET
{
    key ConditionType       : abap.char(4);
    key DueDate             : abap.dats(8);
    MileStone               : abap.char(32);
    CalcFrom                : abap.dats(8);
    CalcTo                  : abap.dats(8);
    NetConditionAmt         : abap.dec( 15,2 );
    TaxAmt                  : abap.dec( 15,2 );
    GrossAmt                : abap.dec( 15,2 );
    TaxType                 : abap.char(4);
    TaxGroup                : abap.char(20);
    Frequency               : abap.numc(3);
    _CashflowSimu           : association to parent Z_A_REFX_CASHFLOW_SIMU_OUT;
}
