@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for fully paid Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_RTR_VIM_2HEAD
  as select from Z_I_OPT_VIM_2HEAD  as head2
    inner join   Z_I_OPT_VIM_1HEAD  as head1  on  head2.Docid = head1.Docid
                                              and head2.Gjahr = head1.Gjahr
                                              and head2.Bukrs = head1.Bukrs
    inner join   Z_I_OPT_VIM_1CLEAR as clear1 on  head2.Docid = clear1.Docid
                                              and head2.Augbl = clear1.Augbl
                                              and head2.Bukrs = clear1.Bukrs
                                              and head2.Gjahr = clear1.Gjahr

{
  key head2.Docid                       as DocID,
      head1.Xblnr                       as ReferenceDocNo,
      head1.Bukrs                       as CompanyCode,
      head1.Gjahr                       as FiscalYear,
      head1.Lifnr                       as Vendor,
      @Semantics.amount.currencyCode: 'Currency'
      head1.NetAmount                   as NetAmount,
      head1.Waers                       as Currency,
      head1.Status                      as Status,
      head1.Sgtxt                       as ShortText,
      head1.ChangeDate                  as ChangeDate,
      head1.ChangeTime                  as ChangeTime,
      head2.Augbl                       as clearingDocNo,
      head2.Augdt                       as clearingDocDate,
      case
      when clear1.TspClearing is not initial
      then tstmp_to_tims(cast( clear1.TspClearing as  abap.dec( 15, 0 ) ),abap_system_timezone( $session.client,'NULL'),$session.client,'NULL')
      else clear1.TspClearing
      end                               as clearingDocTime,
      case
      when  ( head1.Status = '15' and head2.Augbl is not initial ) then 'Paid'
      when ( ( head1.Status = '15' or head1.Status = '18' ) and head2.Augbl is initial ) then 'Posted'
      when ( head1.Status = '08' or head1.Status = '10'  or head1.Status = '90' ) then 'Rejected'
      when head1.Status = '70' then 'Cancelled'
      else 'Under review'
      end                               as PaymentStatus
}
