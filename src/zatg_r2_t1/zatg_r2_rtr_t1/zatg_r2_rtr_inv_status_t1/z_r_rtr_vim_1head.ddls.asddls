@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Open text VIM head1 table'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RTR_VIM_1head
  as select from Z_I_OPT_VIM_1HEAD as head1
    inner join   Z_I_OPT_VIM_2HEAD as head2 on  head1.Docid = head2.Docid
                                            and head1.Bukrs = head2.Bukrs
                                            and head1.Gjahr = head2.Gjahr
{

  key head1.Docid      as DocID,
      head1.Xblnr      as ReferenceDocNo,
      head1.Bukrs      as CompanyCode,
      head1.Gjahr      as FiscalYear,
      head1.Lifnr      as Vendor,
      @Semantics.amount.currencyCode: 'Currency'
      head1.NetAmount  as NetAmount,
      head1.Waers      as Currency,
      head1.Status     as Status,
      head1.Sgtxt      as ShortText,
      head1.ChangeDate as ChangeDate,
      head1.ChangeTime as ChangeTime,
      head2.Augbl      as clearingDocNo,
      head2.Augdt      as clearingDocDate,
      case
      when head2.TspPayment is not initial
      then tstmp_to_tims(cast( head2.TspPayment as  abap.dec( 15, 0 ) ),abap_system_timezone($session.client,'NULL'),$session.client,'NULL')
      else head2.TspPayment
      end              as clearingDocTime,
      case
      when  ( head1.Status = '15' and head2.Augbl is not initial ) then 'Paid'
      when ( ( head1.Status = '15' or head1.Status = '18' ) and head2.Augbl is initial ) then 'Posted'
      when ( head1.Status = '08' or head1.Status = '10'  or head1.Status = '90' ) then 'Rejected'
      when head1.Status = '70' then 'Cancelled'
      else 'Under review'
      end              as PaymentStatus
}
