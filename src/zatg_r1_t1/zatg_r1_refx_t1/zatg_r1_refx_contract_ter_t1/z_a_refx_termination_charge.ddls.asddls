@EndUserText.label: 'Abstract view for Termination Details'
define abstract entity  Z_A_REFX_TERMINATION_CHARGE 
{
    key ChargeType       : abap.char(4);
        ChargeAmt        : abap.dec( 15, 2 );
        ChargeDate       : abap.dats(8);
    _TermContract        : association to parent Z_A_REFX_TERMINATION_IN;
}    
