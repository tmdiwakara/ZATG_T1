/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_RTR_LOG_MESSAGES-----------------------------*
*CDS Description : App Log Msg-Abstract Entity---------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'App Log Msg-Abstract Entity'
define abstract entity Z_A_RTR_LOG_MESSAGES
{
  @EndUserText.label   : 'Log Handle'
  LogHandle     : abap.char(22);

  @EndUserText.label   : 'Message Number'
  MessageNumber : abap.numc(6);

  @EndUserText.label   : 'Message Type'
  MessageType   : abap.char(1);

  @EndUserText.label   : 'Message Text'
  MessageText   : abap.char(220);

  @EndUserText.label   : 'Timestamp'
  Timestamp     : abap.char(15);

  @EndUserText.label   : 'Message ID'
  MessageId     : abap.char(20);

  @EndUserText.label   : 'Message Number'
  MsgNo         : abap.char(3);

  @EndUserText.label   : 'Message Variable 1'
  MessageVar1   : abap.char(50);

  @EndUserText.label   : 'Message Variable 2'
  MessageVar2   : abap.char(50);

  @EndUserText.label   : 'Message Variable 3'
  MessageVar3   : abap.char(50);

  @EndUserText.label   : 'Message Variable 4'
  MessageVar4   : abap.char(50);

  @EndUserText.label   : 'Log Date'
  LogDate       : abap.dats;

  @EndUserText.label   : 'Log Time'
  LogTime       : abap.tims;

  @EndUserText.label   : 'Log User'
  LogUser       : abap.char(12);

  @EndUserText.label   : 'Log User Name'
  LogUserName   : abap.char( 80 );

  LogUserName_F : abap.char( 100 );

  @EndUserText.label   : 'Status'
  MsgOut        : abap.char(40);
}
