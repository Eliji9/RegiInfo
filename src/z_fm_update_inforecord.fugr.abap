* Objeto Tier 2 (paquete clasico, Standard ABAP).
* Function Module. En SE37, pestana "Atributos": tipo de procesamiento
* = "Modulo de actualizacion" (Update Module) - NO "Normal" ni
* "Remote-Enabled" - eso es lo que permite invocarlo con
* "IN UPDATE TASK" desde ZBP_PIR_UPD_QUEUE=>SAVE.
*
* Crear dentro de un grupo de funciones del paquete Tier 2
* (p. ej. ZFG_PIR_UPDATE, o el que ya tengas para este tipo de
* objetos).

FUNCTION z_fm_update_inforecord.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_REQUEST_UUID) TYPE SYSUUID_X16
*"     VALUE(IV_PURCHASINGINFORECORD) TYPE STRING
*"     VALUE(IV_EKORG) TYPE STRING
*"     VALUE(IV_WERKS) TYPE STRING
*"     VALUE(IV_CATEGORY) TYPE STRING OPTIONAL
*"     VALUE(IV_APLFZ) TYPE STRING OPTIONAL
*"     VALUE(IV_NETPR) TYPE STRING OPTIONAL
*"     VALUE(IV_MWSKZ) TYPE STRING OPTIONAL
*"     VALUE(IV_ISDELETED) TYPE ABAP_BOOL OPTIONAL
*"----------------------------------------------------------------------

  DATA: ls_eina_old TYPE eina,
        ls_eine_old TYPE eine,
        ls_eina_new TYPE eina,
        ls_eine_new TYPE eine,
        lv_status   TYPE char1   VALUE 'P',
        lv_error    TYPE string.

  SELECT SINGLE * FROM eina
    INTO ls_eina_old
    WHERE infnr = iv_purchasinginforecord.

  IF sy-subrc <> 0.
    lv_status = 'E'.
    lv_error  = |No existe EINA para { iv_purchasinginforecord }|.

  ELSE.
    SELECT SINGLE * FROM eine
      INTO ls_eine_old
      WHERE infnr = iv_purchasinginforecord
        AND ekorg = iv_ekorg
        AND werks = iv_werks
        AND esokz = iv_category.

    IF sy-subrc <> 0.
      lv_status = 'E'.
      lv_error  = |No existe EINE para { iv_purchasinginforecord }/{ iv_ekorg }/{ iv_werks }|.

    ELSE.
      " --- Construir XEINA/XEINE ("despues") ---
      " LOEKZ se limpia incondicionalmente en cada actualizacion, y
      " solo se sobreescriben los campos que el llamador efectivamente
      " envio (no iniciales).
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

      IF iv_isdeleted = abap_true.
        ls_eina_new-loekz = abap_true.
        ls_eine_new-loekz = abap_true.
      ENDIF.

      CALL FUNCTION 'ME_UPDATE_INFORECORD'
        EXPORTING
          xeina    = ls_eina_new
          xeine    = ls_eine_new
          yeina    = ls_eina_old
          yeine    = ls_eine_old
          reg_eina = ls_eina_old.
    ENDIF.
  ENDIF.

  " Este modulo corre dentro de la tarea de actualizacion diferida
  " (V1), igual que ME_DB_UPDATE_INFORECORDS - el UPDATE siguiente se
  " consolida junto con todo lo demas en el mismo commit, y deja
  " registrado el resultado para poder revisarlo despues (via la
  " vista/BO de la cola, sin depender de SM13).
  UPDATE zpir_upd_queue
    SET status        = lv_status
        error_message = lv_error
    WHERE request_uuid = iv_request_uuid.

ENDFUNCTION.
