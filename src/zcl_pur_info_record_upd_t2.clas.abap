CLASS zcl_pur_info_record_upd_t2 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

* Objeto Tier 2 (paquete clasico, Standard ABAP) - API State: Released.
* Unica responsabilidad: invocar la funcion interna ME_UPDATE_INFORECORD
* (la misma que usaba ME12/el programa ECC original) para actualizar
* EINA/EINE, evitando pasar por la capa de la API OData
* (API_INFORECORD_PROCESS_SRV / CL_MM_PUR_INFO_RECORD_HANDLER), que es
* donde la KBA 3696517 ("There are various incorrect behaviors with API
* API_INFORECORD_PROCESS_SRV") documenta comportamientos incorrectos en
* Private Edition tras el upgrade a 2023.
*
* ME_UPDATE_INFORECORD no tiene EXCEPTIONS (confirmado: pestana Excep.
* vacia en SE37) - no lanza error de forma sincrona. Si algo falla,
* ocurre en la tarea de actualizacion diferida (V1), tal como ya se vio
* en SM13 (funcion ME_DB_UPDATE_INFORECORDS, reporte LMEIUU12).
*
* Firma de ME_UPDATE_INFORECORD (confirmada en SE37, pestana Cod.fte.):
*   IMPORTING
*     VALUE(XEINA)       LIKE EINA STRUCTURE EINA
*     VALUE(XEINE)       LIKE EINE STRUCTURE EINE
*     VALUE(YEINA)       LIKE EINA STRUCTURE EINA
*     VALUE(YEINE)       LIKE EINE STRUCTURE EINE
*     VALUE(REG_EINA)    LIKE EINA STRUCTURE EINA
*     VALUE(XSGT_RPT)    TYPE T_SGTDATA  OPTIONAL
*     VALUE(SGT_STK_DAT) TYPE T_EINSGT   OPTIONAL
*   (sin TABLES ni EXCEPTIONS)
*
* Convencion X/Y confirmada contra el codigo real de ZMM_BAPI_PO_CREATE:
* X = valores NUEVOS (despues del cambio), Y = valores VIEJOS (antes).
* REG_EINA se arma igual que en el ECC: copia del EINA viejo (antes de
* limpiar LOEKZ), no del nuevo - se replica tal cual, sin "corregir" esa
* asimetria, porque es el comportamiento real ya probado por anios en
* produccion via ME12.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_error,
             code    TYPE string,
             message TYPE string,
             target  TYPE string,
           END OF ty_error,
           tt_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY.

    CLASS-METHODS update_via_fm
      IMPORTING iv_purchasinginforecord TYPE string
                iv_ekorg                TYPE string
                iv_werks                TYPE string
                iv_category             TYPE string OPTIONAL
                iv_aplfz                TYPE string OPTIONAL
                iv_netpr                TYPE string OPTIONAL
                iv_mwskz                TYPE string OPTIONAL
                iv_isdeleted            TYPE abap_bool OPTIONAL
      RETURNING VALUE(rt_error)         TYPE tt_error.

ENDCLASS.


CLASS zcl_pur_info_record_upd_t2 IMPLEMENTATION.

  METHOD update_via_fm.

    DATA: ls_eina_old TYPE eina,
          ls_eine_old TYPE eine,
          ls_eina_new TYPE eina,
          ls_eine_new TYPE eine.

    " --- Leer el estado actual: esto arma YEINA/YEINE ("antes") ---
    SELECT SINGLE * FROM eina
      INTO ls_eina_old
      WHERE infnr = iv_purchasinginforecord.

    IF sy-subrc <> 0.
      APPEND VALUE #( code    = 'NOT_FOUND'
                       message = |No existe EINA para { iv_purchasinginforecord }|
                       target  = 'PurchasingInfoRecord' ) TO rt_error.
      RETURN.
    ENDIF.

    SELECT SINGLE * FROM eine
      INTO ls_eine_old
      WHERE infnr = iv_purchasinginforecord
        AND ekorg = iv_ekorg
        AND werks = iv_werks
        AND esokz = iv_category.

    IF sy-subrc <> 0.
      APPEND VALUE #( code    = 'NOT_FOUND'
                       message = |No existe EINE para { iv_purchasinginforecord }/{ iv_ekorg }/{ iv_werks }|
                       target  = 'PurchasingOrganization' ) TO rt_error.
      RETURN.
    ENDIF.

    " --- Construir XEINA/XEINE ("despues") ---
    " Mismo patron que ZMM_BAPI_PO_CREATE: LOEKZ se limpia
    " incondicionalmente en cada actualizacion (igual que el ECC lo
    " hacia con IT_EINA-LOEKZ / IT_EINE-LOEKZ), y solo se sobreescriben
    " los campos que el llamador efectivamente envio (no iniciales).
    ls_eina_new = ls_eina_old.
    ls_eina_new-loekz = space.

    ls_eine_new = ls_eine_old.
    ls_eine_new-loekz = space.

    IF iv_aplfz IS NOT INITIAL.
      ls_eine_new-aplfz = iv_aplfz.
    ENDIF.
    IF iv_netpr IS NOT INITIAL.
      ls_eine_new-netpr = iv_netpr.
    ENDIF.
    IF iv_mwskz IS NOT INITIAL.
      ls_eine_new-mwskz = iv_mwskz.
    ENDIF.

    " Equivalente al IsMarkedForDeletion de la API: si se pide
    " explicito, prevalece sobre el "limpiar LOEKZ" de arriba.
    IF iv_isdeleted = abap_true.
      ls_eina_new-loekz = 'X'.
      ls_eine_new-loekz = 'X'.
    ENDIF.

    CALL FUNCTION 'ME_UPDATE_INFORECORD'
      EXPORTING
        xeina    = ls_eina_new
        xeine    = ls_eine_new
        yeina    = ls_eina_old
        yeine    = ls_eine_old
        reg_eina = ls_eina_old.

  ENDMETHOD.

ENDCLASS.
