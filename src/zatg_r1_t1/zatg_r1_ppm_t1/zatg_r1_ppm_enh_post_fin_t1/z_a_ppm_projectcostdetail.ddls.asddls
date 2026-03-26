@EndUserText.label: 'Project Cost Detail Abstract Entity'
define abstract entity Z_A_PPM_ProjectCostDetail
{
  key ReportNumber             : zppmpcnumr;
      ProjectNumber            : ps_s4_proj_pspnr;
      ReportingMonth           : abap.dats;
      ReportStatus             : zppmvrstatus;
      MainContractNo           : vbeln;
      ClientName               : zbu_partner;
      ProjectStatus            : j_istat;
      ProjectManager           : zxubname;
      ProjectQS                : zusername;
      RevisedCompletionDate    : abap.dats;
      DelayInDays              : abap.int4;
      ValuationDate            : abap.dats;
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      MainContractCurrentSell  : abap.curr( 21, 2 );
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TenderMarginOnRevenue    : abap.curr( 21, 2 );
      TenderMarginCombined_F   : abap.dec( 5, 2 );
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      AprvVariationCurrentSell : abap.curr( 21, 2 );
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      UnaprvVariationCurrentSell : abap.curr( 21, 2 );
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      ProjFinalAccountCurrentSell : abap.curr( 21, 2 );
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      PotFinalAccountCurrentSell : abap.curr( 21, 2 );
      TenderMarginTurnkey_F    : abap.dec( 5, 2 );
      TenderMarginJoinery_F    : abap.dec( 5, 2 );
      Remarks                  : char256;
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TurnkeyTenderValue       : abap.curr( 21, 2 );
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      JoineryTenderValue       : abap.curr( 21, 2 );
      ItemReport               : boolean_flg;
      @Semantics.user.createdBy: true
      CreatedBy                : syuname;
      @Semantics.systemDateTime.createdAt: true
      CreatedAt                : timestampl;
      @Semantics.user.lastChangedBy: true
      LastChangedBy            : syuname;
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt            : timestampl;
      ContractName             : arktx;
      CustomerPurchaseOrderDate : bstdk;
      RequestedDeliveryDate    : gueen;
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      MainContractTenderValue  : netwr_ak;
      TransactionCurrency      : waerk;
      ProjectExternalID        : ps_pspid_edit;
      ProjectInternalID        : ps_s4_proj_pspnr;
      ProjectName              : ps_s4_proj_post1_v1;
      ProjectManagerDescr      : vdm_userdescription;
      ProjectQSDescr           : vdm_userdescription;
      ProjectStatusDescr       : j_txt30;
}
