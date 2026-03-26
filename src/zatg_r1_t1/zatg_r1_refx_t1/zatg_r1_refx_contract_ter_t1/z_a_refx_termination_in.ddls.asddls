@EndUserText.label: 'Abstract view for Contract Termination Input'
define root abstract entity Z_A_REFX_TERMINATION_IN

{
key CompanyCode           : abap.char(4);
key OfferId               : abap.char(13);
    ContractId            : abap.char(13);
    TerminateDate         : abap.dats(8);
    TerminateActive       : abap.char(1);
    _ChargeDetails        : composition [1..* ] of Z_A_REFX_TERMINATION_CHARGE;
}
