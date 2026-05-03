@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Custom Message Output type status'

@Metadata.ignorePropagatedAnnotations: true

define root view entity Z_I_RET_GR_MSG_OUTPUT_STATUS
  as select from I_SDDocumentMultiLevelProcFlow as SdDocument

  inner join Z_I_RET_Message_Status as MessageStatus on SdDocument.SubsequentDocument = MessageStatus.Objky

{
  key SdDocument.PrecedingDocument,
  key SdDocument.PrecedingDocumentItem,  

      SdDocument.SubsequentDocument,
      SdDocument.SubsequentDocumentItem,
      case when MessageStatus.Vstat = '0' then 'Not processed'
           when MessageStatus.Vstat = '1' then 'Successfully processed'
           else 'Processed with errors'
      end                                          as Status
}

where SdDocument.SubsequentDocumentCategory = 'R'
  and SdDocument.CreationDate               = $session.system_date;
