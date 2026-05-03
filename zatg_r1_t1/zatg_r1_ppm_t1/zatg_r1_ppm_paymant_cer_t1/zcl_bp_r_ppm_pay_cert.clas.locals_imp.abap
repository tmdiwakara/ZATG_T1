CLASS lhc_z_r_ppm_paymentcertificate DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lhc_z_r_ppm_paymentcertificate IMPLEMENTATION.

  METHOD save_modified.
    DATA lt_zppm_pc TYPE TABLE OF zppm_pc.
    DATA ls_zppm_pc LIKE LINE OF lt_zppm_pc.

    IF zcl_bp_r_ppm_pay_cert=>gs_paycert_wf IS NOT INITIAL.
      ls_zppm_pc = CORRESPONDING #( zcl_bp_r_ppm_pay_cert=>gs_paycert_wf MAPPING FROM ENTITY  ).
      zcl_ppm_wf_event_trigger_pc=>trigger_event(   ls_zppm_pc   ).
      CLEAR zcl_bp_r_ppm_pay_cert=>gs_paycert_wf.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_paymentcertificate DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR paymentcertificate RESULT result.
    METHODS downloadformpdf FOR MODIFY
      IMPORTING keys FOR ACTION paymentcertificate~downloadformpdf RESULT result.
    METHODS validateorigcontractvalues FOR VALIDATE ON SAVE
      IMPORTING keys FOR paymentcertificate~validateorigcontractvalues.
    METHODS triggerworkflow FOR MODIFY
      IMPORTING keys FOR ACTION paymentcertificate~triggerworkflow.
    METHODS validatestatus FOR VALIDATE ON SAVE
      IMPORTING keys FOR paymentcertificate~validatestatus.
    METHODS createbulkpaycert FOR MODIFY
      IMPORTING keys FOR ACTION paymentcertificate~createbulkpaycert.
    METHODS validateapprovedchanges FOR VALIDATE ON SAVE
      IMPORTING keys FOR paymentcertificate~validateapprovedchanges.
    METHODS setpcsatatus FOR DETERMINE ON SAVE
      IMPORTING keys FOR paymentcertificate~setpcsatatus.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE paymentcertificate.

    CLASS-DATA: gv_processing TYPE abap_bool VALUE abap_false.

ENDCLASS.

CLASS lhc_paymentcertificate IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    DATA: lt_pc_numbers TYPE SORTED TABLE OF z_r_ppm_paymentcertificate
                        WITH UNIQUE KEY purchaseorder purchaseorderitem wbselement project pcnumber.

    LOOP AT entities INTO DATA(ls_entity).
      " Skip numbering if pcnumber is already provided
      IF ls_entity-pcnumberentered IS NOT INITIAL.
        " Check if this pcnumber already exists in database
        SELECT SINGLE @abap_true
          FROM z_r_ppm_paymentcertificate
          WHERE purchaseorder = @ls_entity-purchaseorder
            AND purchaseorderitem = @ls_entity-purchaseorderitem
            AND wbselement = @ls_entity-wbselement
            AND project = @ls_entity-project
            AND pcnumber = @ls_entity-pcnumberentered
          INTO @DATA(lv_exists).

        IF lv_exists = abap_true.
          " PC Number already exists - fail this entry
          APPEND VALUE #(
            %cid = ls_entity-%cid
            %fail-cause = if_abap_behv=>cause-unspecific
          ) TO failed-paymentcertificate.

          APPEND VALUE #(
            %cid = ls_entity-%cid
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |PC Number { ls_entity-pcnumberentered } already exists for PO { ls_entity-purchaseorder }/{ ls_entity-purchaseorderitem }| )
          ) TO reported-paymentcertificate.
          CONTINUE.
        ENDIF.

        APPEND VALUE #(
          %cid = ls_entity-%cid
          purchaseorder = ls_entity-purchaseorder
          purchaseorderitem = ls_entity-purchaseorderitem
          wbselement = ls_entity-wbselement
          project = ls_entity-project
          pcnumber = ls_entity-pcnumberentered
        ) TO mapped-paymentcertificate.
        CONTINUE.
      ENDIF.

      " Get current max from database
      SELECT SINGLE MAX( pcnumber )
        FROM z_r_ppm_paymentcertificate
        WHERE purchaseorder = @ls_entity-purchaseorder
          AND purchaseorderitem = @ls_entity-purchaseorderitem
          AND wbselement = @ls_entity-wbselement
          AND project = @ls_entity-project
        INTO @DATA(lv_pc_numr).

      " Check if we already assigned a number for this key in this transaction
      READ TABLE lt_pc_numbers TRANSPORTING NO FIELDS
        WITH KEY purchaseorder = ls_entity-purchaseorder
                 purchaseorderitem = ls_entity-purchaseorderitem
                 wbselement = ls_entity-wbselement
                 project = ls_entity-project.

      IF sy-subrc = 0.
        " Get the max from our temporary table
        LOOP AT lt_pc_numbers INTO DATA(ls_pc)
          WHERE purchaseorder = ls_entity-purchaseorder
            AND purchaseorderitem = ls_entity-purchaseorderitem
            AND wbselement = ls_entity-wbselement
            AND project = ls_entity-project.
          IF ls_pc-pcnumber > lv_pc_numr.
            lv_pc_numr = ls_pc-pcnumber.
          ENDIF.
        ENDLOOP.
      ENDIF.

      " Increment for the new entry
      lv_pc_numr = lv_pc_numr + 1.

      " Store in temporary table to track within transaction
      INSERT VALUE #(
        purchaseorder = ls_entity-purchaseorder
        purchaseorderitem = ls_entity-purchaseorderitem
        wbselement = ls_entity-wbselement
        project = ls_entity-project
        pcnumber = lv_pc_numr
      ) INTO TABLE lt_pc_numbers.

      " Map the result
      APPEND VALUE #(
        %cid = ls_entity-%cid
        purchaseorder = ls_entity-purchaseorder
        purchaseorderitem = ls_entity-purchaseorderitem
        wbselement = ls_entity-wbselement
        project = ls_entity-project
        pcnumber = lv_pc_numr
      ) TO mapped-paymentcertificate.

    ENDLOOP.
  ENDMETHOD.





  METHOD downloadformpdf.
    NEW zcl_ppm_paycertiprint(  )->generate_adobe_form(
    EXPORTING
    iv_pc_number = keys[ 1 ]-pcnumber
    iv_pc_poitmnumber = keys[ 1 ]-purchaseorderitem
    iv_pc_ponumber = keys[ 1 ]-purchaseorder
    iv_pc_project = keys[ 1 ]-project
    IMPORTING
    ev_pdf_string = DATA(lv_pdfout)
    ).

    result = VALUE #( ( %key = keys[ 1 ]-%key %param-filestream = lv_pdfout )  ).
  ENDMETHOD.

  METHOD validateorigcontractvalues.
    DATA ls_total_orig TYPE z_r_ppm_paymentcertificate-pcpcogvad.

    READ ENTITIES OF z_r_ppm_paymentcertificate IN LOCAL MODE
    ENTITY paymentcertificate
    FIELDS ( pcpcogwip
      pcpcogvad
      pcpcogvom
      pcpcogmton
      pcpcogmtrec
      pcpcogadvpy
      pcpcogadvrec
     )
     WITH CORRESPONDING #( keys )
     RESULT FINAL(lt_result).

    LOOP AT lt_result INTO FINAL(ls_pay_cert).
      READ ENTITIES OF i_purchaseordertp_2
      ENTITY purchaseorderitem
      FIELDS ( grossamount )
      WITH VALUE #( ( purchaseorder = ls_pay_cert-purchaseorder purchaseorderitem = ls_pay_cert-purchaseorderitem ) )
      RESULT FINAL(lt_poitem)
      FAILED FINAL(lt_fail)
      REPORTED FINAL(lt_reported).

      ls_total_orig = ls_pay_cert-pcpcogvad +
       ls_pay_cert-pcpcogvom +
       ls_pay_cert-pcpcogmton +
       ls_pay_cert-pcpcogmtrec +
       ls_pay_cert-pcpcogadvpy +
       ls_pay_cert-pcpcogadvrec.

      LOOP AT lt_poitem INTO DATA(ls_poitem).
        IF ls_poitem-grossamount < ls_total_orig .
*          UAT-Fix: Remove Validation
*          failed-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key  )  ).
*          reported-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key %msg =  new_message( id = 'zatg_ppm' number = '001' severity = if_abap_behv_message=>severity-error )  ) ).
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD triggerworkflow.
    DATA lt_zppm_pc TYPE TABLE OF zppm_pc.
    DATA ls_zppm_pc LIKE LINE OF lt_zppm_pc.

    READ ENTITIES OF z_r_ppm_paymentcertificate IN LOCAL MODE
    ENTITY paymentcertificate
    ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT FINAL(lt_result).

    zcl_bp_r_ppm_pay_cert=>gs_paycert_wf = CORRESPONDING #( lt_result[ 1 ] ).
  ENDMETHOD.

  METHOD validatestatus.
    CONSTANTS: lc_in_approval_status TYPE i VALUE 2. " In Approval status value
    DATA lv_remaining_value type dec11_4.

    READ ENTITIES OF z_r_ppm_paymentcertificate IN LOCAL MODE
    ENTITY paymentcertificate
    ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT FINAL(lt_result).

    LOOP AT lt_result INTO FINAL(ls_pay_cert).
      SELECT SINGLE
      FROM z_r_ppm_paymentcertificate
      FIELDS pcstatus
      WHERE purchaseorder = @ls_pay_cert-purchaseorder
      AND purchaseorderitem = @ls_pay_cert-purchaseorderitem
      AND project = @ls_pay_cert-project
      AND pcnumber = @ls_pay_cert-pcnumber
      INTO @DATA(lv_status).

      IF sy-subrc EQ 0.
        CASE lv_status.
          WHEN 1 OR 2 OR 5.
            CASE ls_pay_cert-pcstatus.
              WHEN 1.
                IF ls_pay_cert-pcstatus <> 1 AND lv_status <> 1.
                  failed-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key ) ).
                  reported-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |{ TEXT-000 }| ) ) ).
                ENDIF.
              WHEN 3.
                failed-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key ) ).
                reported-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |{ TEXT-002 }| ) ) ).
              WHEN 4.
                failed-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key ) ).
                reported-paymentcertificate = VALUE #( ( %pky = ls_pay_cert-%key %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |{ TEXT-001 }| ) ) ).
            ENDCASE.
        ENDCASE.
      ENDIF.

      " Validate PO limit when transitioning to In Approval status
      IF ls_pay_cert-pcstatus = lc_in_approval_status.
        " Get ServicePackage from I_PurchaseOrderItemAPI01
        SELECT SINGLE servicepackage
          FROM I_PurchaseOrderItemTP_2 with PRIVILEGED ACCESS
          WHERE purchaseorder = @ls_pay_cert-purchaseorder
            AND purchaseorderitem = @ls_pay_cert-purchaseorderitem
          INTO @DATA(lv_packno).

        IF sy-subrc = 0 AND lv_packno IS NOT INITIAL.
          " Get OverallLimitAmount and ActualServiceAmount from wrapper CDS
          SELECT SINGLE overalllimitamount, actualserviceamount
            FROM z_i_servicepackageheader
            WHERE servicepackage = @lv_packno
            INTO @DATA(ls_svc_pkg).

          IF sy-subrc = 0.
            lv_remaining_value = ls_svc_pkg-overalllimitamount - ls_svc_pkg-actualserviceamount.

            IF ls_pay_cert-pctotcomp > lv_remaining_value.
              failed-paymentcertificate = VALUE #( BASE failed-paymentcertificate
                ( %pky = ls_pay_cert-%key ) ).
              reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
                ( %pky = ls_pay_cert-%key
                   %msg = new_message(
                  id       = 'ZATG_PPM'
                  number   = '081'
                  severity = if_abap_behv_message=>severity-error
                  ) ) ).
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.


  METHOD createbulkpaycert.
    DATA: lt_data   TYPE STANDARD TABLE OF z_i_ppm_paycertexcelformat,
          lt_create TYPE TABLE FOR CREATE z_r_ppm_paymentcertificate,
          ls_create TYPE z_r_ppm_paymentcertificate.

    READ ENTITIES OF z_r_ca_file_upload
      ENTITY file
      ALL FIELDS WITH VALUE #( ( %key = VALUE #( fileid = keys[ 1 ]-%param-fileid ricefid = 'PPM-E0007' ) ) )
      RESULT DATA(lt_file).

    LOOP AT lt_file INTO DATA(ls_file).
      IF ls_file-attachment IS NOT INITIAL.
        " CSV Processing
        TRY.
            DATA(lv_csv) = zcl_ca_csv_parser=>convert_rawstring_to_csv( ls_file-attachment ).
          CATCH cx_root.
            "handle exception
        ENDTRY.

        " Mapping table for Z_I_PPM_PayCertExcelFormat CSV import
        DATA(lt_mapping) = VALUE zcl_ca_csv_parser=>tt_field_mapping(
          " Position 1-5: Basic identifiers
          ( field_name = 'PCNUMBERENTERED'       position = 1  conversion_exit = ''      date_format = '' )
          ( field_name = 'PROJECT'               position = 2  conversion_exit = ''      date_format = '' )
          ( field_name = 'WBSELEMENT'            position = 3  conversion_exit = ''      date_format = '' )
          ( field_name = 'PURCHASEORDER'         position = 4  conversion_exit = 'ALPHA' date_format = '' )
          ( field_name = 'PURCHASEORDERITEM'     position = 5  conversion_exit = ''      date_format = '' )
          ( field_name = 'SUPPLIER'              position = 6  conversion_exit = 'ALPHA' date_format = '' )

          " Position 7-11: Descriptions and text
          ( field_name = 'PAYMENTCERTIFICATENOTES' position = 7  conversion_exit = '' date_format = '' )
          ( field_name = 'PROJECTNAME'           position = 8  conversion_exit = ''      date_format = '' )
          ( field_name = 'WBSDESCRIPTION'        position = 9  conversion_exit = ''      date_format = '' )
          ( field_name = 'SHORTTEXT'             position = 10 conversion_exit = ''      date_format = '' )
          ( field_name = 'PAYMENTCERTIFICATEMONTHYEAR' position = 11 conversion_exit = 'DATE' date_format = '' )

          " Position 12-16: Certificate details
          ( field_name = 'PAYMENTCERTIFICATETYPE' position = 12 conversion_exit = '' date_format = '' )
          ( field_name = 'POORIGINALCONTRACTVALUE' position = 13 conversion_exit = '' date_format = '' )
          ( field_name = 'POVARIATIONADDITION'   position = 14 conversion_exit = ''      date_format = '' )
          ( field_name = 'POVARIATIONOMISSION'   position = 15 conversion_exit = ''      date_format = '' )
          ( field_name = 'FINALCONTRACTVALUE'    position = 16 conversion_exit = ''      date_format = '' )

          " Position 17-21: Work progress amounts
          ( field_name = 'WORKINPROGRESS'        position = 17 conversion_exit = '' date_format = '' )
          ( field_name = 'VARIATIONADDITION'     position = 18 conversion_exit = '' date_format = '' )
          ( field_name = 'VARIATIONOMISSION'     position = 19 conversion_exit = '' date_format = '' )
          ( field_name = 'MATERIALONSITE'        position = 20 conversion_exit = '' date_format = '' )
          ( field_name = 'MATERIALSRECOVERED'    position = 21 conversion_exit = '' date_format = '' )

          " Position 22-26: Totals and deductions
          ( field_name = 'TOTALWORKCOMPLETED'    position = 22 conversion_exit = '' date_format = '' )
          ( field_name = 'ADVANCEPAYMENT'        position = 23 conversion_exit = '' date_format = '' )
          ( field_name = 'ADVPAYMENTRECOVERY'    position = 24 conversion_exit = '' date_format = '' )
          ( field_name = 'LESSRETENTION'         position = 25 conversion_exit = '' date_format = '' )
          ( field_name = 'RETENTIONREVERSAL'     position = 26 conversion_exit = '' date_format = '' )

          " Position 27-31: Payment details
          ( field_name = 'CONTRADEDUCTIONS'      position = 27 conversion_exit = '' date_format = '' )
          ( field_name = 'NETAMOUNTCERTIFIED'    position = 28 conversion_exit = '' date_format = '' )
          ( field_name = 'TAX'                   position = 29 conversion_exit = '' date_format = '' )
          ( field_name = 'TOTALPAYABLE'          position = 30 conversion_exit = '' date_format = '' )
          ( field_name = 'VARIATIONORDERNUMBER'  position = 31 conversion_exit = '' date_format = '' )

          " Position 32-36: Terms and insurance
          ( field_name = 'PAYMENTTERMS'          position = 32 conversion_exit = '' date_format = '' )
          ( field_name = 'CONTRACTORSALLRISKSANDTPL' position = 33 conversion_exit = '' date_format = '' )
          ( field_name = 'WORKMENSCOMPENSATION'  position = 34 conversion_exit = '' date_format = '' )
          ( field_name = 'ADVANCEPAYMENTSECURITY' position = 35 conversion_exit = '' date_format = '' )
          ( field_name = 'CHEQUE'                position = 36 conversion_exit = '' date_format = '' )

          " Position 37-41: Guarantees and percentages
          ( field_name = 'BANKGUARANTEE'         position = 37 conversion_exit = '' date_format = '' )
          ( field_name = 'PROJECTQS'             position = 38 conversion_exit = '' date_format = '' )
          ( field_name = 'BANKGUARANTEEAMOUNT'   position = 39 conversion_exit = '' date_format = '' )
          ( field_name = 'PERCENTAGEOFCOMPLETION' position = 40 conversion_exit = '' date_format = '' )
          ( field_name = 'PAYMENTCERTIFICATESTATUS' position = 41 conversion_exit = '' date_format = '' )

          " Position 42-46: Dates and amended terms
          ( field_name = 'CREATIONDATE'          position = 42 conversion_exit = 'DATE' date_format = '' )
          ( field_name = 'AMENDEDPAYMENTTERMS'   position = 43 conversion_exit = ''     date_format = '' )
          ( field_name = 'PAYMENTTERMSBACKTOBACK' position = 44 conversion_exit = ''    date_format = '' )
          ( field_name = 'PAYMENTTERMSURGENT'    position = 45 conversion_exit = ''     date_format = '' )
          ( field_name = 'ORIGCONTRACTWIP'       position = 46 conversion_exit = ''     date_format = '' )

          " Position 47-51: Original contract values
          ( field_name = 'ORIGCONTRACTVARIATIONADDITION' position = 47 conversion_exit = '' date_format = '' )
          ( field_name = 'ORIGCONTRACTVARIATIONOMISSION' position = 48 conversion_exit = '' date_format = '' )
          ( field_name = 'ORIGCONTRACTMATERIALONSITE' position = 49 conversion_exit = '' date_format = '' )
          ( field_name = 'ORIGCONTRACTMATERIALRECOVERED' position = 50 conversion_exit = '' date_format = '' )
          ( field_name = 'ORIGCONTRACTADVANCEPAYMENT' position = 51 conversion_exit = '' date_format = '' )

          " Position 52-56: Original contract recovery and text fields
          ( field_name = 'ORIGCONTRACTADVANCEPAYRECOVERY' position = 52 conversion_exit = '' date_format = '' )
          ( field_name = 'TEXTWINPROGRESS'       position = 53 conversion_exit = '' date_format = '' )
          ( field_name = 'TEXTVARIATIONADDITION' position = 54 conversion_exit = '' date_format = '' )
          ( field_name = 'TEXTVARIATIONOMISSION' position = 55 conversion_exit = '' date_format = '' )
          ( field_name = 'TEXTMATERIALONSITE'    position = 56 conversion_exit = '' date_format = '' )

          " Position 57-61: More text and insurance fields
          ( field_name = 'TEXTMATERIALRECOVERED' position = 57 conversion_exit = '' date_format = '' )
          ( field_name = 'TEXTADVANCEPAYMENT'    position = 58 conversion_exit = '' date_format = '' )
          ( field_name = 'TEXTADVANCEPAYMENTRECOVERY' position = 59 conversion_exit = '' date_format = '' )
          ( field_name = 'CONTRACTINSURANCES'    position = 60 conversion_exit = '' date_format = '' )
          ( field_name = 'ADVANCEPAYMENTSECURITYDATE' position = 61 conversion_exit = 'DATE' date_format = '' )

          " Position 62-66: More dates and cumulative amounts
          ( field_name = 'ADVPAYMENTBANKGUARANTEEDATE' position = 62 conversion_exit = 'DATE' date_format = '' )
          ( field_name = 'CUMTODATEWORKINPROGRESSAMOUNT' position = 63 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATEVARIATIONADDITION' position = 64 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATEVARIATIONOMISSION' position = 65 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATEMATERIALONSITE' position = 66 conversion_exit = '' date_format = '' )

          " Position 67-71: More cumulative values
          ( field_name = 'CUMTODATEMATERIALSRECOVERED' position = 67 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATETOTALWORKCOMPLETED' position = 68 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATEADVANCEPAYMENT' position = 69 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATEADVPAYMENTRECOVERY' position = 70 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATELESSRETENTION' position = 71 conversion_exit = '' date_format = '' )

          " Position 72-76: Final cumulative values
          ( field_name = 'CUMTODATERETENTIONREVERSAL' position = 72 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATECONTRACTDEDUCTION' position = 73 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATENETAMOUNTCERTIFIED' position = 74 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATETAX'          position = 75 conversion_exit = '' date_format = '' )
          ( field_name = 'CUMTODATETOTALPAYABLE' position = 76 conversion_exit = '' date_format = '' )

          " Position 77-81: Address, currency, remarks, and performance dates
          ( field_name = 'ADDRESS'               position = 77 conversion_exit = '' date_format = '' )
          ( field_name = 'CURRENCY'              position = 78 conversion_exit = '' date_format = '' )
          ( field_name = 'REMARKS'               position = 79 conversion_exit = '' date_format = '' )
          ( field_name = 'PERFORMANCEPERIODSTARTDATE' position = 80 conversion_exit = 'DATE' date_format = '' )
          ( field_name = 'PERFORMANCEPERIODENDDATE' position = 81 conversion_exit = 'DATE' date_format = '' )
          ( field_name = 'ATSSUBCONNO'           position = 82 conversion_exit = '' date_format = '' )
        ).


        zcl_ca_csv_parser=>parse_csv(
          EXPORTING
            iv_csv_content = lv_csv
            iv_has_header = abap_true
            iv_delimiter = ','
            it_field_mapping = lt_mapping
          IMPORTING
            et_data = lt_data
            ev_error_message = DATA(lv_error) ).

        " Add this validation block after zcl_ca_csv_parser=>parse_csv() and before the CORRESPONDING # mapping

        " Validate required fields
        DATA: lv_row_number TYPE i VALUE 1,
              lv_has_error  TYPE abap_bool VALUE abap_false.


        LOOP AT lt_data INTO DATA(ls_data).
          lv_row_number = lv_row_number + 1. " +1 because of header row

          " Check required key fields
          IF ls_data-project IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: Project is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

          IF ls_data-wbselement IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: WBS Element is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

          IF ls_data-purchaseorder IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: Purchase Order is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

          IF ls_data-purchaseorderitem IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: Purchase Order Item is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

          IF ls_data-supplier IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: Supplier is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

          IF ls_data-paymentcertificatemonthyear IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: Payment Certificate Month/Year is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

          IF ls_data-paymentcertificatetype IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: Payment Certificate Type is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

          IF ls_data-currency IS INITIAL.
            reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
              ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                  text = |Row { lv_row_number }: Currency is required| ) ) ).
            lv_has_error = abap_true.
          ENDIF.

        ENDLOOP.

        " Halt if validation errors exist
        IF lv_has_error = abap_true.
          failed-paymentcertificate = VALUE #( BASE failed-paymentcertificate
            ( %fail-cause = if_abap_behv=>cause-unspecific ) ).
          RETURN.
        ENDIF.

      ENDIF.

      "lt_create = CORRESPONDING #( lt_data MAPPING FROM ENTITY USING CONTROL ).
      " Copy with explicit field mapping
      lt_create = CORRESPONDING #( lt_data MAPPING
       pcnumberentered             = pcnumberentered
        wbselement                 = wbselement
        purchaseorder              = purchaseorder
        purchaseorderitem          = purchaseorderitem
        supplier                   = supplier
        pctext                     = paymentcertificatenotes
        projectdescription         = projectname
        wbsdescription             = wbsdescription
        purchaseorderitemtext      = shorttext
        pcmonth                    = paymentcertificatemonthyear
        pctype                     = paymentcertificatetype
        pcogval                    = pooriginalcontractvalue
        pcvarad                    = povariationaddition
        pcvarom                    = povariationomission
        pctotval                   = finalcontractvalue
        pcwipam                    = workinprogress
        pcvarad1                   = variationaddition
        pcvarom1                   = variationomission
        pcmatons                   = materialonsite
        pcmatrec                   = materialsrecovered
        pctotcomp                  = totalworkcompleted
        pcadvpym                   = advancepayment
        pcadvpymrec                = advpaymentrecovery
        pclessret                  = lessretention
        pcrevret                   = retentionreversal
        pccontded                  = contradeductions
        pcnetcer                   = netamountcertified
        pctax                      = tax
        pctotpay                   = totalpayable
        pcvarno                    = variationordernumber
        pcpayterm                  = paymentterms
        pccrtpl                    = contractorsallrisksandtpl
        pcwrkcpm                   = workmenscompensation
        pcpaysec                   = advancepaymentsecurity
        pcadvpaychq                = cheque
        pcadvpaybng                = bankguarantee
        pcqc                       = projectqs
        pcperbnk                   = bankguaranteeamount
        pcpoc                      = percentageofcompletion
        pcstatus                   = paymentcertificatestatus
        pccrtd                     = creationdate
        pcamndpayterm              = amendedpaymentterms
        pcpaymenb2b                = paymenttermsbacktoback
        pcpaymenurg                = paymenttermsurgent
        pcpcogwip                  = origcontractwip
        pcpcogvad                  = origcontractvariationaddition
        pcpcogvom                  = origcontractvariationomission
        pcpcogmton                 = origcontractmaterialonsite
        pcpcogmtrec                = origcontractmaterialrecovered
        pcpcogadvpy                = origcontractadvancepayment
        pcpcogadvrec               = origcontractadvancepayrecovery
        pcpctxtwip                 = textwinprogress
        pcpctxtvad                 = textvariationaddition
        pcpctxtvom                 = textvariationomission
        pcpctxtmton                = textmaterialonsite
        pcpctxtmtrec               = textmaterialrecovered
        pcpctxtadvpy               = textadvancepayment
        pcpctxtadvrec              = textadvancepaymentrecovery
        pcctrins                   = contractinsurances
        pcpaysecd                  = advancepaymentsecuritydate
        pcadvpaybngd               = advpaymentbankguaranteedate
        pccdwipam                  = cumtodateworkinprogressamount
        pccdvarad1                 = cumtodatevariationaddition
        pccdvarom1                 = cumtodatevariationomission
        pccdmatons                 = cumtodatematerialonsite
        pccdmatrec                 = cumtodatematerialsrecovered
        pccdtotcomp                = cumtodatetotalworkcompleted
        pccdadvpym                 = cumtodateadvancepayment
        pccdadvpymrec              = cumtodateadvpaymentrecovery
        pccdlessret                = cumtodatelessretention
        pccdrevret                 = cumtodateretentionreversal
        pccdcontded                = cumtodatecontractdeduction
        pccdnetcer                 = cumtodatenetamountcertified
        pccdtax                    = cumtodatetax
        pccdtotpay                 = cumtodatetotalpayable
        pcaddr                     = address
        documentcurrency           = currency
        remarks                    = remarks
        performanceperiodstartdate = performanceperiodstartdate
        performanceperiodenddate   = performanceperiodenddate
        atssubconno                = atssubconno
      ).


      MODIFY ENTITIES OF z_r_ppm_paymentcertificate IN LOCAL MODE
      ENTITY paymentcertificate
      CREATE AUTO FILL CID
      SET FIELDS
      WITH lt_create
      MAPPED DATA(ls_mapped)
      FAILED DATA(ls_failed)
      REPORTED DATA(ls_reported).

      LOOP AT ls_failed-paymentcertificate INTO DATA(ls_fail).
        failed-paymentcertificate = VALUE #( BASE failed-paymentcertificate ( %key = ls_fail-%key ) ).
      ENDLOOP.

      LOOP AT ls_reported-paymentcertificate INTO DATA(ls_rep).
        reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate ( %key = ls_rep-%key %msg = ls_rep-%msg ) ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.



  METHOD validateapprovedchanges.

  ENDMETHOD.


  METHOD setpcsatatus.
    CONSTANTS: lc_approved_status TYPE i VALUE 3. " Adjust based on your approved status value

    "Prevent infinite loop
    IF lhc_paymentcertificate=>gv_processing = abap_true.
      RETURN.
    ENDIF.

    lhc_paymentcertificate=>gv_processing = abap_true.

    READ ENTITIES OF z_r_ppm_paymentcertificate IN LOCAL MODE
      ENTITY paymentcertificate
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_current).

    LOOP AT lt_current INTO DATA(ls_current).
      " Get the original record from database
      SELECT SINGLE *
        FROM z_r_ppm_paymentcertificate
        WHERE purchaseorder = @ls_current-purchaseorder
          AND purchaseorderitem = @ls_current-purchaseorderitem
          AND project = @ls_current-project
          AND pcnumber = @ls_current-pcnumber
        INTO @DATA(ls_original).

      IF sy-subrc = 0 AND ls_original-pcstatus = lc_approved_status.
        " Record was approved - check if only status changed
        DATA(ls_compare_current) =  CORRESPONDING z_r_ppm_paymentcertificate( ls_current ).
        DATA(ls_compare_original) = CORRESPONDING z_r_ppm_paymentcertificate( ls_original ).

        " Temporarily set status to same value for comparison
        ls_compare_current-pcstatus = ls_compare_original-pcstatus.
        ls_compare_current-pcnumberentered = ls_compare_original-pcnumberentered.
        ls_compare_current-lastchangedat = ls_compare_original-lastchangedat.
        ls_compare_current-locallastchangedat = ls_compare_original-locallastchangedat.
        ls_compare_current-changedby = ls_compare_original-changedby.
        ls_compare_current-changeddate = ls_compare_original-changeddate.


        " Compare all fields except status
        IF ls_compare_current = ls_compare_original.
          " Only status was changed - revert to original status
          MODIFY ENTITIES OF z_r_ppm_paymentcertificate IN LOCAL MODE
            ENTITY paymentcertificate
            UPDATE FIELDS ( pcstatus )
            WITH VALUE #( ( %key = ls_current-%key
                            pcstatus = ls_original-pcstatus ) )
            FAILED DATA(lt_upd_failed)
            REPORTED DATA(lt_upd_reported).

          " Optionally report info message
          reported-paymentcertificate = VALUE #( BASE reported-paymentcertificate
            ( %key = ls_current-%key
              %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |{ TEXT-003 }| ) ) ).
        ELSE.

          MODIFY ENTITIES OF z_r_ppm_paymentcertificate IN LOCAL MODE
             ENTITY paymentcertificate
             UPDATE FIELDS ( pcstatus )
             WITH VALUE #( ( %key = ls_current-%key
                             pcstatus = 1 ) )
             FAILED lt_upd_failed
             REPORTED lt_upd_reported.

        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
