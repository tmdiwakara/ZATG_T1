@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType:{
  serviceQuality: #C,
  sizeCategory: #S,
  dataClass: #MASTER
}
@EndUserText.label: '##GENERATED ZPTP_EMAIL_RECIP'
define root view entity Z_I_PTP_EMAIL_RECIPIENT
  as select from zptp_email_recip as EmailRecipient
{
//  key case
//    when EmailRecipient.studio_loc_id is not initial
//      and EmailRecipient.studio_loc_id <> ''
//      and length(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(EmailRecipient.studio_loc_id, '0', ''), '1', ''), '2', ''), '3', ''), '4', ''), '5', ''), '6', ''), '7', ''), '8', ''), '9', '')) = 0
//    then lpad(EmailRecipient.studio_loc_id, 10, '0')
//    else EmailRecipient.studio_loc_id
//  end               as StudioLocID,
      key EmailRecipient.studio_loc_id as StudioLocID,
      email_address as EmailAddress

}
