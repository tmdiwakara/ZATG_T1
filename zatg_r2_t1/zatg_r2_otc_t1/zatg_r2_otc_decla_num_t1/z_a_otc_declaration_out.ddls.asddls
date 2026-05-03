@EndUserText.label: 'Abstract view for Declaration Update Response'
define root abstract entity Z_A_OTC_DECLARATION_OUT
{

key MessageStatus   : abap.string;
    CipherMessageId : abap.char(120);
    ErrorDesc       : abap.string;
    ResponseCode    : abap.char(3);
    TimeStamp       : abp_locinst_lastchange_tstmpl;
    
}
