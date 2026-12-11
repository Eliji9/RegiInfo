CLASS zcl_api_pur_info_record DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_pricingcndnrecdscale,
        conditionrecord              TYPE string,
        conditionsequentialnumber    TYPE string,
        conditionscaleline           TYPE string,
        conditionscalequantity       TYPE string,
        conditionscalequantityunit   TYPE string,
        conditionscaleamount         TYPE string,
        conditionscaleamountcurrency TYPE string,
        conditionratevalue           TYPE string,
        conditionratevalueunit       TYPE string,
        conditionrateratiounit       TYPE string,
        conditioncurrency            TYPE string,
        conditionrateamount          TYPE string,
        conditionscaleisdeleted      TYPE string,
      END OF ty_pricingcndnrecdscale .
    TYPES:
      tt_pricingcndnrecdscale TYPE STANDARD TABLE OF ty_pricingcndnrecdscale WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_to_pricingcndnrecdscale,
        results TYPE  tt_pricingcndnrecdscale,
      END OF ty_to_pricingcndnrecdscale .
    TYPES:
      BEGIN OF ty_recdsuplmntprcgcndn,
        conditionrecord              TYPE string,
        conditionsequentialnumber    TYPE string,
        conditionapplication         TYPE string,
        conditiontype                TYPE string,
        conditionvalidityenddate     TYPE string,
        conditionvaliditystartdate   TYPE string,
        createdbyuser                TYPE string,
        creationdate                 TYPE string,
        conditiontextid              TYPE string,
        pricingscaletype             TYPE string,
        pricingscalebasis            TYPE string,
        conditionscalequantity       TYPE string,
        conditionscalequantityunit   TYPE string,
        conditionscaleamount         TYPE string,
        conditionscaleamountcurrency TYPE string,
        conditioncalculationtype     TYPE string,
        conditionratevalue           TYPE string,
        conditionratevalueunit       TYPE string,
        conditionrateratiounit       TYPE string,
        conditionrateratio           TYPE string,
        conditioncurrency            TYPE string,
        conditionrateamount          TYPE string,
        conditionquantity            TYPE string,
        conditionquantityunit        TYPE string,
        conditiontobaseqtynmrtr      TYPE string,
        conditiontobaseqtydnmntr     TYPE string,
        baseunit                     TYPE string,
        conditionlowerlimit          TYPE string,
        conditionupperlimit          TYPE string,
        conditionalternativecurrency TYPE string,
        conditionexclusion           TYPE string,
        conditionisdeleted           TYPE string,
        additionalvaluedays          TYPE string,
        fixedvaluedate               TYPE string,
        paymentterms                 TYPE string,
        cndnmaxnumberofsalesorders   TYPE string,
        minimumconditionbasisvalue   TYPE string,
        maximumconditionamount       TYPE string,
        incrementalscale             TYPE string,
        pricingscaleline             TYPE string,
        conditionreleasestatus       TYPE string,
      END OF ty_recdsuplmntprcgcndn .
    TYPES:
      tt_recdsuplmntprcgcndn TYPE STANDARD TABLE OF ty_recdsuplmntprcgcndn WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_to_recdsuplmntprcgcndn,
        results TYPE  tt_recdsuplmntprcgcndn,
      END OF ty_to_recdsuplmntprcgcndn .
    TYPES:
      BEGIN OF ty_info_rec_prcgcndn,
        conditionrecord              TYPE string,
        conditionsequentialnumber    TYPE string,
        conditionapplication         TYPE string,
        conditiontype                TYPE string,
        conditionvalidityenddate     TYPE string,
        conditionvaliditystartdate   TYPE string,
        createdbyuser                TYPE string,
        creationdate                 TYPE string,
        conditiontextid              TYPE string,
        pricingscaletype             TYPE string,
        pricingscalebasis            TYPE string,
        conditionscalequantity       TYPE string,
        conditionscalequantityunit   TYPE string,
        conditionscaleamount         TYPE string,
        conditionscaleamountcurrency TYPE string,
        conditioncalculationtype     TYPE string,
        conditionratevalue           TYPE string,
        conditionratevalueunit       TYPE string,
        conditionrateratiounit       TYPE string,
        conditionrateratio           TYPE string,
        conditioncurrency            TYPE string,
        conditionrateamount          TYPE string,
        conditionquantity            TYPE string,
        conditionquantityunit        TYPE string,
        conditiontobaseqtynmrtr      TYPE string,
        conditiontobaseqtydnmntr     TYPE string,
        baseunit                     TYPE string,
        conditionlowerlimit          TYPE string,
        conditionupperlimit          TYPE string,
        conditionalternativecurrency TYPE string,
        conditionexclusion           TYPE string,
        conditionisdeleted           TYPE string,
        additionalvaluedays          TYPE string,
        fixedvaluedate               TYPE string,
        paymentterms                 TYPE string,
        cndnmaxnumberofsalesorders   TYPE string,
        maximumconditionamount       TYPE string,
        incrementalscale             TYPE string,
        pricingscaleline             TYPE string,
        conditionreleasestatus       TYPE string,
      END OF ty_info_rec_prcgcndn .
    TYPES:
      tt_info_rec_prcgcndn TYPE STANDARD TABLE OF ty_info_rec_prcgcndn WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_info_rec_prcgcndn_json,
        conditionrecord                TYPE string,
        conditionsequentialnumber      TYPE string,
        conditionapplication           TYPE string,
        conditiontype                  TYPE string,
        conditionvalidityenddate       TYPE string,
        conditionvaliditystartdate     TYPE string,
        createdbyuser                  TYPE string,
        creationdate                   TYPE string,
        conditiontextid                TYPE string,
        pricingscaletype               TYPE string,
        pricingscalebasis              TYPE string,
        conditionscalequantity         TYPE string,
        conditionscalequantityunit     TYPE string,
        conditionscaleamount           TYPE string,
        conditionscaleamountcurrency   TYPE string,
        conditioncalculationtype       TYPE string,
        conditionratevalue             TYPE string,
        conditionratevalueunit         TYPE string,
        conditionrateratiounit         TYPE string,
        conditionrateratio             TYPE string,
        conditioncurrency              TYPE string,
        conditionrateamount            TYPE string,
        conditionquantity              TYPE string,
        conditionquantityunit          TYPE string,
        conditiontobaseqtynmrtr        TYPE string,
        conditiontobaseqtydnmntr       TYPE string,
        baseunit                       TYPE string,
        conditionlowerlimit            TYPE string,
        conditionupperlimit            TYPE string,
        conditionalternativecurrency   TYPE string,
        conditionexclusion             TYPE string,
        conditionisdeleted             TYPE string,
        additionalvaluedays            TYPE string,
        fixedvaluedate                 TYPE string,
        paymentterms                   TYPE string,
        cndnmaxnumberofsalesorders     TYPE string,
        maximumconditionamount         TYPE string,
        incrementalscale               TYPE string,
        pricingscaleline               TYPE string,
        conditionreleasestatus         TYPE string,
        to_purginfopricingcndnrecdscal TYPE ty_to_pricingcndnrecdscale,
        to_purinforecdsuplmntprcgcndn  TYPE ty_to_recdsuplmntprcgcndn,
      END OF ty_info_rec_prcgcndn_json .
    TYPES:
      tt_info_rec_prcgcndn_json TYPE STANDARD TABLE OF ty_info_rec_prcgcndn_json WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_to_info_rec_prcgcndn_json,
        results TYPE  tt_info_rec_prcgcndn_json,
      END OF ty_to_info_rec_prcgcndn_json .
    TYPES:
      BEGIN OF ty_info_rec_prcg_validity,
        conditionrecord              TYPE string,
        conditionvalidityenddate     TYPE string,
        conditionvaliditystartdate   TYPE string,
        conditionapplication         TYPE string,
        conditiontype                TYPE string,
        purgdocorderquantityunit     TYPE string,
        purchasingorganization       TYPE string,
        purchasinginforecordcategory TYPE string,
        purchasinginforecord         TYPE string,
        supplier                     TYPE string,
        materialgroup                TYPE string,
        material                     TYPE string,
        plant                        TYPE string,
      END OF ty_info_rec_prcg_validity .
    TYPES:
      tt_info_rec_prcg_validity TYPE STANDARD TABLE OF ty_info_rec_prcg_validity WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_info_rec_prcg_validity_json,
        conditionrecord              TYPE string,
        conditionvalidityenddate     TYPE string,
        conditionvaliditystartdate   TYPE string,
        conditionapplication         TYPE string,
        conditiontype                TYPE string,
        purgdocorderquantityunit     TYPE string,
        purchasingorganization       TYPE string,
        purchasinginforecordcategory TYPE string,
        purchasinginforecord         TYPE string,
        supplier                     TYPE string,
        materialgroup                TYPE string,
        material                     TYPE string,
        plant                        TYPE string,
        to_purinforecdprcgcndn       TYPE ty_to_info_rec_prcgcndn_json,
      END OF ty_info_rec_prcg_validity_json .
    TYPES:
      tt_info_rec_prcg_validity_json TYPE STANDARD TABLE OF ty_info_rec_prcg_validity_json WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_to_info_rec_prcg_vali_json,
        results TYPE  tt_info_rec_prcg_validity_json,
      END OF ty_to_info_rec_prcg_vali_json .
    TYPES:
      BEGIN OF ty_info_rec_text,
        language                     TYPE string,
        documenttext                 TYPE string,
        technicalobjecttype          TYPE string,
        archobjectnumber             TYPE string,
        purchasinginforecord         TYPE string,
        purchasingorganization       TYPE string,
        purchasinginforecordcategory TYPE string,
        plant                        TYPE string,
        notedescription              TYPE string,
      END OF ty_info_rec_text .
    TYPES:
      tt_info_rec_text TYPE STANDARD TABLE OF ty_info_rec_text WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_to_info_rec_text,
        results TYPE  tt_info_rec_text,
      END OF ty_to_info_rec_text .
    TYPES:
      BEGIN OF ty_info_rec_org_plan_data,
        purchasinginforecord           TYPE string,
        purchasinginforecordcategory   TYPE string,
        purchasingorganization         TYPE string,
        plant                          TYPE string,
        createdbyuser                  TYPE string,
        creationdate                   TYPE string,
        ismarkedfordeletion            TYPE string,
        purchasinggroup                TYPE string,
        currency                       TYPE string,
        minimumpurchaseorderquantity   TYPE string,
        standardpurchaseorderquantity  TYPE string,
        materialplanneddeliverydurn    TYPE string,
        overdelivtolrtdlmtratioinpct   TYPE string,
        underdelivtolrtdlmtratioinpct  TYPE string,
        unlimitedoverdeliveryisallowed TYPE string,
        lastreferencingpurchaseorder   TYPE string,
        lastreferencingpurorderitem    TYPE string,
        material                       TYPE string,
        supplier                       TYPE string,
        materialgroup                  TYPE string,
        purgdocorderquantityunit       TYPE string,
        netpriceamount                 TYPE string,
        materialpriceunitqty           TYPE string,
        purchaseorderpriceunit         TYPE string,
        pricevalidityenddate           TYPE string,
        invoiceisgoodsreceiptbased     TYPE string,
        taxcode                        TYPE string,
        incotermsclassification        TYPE string,
        incotermstransferlocation      TYPE string,
        incotermslocation1             TYPE string,
        maximumorderquantity           TYPE string,
        isrelevantforautomsrcg         TYPE string,
        supplierquotation              TYPE string,
        supplierquotationdate          TYPE string,
        minremainingshelflife          TYPE string,
        isevaluatedrcptsettlmtallowed  TYPE string,
        ispurorderallwdforinbdeliv     TYPE string,
        isorderacknrqd                 TYPE string,
        isretmatlauthznrqdbysupplier   TYPE string,
        iscashdiscountgranted          TYPE string,
        materialconditiongroup         TYPE string,
        purchasingdocumentdate         TYPE string,
        shelflifeexpirationdateperiod  TYPE string,
        isendofpurposeblocked          TYPE string,
        supplierconfirmationcontrolkey TYPE string,
        pricingdatecontrol             TYPE string,
        timedependenttaxvalidfromdate  TYPE string,
        taxcountry                     TYPE string,
        materialroundingprofile        TYPE string,
        matlmstrtxtisnotrlvtforpoitm   TYPE string,
        productionversion              TYPE string,
        to_info_rec_prcg_validity      TYPE ty_to_info_rec_prcg_vali_json,
        to_purinforecdpurorgtext       TYPE ty_to_info_rec_text,
      END OF ty_info_rec_org_plan_data .
    TYPES:
      tt_info_rec_org_plan_data TYPE STANDARD TABLE OF ty_info_rec_org_plan_data WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_info_rec_org_plan_data_json,
        purchasinginforecord           TYPE string,
        purchasinginforecordcategory   TYPE string,
        purchasingorganization         TYPE string,
        plant                          TYPE string,
        createdbyuser                  TYPE string,
        creationdate                   TYPE string,
        ismarkedfordeletion            TYPE string,
        purchasinggroup                TYPE string,
        currency                       TYPE string,
        minimumpurchaseorderquantity   TYPE string,
        standardpurchaseorderquantity  TYPE string,
        materialplanneddeliverydurn    TYPE string,
        overdelivtolrtdlmtratioinpct   TYPE string,
        underdelivtolrtdlmtratioinpct  TYPE string,
        unlimitedoverdeliveryisallowed TYPE string,
        lastreferencingpurchaseorder   TYPE string,
        lastreferencingpurorderitem    TYPE string,
        material                       TYPE string,
        supplier                       TYPE string,
        materialgroup                  TYPE string,
        purgdocorderquantityunit       TYPE string,
        netpriceamount                 TYPE string,
        materialpriceunitqty           TYPE string,
        purchaseorderpriceunit         TYPE string,
        pricevalidityenddate           TYPE string,
        invoiceisgoodsreceiptbased     TYPE string,
        taxcode                        TYPE string,
        incotermsclassification        TYPE string,
        incotermstransferlocation      TYPE string,
        incotermslocation1             TYPE string,
        maximumorderquantity           TYPE string,
        isrelevantforautomsrcg         TYPE string,
        supplierquotation              TYPE string,
        supplierquotationdate          TYPE string,
        minremainingshelflife          TYPE string,
        isevaluatedrcptsettlmtallowed  TYPE string,
        ispurorderallwdforinbdeliv     TYPE string,
        isorderacknrqd                 TYPE string,
        isretmatlauthznrqdbysupplier   TYPE string,
        iscashdiscountgranted          TYPE string,
        materialconditiongroup         TYPE string,
        purchasingdocumentdate         TYPE string,
        shelflifeexpirationdateperiod  TYPE string,
        isendofpurposeblocked          TYPE string,
        supplierconfirmationcontrolkey TYPE string,
        pricingdatecontrol             TYPE string,
        timedependenttaxvalidfromdate  TYPE string,
        taxcountry                     TYPE string,
        materialroundingprofile        TYPE string,
        matlmstrtxtisnotrlvtforpoitm   TYPE string,
        productionversion              TYPE string,
        to_purinforecdprcgcndnvalidity TYPE ty_to_info_rec_prcg_vali_json,
        to_purinforecdpurorgtext       TYPE ty_to_info_rec_text,
      END OF ty_info_rec_org_plan_data_json .
    TYPES:
      tt_info_rec_org_plan_data_json TYPE STANDARD TABLE OF ty_info_rec_org_plan_data_json WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_to_org_plan_data_json,
        results TYPE  tt_info_rec_org_plan_data_json,
      END OF ty_to_org_plan_data_json .
    TYPES:
      BEGIN OF ty_info_record,
        purchasinginforecord           TYPE string,
        supplier                       TYPE string,
        material                       TYPE string,
        materialgroup                  TYPE string,
        creationdate                   TYPE string,
        isdeleted                      TYPE string,
        purchasinginforecorddesc       TYPE string,
        purginforecnonstockitmsortterm TYPE string,
        purgdocorderquantityunit       TYPE string,
        orderitemqtytobaseqtynmrtr     TYPE string,
        orderitemqtytobaseqtydnmntr    TYPE string,
        suppliermaterialnumber         TYPE string,
        supplierrespsalespersonname    TYPE string,
        supplierphonenumber            TYPE string,
        baseunit                       TYPE string,
        suppliermaterialgroup          TYPE string,
        priorsupplier                  TYPE string,
        availabilitystartdate          TYPE string,
        availabilityenddate            TYPE string,
        varblpurordunitisactive        TYPE string,
        manufacturer                   TYPE string,
        isregularsupplier              TYPE string,
        suppliersubrange               TYPE string,
        nodaysreminder1                TYPE string,
        nodaysreminder2                TYPE string,
        nodaysreminder3                TYPE string,
        productpurchasepointsqty       TYPE string,
        productpurchasepointsqtyunit   TYPE string,
        suppliersubrangesortnumber     TYPE string,
        lastchangedatetime             TYPE string,
        isendofpurposeblocked          TYPE string,
        to_purginforecdorgplantdata    TYPE ty_to_org_plan_data_json,
      END OF ty_info_record .
    TYPES:
      BEGIN OF ty_update_info_record,
        supplier                       TYPE string,
        material                       TYPE string,
        materialgroup                  TYPE string,
        creationdate                   TYPE string,
        isdeleted                      TYPE string,
        purchasinginforecorddesc       TYPE string,
        purginforecnonstockitmsortterm TYPE string,
        purgdocorderquantityunit       TYPE string,
        orderitemqtytobaseqtynmrtr     TYPE string,
        orderitemqtytobaseqtydnmntr    TYPE string,
        suppliermaterialnumber         TYPE string,
        supplierrespsalespersonname    TYPE string,
        supplierphonenumber            TYPE string,
        baseunit                       TYPE string,
        suppliermaterialgroup          TYPE string,
        priorsupplier                  TYPE string,
        availabilitystartdate          TYPE string,
        availabilityenddate            TYPE string,
        varblpurordunitisactive        TYPE string,
        manufacturer                   TYPE string,
        isregularsupplier              TYPE string,
        suppliersubrange               TYPE string,
        nodaysreminder1                TYPE string,
        nodaysreminder2                TYPE string,
        nodaysreminder3                TYPE string,
        productpurchasepointsqty       TYPE string,
        productpurchasepointsqtyunit   TYPE string,
        suppliersubrangesortnumber     TYPE string,
        lastchangedatetime             TYPE string,
        isendofpurposeblocked          TYPE string,
      END OF ty_update_info_record .
    TYPES:
      BEGIN OF ty_error_detail,
        code    TYPE string,
        message TYPE string,
        target  TYPE string,
      END OF ty_error_detail .
    TYPES:
      tt_error_detail TYPE STANDARD TABLE OF ty_error_detail WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_error,
        code       TYPE string,
        message    TYPE string,
        target     TYPE string,
        details    TYPE tt_error_detail,
        innererror TYPE string,
      END OF ty_error .
    TYPES:
      tt_error       TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY,
      tt_info_record TYPE STANDARD TABLE OF ty_info_record WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_info_record_row,
             purchasinginforecord        TYPE infnr,
             supplier                    TYPE lifnr,
             material                    TYPE matnr,
             purchasingorganization      TYPE ekorg,
             plant                       TYPE werks_d,
             purchasinggroup             TYPE ekgrp,
             currency                    TYPE waers,
             materialplanneddeliverydurn TYPE plifz,
           END OF ty_info_record_row.
    TYPES tt_info_record_row TYPE STANDARD TABLE OF ty_info_record_row WITH EMPTY KEY.

    TYPES: BEGIN OF ty_odata_error_message,
             lang  TYPE string,
             value TYPE string,
           END OF ty_odata_error_message.

    TYPES: BEGIN OF ty_odata_error,
             code    TYPE string,
             message TYPE ty_odata_error_message,
           END OF ty_odata_error.


    TYPES: BEGIN OF ty_odata_response,
             error TYPE ty_odata_error,
           END OF ty_odata_response.

    CLASS-METHODS create_info_record
      IMPORTING
        !it_pricingcndnrecdscale   TYPE tt_pricingcndnrecdscale OPTIONAL
        !it_recdsuplmntprcgcndn    TYPE tt_recdsuplmntprcgcndn OPTIONAL
        !it_info_rec_prcgcndn      TYPE tt_info_rec_prcgcndn OPTIONAL
        !it_info_rec_prcg_validity TYPE tt_info_rec_prcg_validity OPTIONAL
        !it_info_rec_org_plan_data TYPE tt_info_rec_org_plan_data OPTIONAL
        !it_info_rec_text          TYPE tt_info_rec_text OPTIONAL
        !is_update_info_record     TYPE ty_update_info_record
      EXPORTING
        !ev_purchasinginforecord   TYPE infnr
        !ev_po_response            TYPE ty_info_record
      RETURNING
        VALUE(rt_error)            TYPE tt_error .
    CLASS-METHODS create_json
      IMPORTING
        !it_pricingcndnrecdscale   TYPE tt_pricingcndnrecdscale OPTIONAL
        !it_recdsuplmntprcgcndn    TYPE tt_recdsuplmntprcgcndn OPTIONAL
        !it_info_rec_prcgcndn      TYPE tt_info_rec_prcgcndn OPTIONAL
        !it_info_rec_prcg_validity TYPE tt_info_rec_prcg_validity OPTIONAL
        !it_info_rec_org_plan_data TYPE tt_info_rec_org_plan_data OPTIONAL
        !it_info_rec_text          TYPE tt_info_rec_text OPTIONAL
        !is_update_info_record     TYPE ty_update_info_record
      RETURNING
        VALUE(rv_json_string)      TYPE string .
    CLASS-METHODS get_info_record_list
      IMPORTING
        !supplier               TYPE lifnr
        !material               TYPE matnr
        !purchasingorganization TYPE ekorg
        !plant                  TYPE werks_d
        !is_update_info_record  TYPE ty_update_info_record
      RETURNING
        VALUE(rt_info_record)   TYPE tt_info_record_row.

    CLASS-METHODS exists_info_record
      IMPORTING iv_supplier                    TYPE lifnr
                iv_material                    TYPE matnr
                iv_ekorg                       TYPE ekorg
                iv_werks                       TYPE werks_d OPTIONAL
      RETURNING VALUE(rv_purchasinginforecord) TYPE infnr.

    CLASS-METHODS update_info_record
      IMPORTING iv_purchasinginforecord TYPE string
                iv_ekorg                TYPE string
                iv_werks                TYPE string
                iv_aplfz                TYPE string OPTIONAL
                iv_netpr                TYPE string OPTIONAL
                iv_mwskz                TYPE string OPTIONAL
                iv_isdeleted            TYPE abap_bool OPTIONAL
                iv_category             TYPE string OPTIONAL
      RETURNING VALUE(rt_error)         TYPE tt_error.


    CLASS-METHODS upsert_info_record
      IMPORTING it_pricingcndnrecdscale   TYPE tt_pricingcndnrecdscale OPTIONAL
                it_recdsuplmntprcgcndn    TYPE tt_recdsuplmntprcgcndn OPTIONAL
                it_info_rec_prcgcndn      TYPE tt_info_rec_prcgcndn OPTIONAL
                it_info_rec_prcg_validity TYPE tt_info_rec_prcg_validity OPTIONAL
                it_info_rec_org_plan_data TYPE tt_info_rec_org_plan_data
                it_info_rec_text          TYPE tt_info_rec_text OPTIONAL
                is_update_info_record     TYPE ty_update_info_record
      EXPORTING ev_purchasinginforecord   TYPE infnr
                ev_created                TYPE abap_bool
      RETURNING VALUE(rt_error)           TYPE tt_error.

     CLASS-METHODS sanitize_json_booleans
      IMPORTING iv_json          TYPE string
      RETURNING VALUE(rv_json)   TYPE string.

     CLASS-METHODS unquote_json_booleans
      IMPORTING iv_json          TYPE string
      RETURNING VALUE(rv_json)   TYPE string.
  PRIVATE SECTION.

    CONSTANTS c_destination TYPE string VALUE 'S4_REG_INFO' ##NO_TEXT.
    CONSTANTS c_uri_header TYPE string VALUE '/sap/opu/odata/sap/API_INFORECORD_PROCESS_SRV/A_PurchasingInfoRecord' ##NO_TEXT.
    CONSTANTS c_uri_org_plant TYPE string VALUE '/sap/opu/odata/sap/API_INFORECORD_PROCESS_SRV/A_PurgInfoRecdOrgPlantData' ##NO_TEXT.
ENDCLASS.



CLASS zcl_api_pur_info_record IMPLEMENTATION.

  METHOD create_info_record.
    CLEAR: ev_purchasinginforecord, ev_po_response, rt_error.

    DATA(lv_json_string) = create_json(
      it_pricingcndnrecdscale   = it_pricingcndnrecdscale
      it_recdsuplmntprcgcndn    = it_recdsuplmntprcgcndn
      it_info_rec_prcgcndn      = it_info_rec_prcgcndn
      it_info_rec_prcg_validity = it_info_rec_prcg_validity
      it_info_rec_org_plan_data = it_info_rec_org_plan_data
      it_info_rec_text          = it_info_rec_text
      is_update_info_record     = is_update_info_record ).

    IF lv_json_string IS INITIAL.
      APPEND VALUE #( message = 'No se pudo construir el JSON de salida' ) TO rt_error.
      RETURN.
    ENDIF.

    DATA(lv_uri) = c_uri_header.
    DATA lv_response TYPE string.
    DATA lv_error    TYPE string.


    DATA(lv_status) = zcl_api_request=>post_api_service(
      EXPORTING iv_data        = lv_json_string
                iv_uri         = lv_uri
                iv_destination = 'S4_REG_INFO'"c_destination
      IMPORTING ev_response    = lv_response
                ev_error       = lv_error ).

    IF lv_error IS NOT INITIAL.
      APPEND VALUE #( code = 'HTTP_SEND' message = lv_error target = 'HTTP' ) TO rt_error.
      RETURN.
    ENDIF.

    IF lv_status <> 201.

      DATA ls_odata_response TYPE ty_odata_response.

      TRY.
          /ui2/cl_json=>deserialize(
            EXPORTING json = sanitize_json_booleans( lv_response )
            CHANGING  data = ls_odata_response ).
        CATCH cx_root.
          APPEND VALUE ty_error(
            code    = |{ lv_status }|
            message = lv_response
            target  = 'HTTP_RESPONSE'
          ) TO rt_error.
          RETURN.
      ENDTRY.

      IF ls_odata_response-error-code IS NOT INITIAL.
        APPEND VALUE ty_error(
          code       = ls_odata_response-error-code
          message    = ls_odata_response-error-message-value
          innererror = lv_response
        ) TO rt_error.
      ELSE.
        APPEND VALUE #( code = |HTTP_{ lv_status }| message = lv_response ) TO rt_error.
      ENDIF.
      RETURN.
    ENDIF.

    TYPES: BEGIN OF ty_create_response,
             d TYPE ty_info_record,
           END OF ty_create_response.
    DATA ls_create_response TYPE ty_create_response.

    TRY.
        /ui2/cl_json=>deserialize(
          EXPORTING json = sanitize_json_booleans( lv_response )
          CHANGING  data = ls_create_response ).
      CATCH cx_root INTO DATA(lx_parse_error).
        APPEND VALUE #( message = lx_parse_error->get_text( ) ) TO rt_error.
        RETURN.
    ENDTRY.

    ev_po_response          = ls_create_response-d.
    ev_purchasinginforecord = ev_po_response-purchasinginforecord.
  ENDMETHOD.


  METHOD create_json.
     DATA(ls_info_record) = CORRESPONDING ty_info_record( is_update_info_record ).

    LOOP AT it_info_rec_org_plan_data INTO DATA(ls_org_plan).
      DATA(ls_org_plan_json) = CORRESPONDING ty_info_rec_org_plan_data_json( ls_org_plan ).

      LOOP AT it_info_rec_prcg_validity INTO DATA(ls_validity)
        WHERE purchasinginforecord   = ls_org_plan-purchasinginforecord
          AND purchasingorganization = ls_org_plan-purchasingorganization
          AND plant                  = ls_org_plan-plant.

        DATA(ls_validity_json) = CORRESPONDING ty_info_rec_prcg_validity_json( ls_validity ).

        LOOP AT it_info_rec_prcgcndn INTO DATA(ls_cndn)
          WHERE conditionrecord = ls_validity-conditionrecord.

          DATA(ls_cndn_json) = CORRESPONDING ty_info_rec_prcgcndn_json( ls_cndn ).

          LOOP AT it_pricingcndnrecdscale INTO DATA(ls_scale)
            WHERE conditionrecord           = ls_cndn-conditionrecord
              AND conditionsequentialnumber = ls_cndn-conditionsequentialnumber.
            APPEND ls_scale TO ls_cndn_json-to_purginfopricingcndnrecdscal-results.
          ENDLOOP.

          LOOP AT it_recdsuplmntprcgcndn INTO DATA(ls_suplmnt)
            WHERE conditionrecord           = ls_cndn-conditionrecord
              AND conditionsequentialnumber = ls_cndn-conditionsequentialnumber.
            APPEND ls_suplmnt TO ls_cndn_json-to_purinforecdsuplmntprcgcndn-results.
          ENDLOOP.

          APPEND ls_cndn_json TO ls_validity_json-to_purinforecdprcgcndn-results.
        ENDLOOP.

        APPEND ls_validity_json TO ls_org_plan_json-to_purinforecdprcgcndnvalidity-results.
      ENDLOOP.

      LOOP AT it_info_rec_text INTO DATA(ls_text)
        WHERE purchasinginforecord   = ls_org_plan-purchasinginforecord
          AND purchasingorganization = ls_org_plan-purchasingorganization
          AND plant                  = ls_org_plan-plant.
        APPEND ls_text TO ls_org_plan_json-to_purinforecdpurorgtext-results.
      ENDLOOP.

      APPEND ls_org_plan_json TO ls_info_record-to_purginforecdorgplantdata-results.
    ENDLOOP.

    DATA(lt_name_mapping) = VALUE /ui2/cl_json=>name_mappings(
      ( abap = 'SUPPLIER'                      json = 'Supplier' )
      ( abap = 'MATERIAL'                      json = 'Material' )
      ( abap = 'BASEUNIT'                      json = 'BaseUnit' )
      ( abap = 'PURCHASINGINFORECORD'          json = 'PurchasingInfoRecord' )
      ( abap = 'PURCHASINGINFORECORDCATEGORY'  json = 'PurchasingInfoRecordCategory' )
      ( abap = 'PURCHASINGORGANIZATION'        json = 'PurchasingOrganization' )
      ( abap = 'PURCHASINGGROUP'               json = 'PurchasingGroup' )
      ( abap = 'PLANT'                         json = 'Plant' )
      ( abap = 'CURRENCY'                      json = 'Currency' )
      ( abap = 'STANDARDPURCHASEORDERQUANTITY' json = 'StandardPurchaseOrderQuantity' )
      ( abap = 'MATERIALPLANNEDDELIVERYDURN'   json = 'MaterialPlannedDeliveryDurn' )
      ( abap = 'INVOICEISGOODSRECEIPTBASED'    json = 'InvoiceIsGoodsReceiptBased' )
      ( abap = 'TAXCODE'                       json = 'TaxCode' )
      ( abap = 'NETPRICEAMOUNT'                json = 'NetPriceAmount' )
      ( abap = 'PURGDOCORDERQUANTITYUNIT'      json = 'PurgDocOrderQuantityUnit' )
      ( abap = 'ISDELETED'                     json = 'IsDeleted' )
      ( abap = 'ISMARKEDFORDELETION'           json = 'IsMarkedForDeletion' )
      ( abap = 'TO_PURGINFORECDORGPLANTDATA'   json = 'to_PurgInfoRecdOrgPlantData' )
    ).

    rv_json_string = /ui2/cl_json=>serialize(
      data         = ls_info_record
      compress     = abap_true
      pretty_name  = /ui2/cl_json=>pretty_mode-camel_case
      name_mappings = lt_name_mapping ).

    rv_json_string = unquote_json_booleans( rv_json_string ).
  ENDMETHOD.
  METHOD get_info_record_list.
    IF plant IS NOT INITIAL.
      SELECT a~purchasinginforecord, a~supplier, a~material,
             b~purchasingorganization, b~plant, b~purchasinggroup,
             b~currency, b~materialplanneddeliverydurn
        FROM i_purchasinginforecordtp AS a
        INNER JOIN i_purginforecdorgplantdata AS b
          ON b~purchasinginforecord = a~purchasinginforecord
        WHERE a~supplier              = @supplier
          AND a~material               = @material
          AND b~purchasingorganization = @purchasingorganization
          AND b~plant                  = @plant
        INTO CORRESPONDING FIELDS OF TABLE @rt_info_record.
    ELSE.
      SELECT a~purchasinginforecord, a~supplier, a~material,
             b~purchasingorganization, b~plant, b~purchasinggroup,
             b~currency, b~materialplanneddeliverydurn
        FROM i_purchasinginforecordtp AS a
        INNER JOIN i_purginforecdorgplantdata AS b
          ON b~purchasinginforecord = a~purchasinginforecord
        WHERE a~supplier              = @supplier
          AND a~material               = @material
          AND b~purchasingorganization = @purchasingorganization
        INTO CORRESPONDING FIELDS OF TABLE @rt_info_record.
    ENDIF.
  ENDMETHOD.

  METHOD exists_info_record.
    IF iv_werks IS NOT INITIAL.
      SELECT SINGLE b~purchasinginforecord
        FROM i_purchasinginforecordtp AS a
        INNER JOIN i_purginforecdorgplantdata AS b
          ON b~purchasinginforecord = a~purchasinginforecord
        WHERE a~supplier              = @iv_supplier
          AND a~material               = @iv_material
          AND b~purchasingorganization = @iv_ekorg
          AND b~plant                  = @iv_werks
        INTO @rv_purchasinginforecord.
    ELSE.
      SELECT SINGLE b~purchasinginforecord
        FROM i_purchasinginforecordtp AS a
        INNER JOIN i_purginforecdorgplantdata AS b
          ON b~purchasinginforecord    = a~purchasinginforecord
        WHERE a~supplier               = @iv_supplier
          AND a~material               = @iv_material
          AND b~purchasingorganization = @iv_ekorg
        INTO @rv_purchasinginforecord.
    ENDIF.
  ENDMETHOD.


  METHOD update_info_record.
    " La key real de A_PurgInfoRecdOrgPlantData para esta API OData V2
    " de Private Edition SI son 4 campos: PurchasingInfoRecord,
    " PurchasingInfoRecordCategory, PurchasingOrganization, Plant.
    " Confirmado contra el $metadata real del servicio y contra el
    " catalogo oficial api.sap.com (API_INFORECORD_PROCESS_SRV).
    DATA(lv_uri) = |{ c_uri_org_plant }(PurchasingInfoRecord='{ iv_purchasinginforecord }',| &&
                   |PurchasingInfoRecordCategory='{ iv_category }',PurchasingOrganization='{ iv_ekorg }',| &&
                   |Plant='{ iv_werks }')|.

    " BUG CONOCIDO DE SAP (KBA 3497096 "Error in Odata API:
    " API_INFORECORD_PROCESS_SRV"): si el payload del PATCH trae SOLO
    " los campos a actualizar, el framework generico (SADL/BOPF) no
    " logra enlazar el request con la instancia existente y el update
    " falla (en nuestro caso: el backend terminaba intentando un
    " INSERT en EINA en vez de un UPDATE, visible en SM13 como
    " "Error al insertar en tabla EINA", funcion
    " ME_DB_UPDATE_INFORECORDS). SAP corrige esto a partir de release
    " 2408; mientras tanto, el workaround oficial es repetir los
    " campos de la key TAMBIEN en el body, ademas de en la URL.
    DATA(lt_field) = VALUE string_table(
      ( |"PurchasingInfoRecord": "{ iv_purchasinginforecord }"| )
      ( |"PurchasingInfoRecordCategory": "{ iv_category }"| )
      ( |"PurchasingOrganization": "{ iv_ekorg }"| )
      ( |"Plant": "{ iv_werks }"| ) ).
    IF iv_aplfz IS NOT INITIAL.
      APPEND |"MaterialPlannedDeliveryDurn": "{ iv_aplfz }"| TO lt_field.
    ENDIF.
    IF iv_netpr IS NOT INITIAL.
      APPEND |"NetPriceAmount": "{ iv_netpr }"| TO lt_field.
    ENDIF.
    IF iv_mwskz IS NOT INITIAL.
      APPEND |"TaxCode": "{ iv_mwskz }"| TO lt_field.
    ENDIF.

    " Equivalente al LOEKZ del ECC (it_eina-loekz / it_eine-loekz):
    " en el ECC se limpiaba incondicionalmente en cada actualizacion.
    " Aqui se replica igual: se manda SIEMPRE, no solo cuando se pide
    " explicito. IMPORTANTE: el nombre de propiedad en el nodo
    " org/planta (A_PurgInfoRecdOrgPlantData) es "IsMarkedForDeletion",
    " NO "IsDeleted" (ese nombre solo aplica a la entidad de cabecera
    " A_PurchasingInfoRecord). Usar el nombre equivocado aqui produce
    " el error real: "Eigenschaft 'isDeleted' ist ungueltig".
    APPEND |"IsMarkedForDeletion": { COND string( WHEN iv_isdeleted = abap_true THEN 'true' ELSE 'false' ) }| TO lt_field.

    DATA(lv_body) = |\{ { concat_lines_of( table = lt_field sep = `, ` ) } \}|.

    DATA lv_response TYPE string.
    DATA lv_error    TYPE string.

    DATA(lv_status) = zcl_api_request=>patch_api_service(
      EXPORTING iv_data        = lv_body
                iv_uri         = lv_uri
                iv_destination = 'S4_REG_INFO'"c_destination
      IMPORTING ev_response    = lv_response
                ev_error       = lv_error ).

    IF lv_error IS NOT INITIAL.
      APPEND VALUE #( code = 'HTTP_SEND' message = lv_error target = 'HTTP' ) TO rt_error.
    ELSEIF lv_status <> 200 AND lv_status <> 204.
      APPEND VALUE #( code = |HTTP_{ lv_status }| message = lv_response ) TO rt_error.
    ENDIF.
  ENDMETHOD.
  METHOD upsert_info_record.
    CLEAR: ev_purchasinginforecord, ev_created, rt_error.

    READ TABLE it_info_rec_org_plan_data INTO DATA(ls_org_plan) INDEX 1.
    IF sy-subrc <> 0.
      APPEND VALUE #( message = 'IT_INFO_REC_ORG_PLAN_DATA no puede venir vacía' ) TO rt_error.
      RETURN.
    ENDIF.

    " 1) Validar si existe registro info
    DATA(lv_existing) = exists_info_record(
      iv_supplier = CONV lifnr( ls_org_plan-supplier )
      iv_material = CONV matnr( ls_org_plan-material )
      iv_ekorg    = CONV ekorg( ls_org_plan-purchasingorganization )
      iv_werks    = CONV werks_d( ls_org_plan-plant ) ).

    IF lv_existing IS NOT INITIAL.
      " 2a) Ya existe
      ev_purchasinginforecord = lv_existing.
      ev_created              = abap_false.

       rt_error = update_info_record(
        iv_purchasinginforecord = CONV string( lv_existing )
        iv_ekorg                = ls_org_plan-purchasingorganization
        iv_werks                = ls_org_plan-plant
        iv_aplfz                = ls_org_plan-materialplanneddeliverydurn
        iv_netpr                = ls_org_plan-netpriceamount
        iv_mwskz                = ls_org_plan-taxcode
        iv_category             = ls_org_plan-purchasinginforecordcategory
        iv_isdeleted            = xsdbool( ls_org_plan-ismarkedfordeletion = abap_true ) ).
    ELSE.
      " 2b) No existe se crea registro info
      ev_created = abap_true.
      DATA ls_po_response TYPE ty_info_record.

      rt_error = create_info_record(
        EXPORTING it_pricingcndnrecdscale   = it_pricingcndnrecdscale
                  it_recdsuplmntprcgcndn    = it_recdsuplmntprcgcndn
                  it_info_rec_prcgcndn      = it_info_rec_prcgcndn
                  it_info_rec_prcg_validity = it_info_rec_prcg_validity
                  it_info_rec_org_plan_data = it_info_rec_org_plan_data
                  it_info_rec_text          = it_info_rec_text
                  is_update_info_record     = is_update_info_record
        IMPORTING ev_purchasinginforecord   = ev_purchasinginforecord
                  ev_po_response            = ls_po_response ).
    ENDIF.
  ENDMETHOD.
  METHOD sanitize_json_booleans.
    rv_json = replace(
      val   = iv_json
      regex = `:\s*true\b`
      with  = `:"true"`
      occ   = 0 ).
    rv_json = replace(
      val   = rv_json
      regex = `:\s*false\b`
      with  = `:"false"`
      occ   = 0 ).
  ENDMETHOD.
  METHOD unquote_json_booleans.
    rv_json = replace(
      val   = iv_json
      regex = `:"true"`
      with  = `:true`
      occ   = 0 ).
    rv_json = replace(
      val   = rv_json
      regex = `:"false"`
      with  = `:false`
      occ   = 0 ).
  ENDMETHOD.

ENDCLASS.
