CLASS lhc_respmessages DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS read FOR READ
      IMPORTING keys FOR READ respmessages RESULT result.

    METHODS rba_cipher FOR READ
      IMPORTING keys FOR READ respmessages\_cipher FULL result_requested RESULT result LINK association_links.

ENDCLASS.

CLASS lhc_respmessages IMPLEMENTATION.

  METHOD read.
    LOOP AT keys INTO DATA(key).
      IF key IS INITIAL OR key-%tky IS INITIAL OR key-%key IS INITIAL.
        APPEND VALUE #( %tky = key-%tky
                        %fail-cause = if_abap_behv=>cause-not_found ) TO failed-respmessages.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD rba_cipher.
    LOOP AT keys INTO DATA(key).
      IF key IS INITIAL OR key-%tky IS INITIAL OR key-%key IS INITIAL.
        APPEND VALUE #( %tky = key-%tky
                        %fail-cause = if_abap_behv=>cause-not_found ) TO failed-respmessages.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_ciphermessage DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ciphermessage RESULT result.

    METHODS deep_create FOR MODIFY
      IMPORTING
        entities FOR CREATE ciphermessage
        messages FOR CREATE ciphermessage\_messages.

    "    METHODS create FOR MODIFY
    "       IMPORTING entities FOR CREATE ciphermessage.

*    METHODS update FOR MODIFY
*     IMPORTING entities FOR UPDATE ciphermessage.
*
*    METHODS delete FOR MODIFY
*     IMPORTING keys FOR DELETE ciphermessage.
*
    METHODS read FOR READ
      IMPORTING keys FOR READ ciphermessage RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK ciphermessage.

    METHODS rba_messages FOR READ
      IMPORTING keys FOR READ ciphermessage\_messages FULL result_requested RESULT result LINK association_links.

    "    METHODS cba_messages FOR MODIFY
    "      IMPORTING entities_cba FOR CREATE ciphermessage\_messages.
ENDCLASS.

CLASS lhc_ciphermessage IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD deep_create.
*&---------------------------------------------------------------------------*
*& Title        :  Insert DC response to tables zotc_dc_cipher &             *
*&                 zotc_dc_messages                                          *
*& Item Ref     :  OTC-OB-I0022, OTC-OB-I0052, OTC-OB-I0053                  *
*& Date         :  18/09/2025                                                *
*& Author       :  Deepthi G/TM6701
*& Func owner   :  Kanishka Gangodagedara                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer   Request #            Description                *
*&---------------------------------------------------------------------------*
*& 18/09/2025   Deepthi G    DS4K904805           Initial Development        *
*&---------------------------------------------------------------------------*
    DATA: lt_messages TYPE TABLE OF zotc_dc_messages,
          lv_item_seq TYPE zsrno VALUE 0.

    DATA(lv_sysdate) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_systime) = cl_abap_context_info=>get_system_time( ).

    IF entities IS NOT INITIAL.
      SELECT *
        FROM z_i_otc_dc_cipher             "Zotc_dc_cipher
        FOR ALL ENTRIES IN @entities
"        WHERE WricefNumber = @entities-WricefNumber
        WHERE ciphermsg = @entities-ciphermsg
        INTO TABLE @DATA(lt_dc_cipher_org).
      IF sy-subrc = 0.
        DATA(lt_dc_cipher) = lt_dc_cipher_org.
      ENDIF.

      SELECT deliverydocument, wricefnumber, sequencenumber, itemsequenceno, ciphermsg
        FROM z_i_otc_dc_messages             "ZOTC_DC_MESSAGES
        FOR ALL ENTRIES IN @entities
"        WHERE WricefNumber = @entities-WricefNumber
        WHERE ciphermsg = @entities-ciphermsg
        INTO TABLE @DATA(lt_dc_messages_org).
      IF sy-subrc = 0.
        DATA(lt_dc_messages) = lt_dc_messages_org.
      ENDIF.

      SELECT deliverydocument, sddocumentcategory
        FROM i_deliverydocument            "LIKP
        FOR ALL ENTRIES IN @entities
        WHERE deliverydocument = @entities-deliverydocument
        INTO TABLE @DATA(lt_sddoccat).
      IF sy-subrc = 0.
        DATA(lt_sddoccateg) = lt_sddoccat.
      ENDIF.

      SELECT precedingdocument, precedingdocumentcategory,
        subsequentdocument, subsequentdocumentcategory
        FROM i_sddocumentmultilevelprocflow  WITH PRIVILEGED ACCESS       "VBFA
        FOR ALL ENTRIES IN @entities
        WHERE subsequentdocument = @entities-deliverydocument
        AND precedingdocumentcategory IN ( 'C' , 'H' )
        AND subsequentdocumentcategory IN ( 'J' , 'T' )
        INTO TABLE @DATA(lt_sales_docs).

      IF sy-subrc = 0 AND lt_sales_docs IS NOT INITIAL.
        SELECT salesdocument, purchaseorderbycustomer
          FROM i_salesdocument                                            "VBKD
          FOR ALL ENTRIES IN @lt_sales_docs
          WHERE salesdocument = @lt_sales_docs-precedingdocument
          INTO TABLE @DATA(lt_ecom_ord).
        IF sy-subrc = 0.
          DATA(lt_ecom_so) = lt_ecom_ord.
        ENDIF.
      ENDIF.
    ENDIF.

    LOOP AT entities INTO DATA(ls_entity).
      "Validate data is available in required fields
      "      IF ls_entity-WricefNumber IS INITIAL OR ls_entity-CipherMsg IS INITIAL.
      IF ls_entity-ciphermsg IS INITIAL.
        APPEND VALUE #(
                %cid = ls_entity-%cid
                %msg = new_message(
                          id       = 'ZATG_OTC'
                          number   = '010'
                          severity = ms-error )
              ) TO reported-ciphermessage.
        failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument ) ).
        CONTINUE.
      ENDIF.

      "Check & prepare the key fields
      "Allowing only one actual response, change it to DESCENDING if multiple actual response
      SORT lt_dc_cipher BY sequencenumber ASCENDING.
      READ TABLE lt_dc_cipher ASSIGNING FIELD-SYMBOL(<lf_dc_cipher>)
"                                 WITH KEY WricefNumber     = ls_entity-WricefNumber
                                 WITH KEY ciphermsg        = ls_entity-ciphermsg.
      IF sy-subrc = 0 AND <lf_dc_cipher>-deliverydocument IS NOT INITIAL
        AND <lf_dc_cipher>-wricefnumber IS NOT INITIAL.         "Actual Response
        ls_entity-deliverydocument = <lf_dc_cipher>-deliverydocument.
        ls_entity-wricefnumber    = <lf_dc_cipher>-wricefnumber.
        ls_entity-sequencenumber  = <lf_dc_cipher>-sequencenumber + 1.
        ls_entity-transactiontype = <lf_dc_cipher>-transactiontype.
        ls_entity-salesorderno    = <lf_dc_cipher>-salesorderno.
        ls_entity-ecomorderno     = <lf_dc_cipher>-ecomorderno.
        ls_entity-returnorderno   = <lf_dc_cipher>-returnorderno.
        ls_entity-ecomreturnsono  = <lf_dc_cipher>-ecomreturnsono.

      ELSEIF ls_entity-deliverydocument IS NOT INITIAL AND
             ls_entity-wricefnumber IS NOT INITIAL.    "Immediate response
        ls_entity-sequencenumber = 1.
      ELSE.                                           "Immediate response without delivery number & wricef
        APPEND VALUE #(
                %cid = ls_entity-%cid
                %msg = new_message(
                          id       = 'ZATG_OTC'
                          number   = '010'
                          severity = ms-error )
              ) TO reported-ciphermessage.
        failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument ) ).
        CONTINUE.
      ENDIF.

      "Check if key fields already exists
      READ TABLE lt_dc_cipher ASSIGNING FIELD-SYMBOL(<lf_dc_cipher_key>)
                                    WITH KEY deliverydocument = ls_entity-deliverydocument
                                             wricefnumber     = ls_entity-wricefnumber
                                             sequencenumber   = ls_entity-sequencenumber.
      IF sy-subrc = 0.
        APPEND VALUE #(
                %cid = ls_entity-%cid
                %msg = new_message(
                          id       = 'ZATG_OTC'
                          number   = '011'      "Entry already exists
                          v1       = |{ ls_entity-deliverydocument } { ls_entity-wricefnumber } { ls_entity-sequencenumber }|
                          severity = ms-error )
              ) TO reported-ciphermessage.
        failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument
                                                                    %key-wricefnumber = ls_entity-wricefnumber
                                                                    %key-sequencenumber = ls_entity-sequencenumber ) ).
        CONTINUE.
      ENDIF.

      "Fetch the Transaction type, Sales Order, Ecom SO
      READ TABLE lt_sddoccateg ASSIGNING FIELD-SYMBOL(<lf_sddoccateg>)
                               WITH KEY deliverydocument = ls_entity-deliverydocument.
      IF sy-subrc = 0.
        IF <lf_sddoccateg>-sddocumentcategory = zcl_atg_otc_constants=>gc_otc_vbtyp_forward.  " J :Forward
          ls_entity-transactiontype = zcl_atg_otc_constants=>gc_i0022_tt_frddel.

          READ TABLE lt_sales_docs ASSIGNING FIELD-SYMBOL(<lf_sales_docs_f>)
                                   WITH KEY subsequentdocument = ls_entity-deliverydocument
                                   precedingdocumentcategory   = 'C'.
          IF sy-subrc = 0.
            ls_entity-salesorderno = <lf_sales_docs_f>-precedingdocument.
            READ TABLE lt_ecom_so ASSIGNING FIELD-SYMBOL(<lf_ecom_so>)
                                   WITH KEY salesdocument = <lf_sales_docs_f>-precedingdocument.
            IF sy-subrc = 0.
              ls_entity-ecomorderno  = <lf_ecom_so>-purchaseorderbycustomer.
            ENDIF.
          ENDIF.

        ELSEIF <lf_sddoccateg>-sddocumentcategory  = zcl_atg_otc_constants=>gc_otc_vbtyp_return.   " T :Return
          ls_entity-transactiontype = zcl_atg_otc_constants=>gc_i0022_tt_retdel.

          READ TABLE lt_sales_docs ASSIGNING FIELD-SYMBOL(<lf_sales_docs_r>)
                                   WITH KEY subsequentdocument = ls_entity-deliverydocument
                                   precedingdocumentcategory   = 'H'.
          IF sy-subrc = 0.
            ls_entity-returnorderno = <lf_sales_docs_r>-precedingdocument.
            READ TABLE lt_ecom_so ASSIGNING FIELD-SYMBOL(<lf_ecom_so_r>)
                                   WITH KEY salesdocument = <lf_sales_docs_r>-precedingdocument.
            IF sy-subrc = 0.
              ls_entity-ecomreturnsono  = <lf_ecom_so_r>-purchaseorderbycustomer.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

      "Immediate response
      IF ls_entity-sequencenumber = '1'.
        ls_entity-isinitial = 'TRUE'.
      ENDIF.

      "Manual mapping
      DATA(ls_cipher) = VALUE zotc_dc_cipher(
        delivery        = ls_entity-deliverydocument
        wricef_no       = ls_entity-wricefnumber
        sequence_no     = ls_entity-sequencenumber
        cipher_msg      = ls_entity-ciphermsg
        transactiontype = ls_entity-transactiontype
        salesorder_no   = ls_entity-salesorderno
        ecomso_no       = ls_entity-ecomorderno
        returnorder_no  = ls_entity-returnorderno
        ecomreturnso_no = ls_entity-ecomreturnsono
        is_initial      = ls_entity-isinitial
        created_by      = sy-uname
        created_on      = lv_sysdate
        created_at      = lv_systime
      ).

      LOOP AT messages INTO DATA(ls_key).
        CLEAR: lv_item_seq.
        LOOP AT ls_key-%target INTO DATA(ls_msg).
          ls_msg-deliverydocument = ls_entity-deliverydocument.
          ls_msg-wricefnumber     = ls_entity-wricefnumber.
          ls_msg-sequencenumber   = ls_entity-sequencenumber.
          lv_item_seq             = lv_item_seq + 1.
          ls_msg-itemsequenceno   = lv_item_seq.
          ls_msg-ciphermsg        = ls_entity-ciphermsg.

          "Validation based on primary key fields
          READ TABLE lt_dc_messages ASSIGNING FIELD-SYMBOL(<lf_dc_messages>)
                                  WITH KEY deliverydocument = ls_msg-deliverydocument
                                           wricefnumber     = ls_msg-wricefnumber
                                           sequencenumber   = ls_msg-sequencenumber
                                           itemsequenceno   = ls_msg-itemsequenceno.
          IF sy-subrc = 0.
            APPEND VALUE #(
                %cid = ls_entity-%cid
                %msg = new_message(
                          id       = 'ZATG_OTC'
                          number   = '011'      "Entry already exists
                          v1       = |{ ls_entity-deliverydocument } { ls_entity-wricefnumber } { ls_entity-sequencenumber }|
                          severity = ms-error )
              ) TO reported-ciphermessage.
            failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument
                                                                   %key-wricefnumber = ls_entity-wricefnumber
                                                                   %key-sequencenumber = ls_entity-sequencenumber ) ).
            CONTINUE.
          ENDIF.

          "Manual mapping
          DATA(ls_messages) = VALUE zotc_dc_messages(
          delivery              = ls_msg-deliverydocument
          wricef_no             = ls_msg-wricefnumber
          sequence_no           = ls_msg-sequencenumber
          item_sequence_no      = ls_msg-itemsequenceno
          cipher_msg            = ls_msg-ciphermsg
          message_status        = ls_msg-messagestatus
          response_code         = ls_msg-responsecode
          response_description  = ls_msg-responsedescription
          reference             = ls_msg-reference
          created_by            = sy-uname
          created_on            = lv_sysdate
          created_at            = lv_systime

         ).

          APPEND ls_messages TO lt_messages.
          CLEAR: ls_messages, ls_msg.
        ENDLOOP.
      ENDLOOP.

      IF ls_cipher IS NOT INITIAL AND lt_messages IS NOT INITIAL.
        MODIFY zotc_dc_cipher FROM @ls_cipher.
        IF sy-subrc = 0.
          MODIFY zotc_dc_messages FROM TABLE @lt_messages.
          IF sy-subrc = 0.
            APPEND VALUE #(
               %cid = ls_entity-%cid
               %msg = new_message(
                         id       = 'ZATG_OTC'
                         number   = '012'
                         v1       = |{ ls_entity-deliverydocument }|
                         severity = if_abap_behv_message=>severity-success )
               ) TO reported-ciphermessage.
          ELSE.
            APPEND VALUE #(
               %cid = ls_entity-%cid
               %msg = new_message(
                        id       = 'ZATG_OTC'
                        number   = '013'
                        v1       = |{ ls_entity-deliverydocument }|
                        severity = if_abap_behv_message=>severity-error )
              ) TO reported-ciphermessage.
            failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument ) ).
          ENDIF.
        ELSE.
          APPEND VALUE #(
              %cid = ls_entity-%cid
              %msg = new_message(
                        id       = 'ZATG_OTC'
                        number   = '013'
                        v1       = |{ ls_entity-deliverydocument }|
                        severity = if_abap_behv_message=>severity-error )
              ) TO reported-ciphermessage.
          failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument ) ).
        ENDIF.
      ELSE.
        APPEND VALUE #(
             %cid = ls_entity-%cid
             %msg = new_message(
                       id       = 'ZATG_OTC'
                       number   = '013'
                       v1       = |{ ls_entity-deliverydocument }|
                       severity = if_abap_behv_message=>severity-error )
           ) TO reported-ciphermessage.
        failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument ) ).
      ENDIF.
      CLEAR: lt_messages, ls_cipher.
    ENDLOOP.
  ENDMETHOD.

*  METHOD create.
**-----------------------------------------------------------------------
** Spec ID     : OTC-IB-I0022
** Author      : Deepthi G / TM6701
** Func owner  : Kanishka Gangodagedara
** Date        : 24-07-2025
** TR Number   : DS4K903109
** Description : Insert entries in to table zotc_dc_cipher
**-----------------------------------------------------------------------
*    DATA(lv_sysdate) = cl_abap_context_info=>get_system_date( ).
*    DATA(lv_systime) = cl_abap_context_info=>get_system_time( ).
*
*    IF entities IS NOT INITIAL.
*      SELECT DeliveryDocument, WricefNumber, SequenceNumber
*        FROM z_i_otc_dc_cipher             "Zotc_dc_cipher
*        FOR ALL ENTRIES IN @entities
*        WHERE deliverydocument = @entities-DeliveryDocument
*        AND WricefNumber = @entities-WricefNumber
*        AND SequenceNumber = @entities-SequenceNumber
*        INTO TABLE @DATA(lt_dc_cipher).
*
*      SELECT DeliveryDocument, sddocumentcategory
*        FROM i_deliverydocument            "LIKP
*        FOR ALL ENTRIES IN @entities
*        WHERE deliverydocument = @entities-deliverydocument
*        INTO TABLE @DATA(lt_sddoccateg).
*
*       SELECT PrecedingDocument, PrecedingDocumentCategory,
*         SubsequentDocument, SubsequentDocumentCategory
*         FROM I_SDDocumentMultiLevelProcFlow  WITH PRIVILEGED ACCESS       "VBFA
*         FOR ALL ENTRIES IN @entities
*         WHERE SubsequentDocument = @entities-deliverydocument
*         AND PrecedingDocumentCategory IN ( 'C' , 'H' )
*         AND SubsequentDocumentCategory IN ( 'J' , 'T' )
*         INTO TABLE @DATA(lt_sales_docs).
*
*       IF sy-subrc = 0 AND lt_sales_docs IS NOT INITIAL.
*         SELECT SalesDocument, PurchaseOrderByCustomer
*           FROM I_SalesDocument                                            "VBKD
*           FOR ALL ENTRIES IN @lt_sales_docs
*           WHERE SalesDocument = @lt_sales_docs-PrecedingDocument
*           INTO TABLE @DATA(lt_ecom_so).
*       ENDIF.
*    ENDIF.
*
*    LOOP AT entities INTO DATA(ls_entity).
*      "Validate data is available in required field
*      IF ls_entity-deliverydocument IS INITIAL OR ls_entity-WricefNumber IS INITIAL OR
*      ls_entity-SequenceNumber IS INITIAL.
*        APPEND VALUE #(
*                %cid = ls_entity-%cid
*                %msg = new_message(
*                          id       = 'ZATG_OTC'
*                          number   = '010'
*                          severity = ms-error )
*              ) TO reported-ciphermessage.
*        failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument ) ).
*        CONTINUE.
*      ENDIF.
*
*      "Check if entry already exists
*      READ TABLE lt_dc_cipher ASSIGNING FIELD-SYMBOL(<fs_dc_cipher>)
*                                 WITH KEY deliverydocument = ls_entity-DeliveryDocument
*                                          WricefNumber     = ls_entity-WricefNumber
*                                          SequenceNumber   = ls_entity-SequenceNumber.
*      IF sy-subrc = 0.
*        APPEND VALUE #(
*                %cid = ls_entity-%cid
*                %msg = new_message(
*                          id       = 'ZATG_OTC'
*                          number   = '011'      "Entry already exists
*                          v1       = |{ ls_entity-deliverydocument } { ls_entity-WricefNumber } { ls_entity-SequenceNumber }|
*                          severity = ms-error )
*              ) TO reported-ciphermessage.
*        failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument
*                                                                    %key-WricefNumber = ls_entity-WricefNumber
*                                                                    %key-SequenceNumber = ls_entity-SequenceNumber ) ).
*        CONTINUE.
*      ELSE.
*      ENDIF.
*
*      "Fetch the Transaction type
*      READ TABLE lt_sddoccateg ASSIGNING FIELD-SYMBOL(<fs_sddoccateg>)
*                               WITH KEY DeliveryDocument = ls_entity-deliverydocument.
*      IF sy-subrc = 0.
*        IF <fs_sddoccateg>-SDDocumentCategory = zcl_atg_otc_constants=>gc_otc_vbtyp_forward.  " J :Forward
*          ls_entity-transactiontype = zcl_atg_otc_constants=>gc_i0022_tt_frddel.
*
*          READ TABLE lt_sales_docs ASSIGNING FIELD-SYMBOL(<fs_sales_docs_f>)
*                                   WITH KEY SubsequentDocument = ls_entity-deliverydocument
*                                   PrecedingDocumentCategory   = 'C'.
*          IF sy-subrc = 0.
*            ls_entity-SalesOrderNo = <fs_sales_docs_f>-PrecedingDocument.
*            READ TABLE lt_ecom_so ASSIGNING FIELD-SYMBOL(<fs_ecom_so>)
*                                   WITH KEY SalesDocument = <fs_sales_docs_f>-PrecedingDocument.
*            IF sy-subrc = 0.
*              ls_entity-EcomOrderNo  = <fs_ecom_so>-PurchaseOrderByCustomer.
*            ENDIF.
*          ENDIF.
*
*        ELSEIF <fs_sddoccateg>-SDDocumentCategory  = zcl_atg_otc_constants=>gc_otc_vbtyp_return.   " T :Return
*          ls_entity-transactiontype = zcl_atg_otc_constants=>gc_i0022_tt_retdel.
*
*          READ TABLE lt_sales_docs ASSIGNING FIELD-SYMBOL(<fs_sales_docs_r>)
*                                   WITH KEY SubsequentDocument = ls_entity-deliverydocument
*                                   PrecedingDocumentCategory   = 'H'.
*          IF sy-subrc = 0.
*            ls_entity-ReturnOrderNo = <fs_sales_docs_r>-PrecedingDocument.
*            READ TABLE lt_ecom_so ASSIGNING FIELD-SYMBOL(<fs_ecom_so_r>)
*                                   WITH KEY SalesDocument = <fs_sales_docs_r>-PrecedingDocument.
*            IF sy-subrc = 0.
*              ls_entity-EcomReturnSONo  = <fs_ecom_so_r>-PurchaseOrderByCustomer.
*            ENDIF.
*          ENDIF.
*        ENDIF.
*      ENDIF.
*
*      "Manual mapping
*      DATA(ls_db) = VALUE zotc_dc_cipher(
*        delivery        = ls_entity-DeliveryDocument
*        wricef_no       = ls_entity-WricefNumber
*        sequence_no     = ls_entity-SequenceNumber
*        cipher_msg      = ls_entity-CipherMsg
*        transactiontype = ls_entity-TransactionType
*        salesorder_no   = ls_entity-SalesOrderNo
*        ecomso_no       = ls_entity-EcomOrderNo
*        returnorder_no  = ls_entity-ReturnOrderNo
*        ecomreturnso_no = ls_entity-EcomReturnSONo
*        is_initial      = ls_entity-IsInitial
*        created_by      = sy-uname
*        created_on      = lv_sysdate
*        created_at      = lv_systime
*      ).
*
*      INSERT zotc_dc_cipher FROM @ls_db.
*
*      IF sy-subrc = 0.
*
*        APPEND VALUE #(
*                %cid = ls_entity-%cid
*                %msg = new_message(
*                          id       = 'ZATG_OTC'
*                          number   = '012'
*                          v1       = |{ ls_entity-deliverydocument }|
*                          severity = if_abap_behv_message=>severity-success )
*              ) TO reported-ciphermessage.
*      ELSE.
*        APPEND VALUE #(
*                %cid = ls_entity-%cid
*                %msg = new_message(
*                          id       = 'ZATG_OTC'
*                          number   = '013'
*                          v1       = |{ ls_entity-deliverydocument }|
*                          severity = if_abap_behv_message=>severity-error )
*              ) TO reported-ciphermessage.
*        failed-ciphermessage = VALUE #( BASE failed-ciphermessage ( %key-deliverydocument = ls_entity-deliverydocument ) ).
*      ENDIF.
*    ENDLOOP.
*
*  ENDMETHOD.

*  METHOD update.
*  ENDMETHOD.
*
*  METHOD delete.
*  ENDMETHOD.

  ##NEEDED
  METHOD read.
    LOOP AT keys INTO DATA(key).
      IF key IS INITIAL OR key-%tky IS INITIAL OR key-deliverydocument IS INITIAL OR key-%key IS INITIAL.
        APPEND VALUE #( %tky = key-%tky
                        %fail-cause = if_abap_behv=>cause-not_found
                        ) TO failed-ciphermessage.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD rba_messages.
    LOOP AT keys INTO DATA(key).
      IF key IS INITIAL OR key-%tky IS INITIAL OR key-%key IS INITIAL.
        APPEND VALUE #( %tky = key-%tky
                        %fail-cause = if_abap_behv=>cause-not_found ) TO failed-ciphermessage.
      ENDIF.
    ENDLOOP.
    IF sy-subrc = 0.
    ENDIF.
  ENDMETHOD.

*  METHOD cba_Messages.  "this method is triggering in POST Call
*     DATA(lv_sysdate) = cl_abap_context_info=>get_system_date( ).
*     DATA(lv_systime) = cl_abap_context_info=>get_system_time( ).
*
*     loop at entities_cba assigning field-symbol(<ls_key>).
*       loop at <ls_key>-%target assigning field-symbol(<ls_msg>).
*         "Manual mapping
*         DATA(ls_db) = VALUE ZOTC_DC_MESSAGES(
*         delivery              = <ls_msg>-DeliveryDocument
*         wricef_no             = <ls_msg>-WricefNumber
*         sequence_no           = <ls_msg>-SequenceNumber
*         item_sequence_no      = <ls_msg>-ItemSequenceNo
*         cipher_msg            = <ls_msg>-CipherMsg
*         message_status        = <ls_msg>-MessageStatus
*         response_code         = <ls_msg>-ResponseCode
*         response_description  = <ls_msg>-ResponseDescription
*         reference             = <ls_msg>-Reference
*         created_by            = sy-uname
*         created_on            = lv_sysdate
*         created_at            = lv_systime
*
*        ).
*
*        INSERT ZOTC_DC_MESSAGES FROM @ls_db.
*
*       endloop.
*     endloop.
*
*  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_dc_cipher DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_dc_cipher IMPLEMENTATION.

  METHOD save.
  ENDMETHOD.

ENDCLASS.
