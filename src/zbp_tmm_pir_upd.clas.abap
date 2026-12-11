CLASS zbp_tmm_pir_upd DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF zr_tmm_pir_upd
  INHERITING FROM cl_abap_behavior_handler.

* Objeto Tier 2 (paquete clasico, Standard ABAP) - API State: Released,
* para que la vista de proyeccion ZC_TMM_PIR_UPD (y con ella, el
* MODIFY ENTITIES que hace ZCL_API_PUR_INFO_RECORD) se pueda consumir
* desde Tier 1.
*
* Fase de interaccion (CREATE): solo arma los datos y genera la key,
* sin tocar la base de datos todavia.
*
* Fase de guardado (SAVE): aqui si se persiste en ZTMM_PIR_UPD y se
* dispara CALL FUNCTION 'ZFM_TMM_PIR_UPD' IN UPDATE TASK -
* legal en este punto porque "IN UPDATE TASK" solo esta permitido
* dentro del metodo SAVE de un BO. Este call se engancha al
* COMMIT WORK que sea (el del propio llamador si se invoca standalone,
* o el de la secuencia de guardado coordinada de RAP si se invoca
* desde dentro de otro behavior).

  PRIVATE SECTION.
    DATA gt_to_create TYPE STANDARD TABLE OF ztmm_pir_upd WITH EMPTY KEY.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE PirUpdQueue.

    METHODS save FOR SAVE.

ENDCLASS.


CLASS zbp_tmm_pir_upd IMPLEMENTATION.

  METHOD create.

    LOOP AT entities INTO DATA(ls_entity).
      DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

      APPEND VALUE #( request_uuid                = lv_uuid
                       purchasinginforecord        = ls_entity-%data-PurchasingInfoRecord
                       purchasingorganization      = ls_entity-%data-PurchasingOrganization
                       plant                       = ls_entity-%data-Plant
                       category                    = ls_entity-%data-Category
                       materialplanneddeliverydurn = ls_entity-%data-MaterialPlannedDeliveryDurn
                       netpriceamount              = ls_entity-%data-NetPriceAmount
                       taxcode                     = ls_entity-%data-TaxCode
                       ismarkedfordeletion         = ls_entity-%data-IsMarkedForDeletion
                       status                      = 'N' ) TO gt_to_create.

      APPEND VALUE #( %cid              = ls_entity-%cid
                       %key-RequestUuid = lv_uuid
                       %data            = CORRESPONDING #( ls_entity-%data )
                       %data-RequestUuid = lv_uuid
                       %data-Status      = 'N' ) TO mapped-pirupdqueue.
    ENDLOOP.

  ENDMETHOD.


  METHOD save.

    CHECK gt_to_create IS NOT INITIAL.

    INSERT ztmm_pir_upd FROM TABLE @gt_to_create.

    LOOP AT gt_to_create INTO DATA(ls_row).
      CALL FUNCTION 'ZFM_TMM_PIR_UPD' IN UPDATE TASK
        EXPORTING
          iv_request_uuid         = ls_row-request_uuid
          iv_purchasinginforecord = ls_row-purchasinginforecord
          iv_ekorg                = ls_row-purchasingorganization
          iv_werks                = ls_row-plant
          iv_category             = ls_row-category
          iv_aplfz                = ls_row-materialplanneddeliverydurn
          iv_netpr                = ls_row-netpriceamount
          iv_mwskz                = ls_row-taxcode
          iv_isdeleted            = ls_row-ismarkedfordeletion.
    ENDLOOP.

    CLEAR gt_to_create.

  ENDMETHOD.

ENDCLASS.
