# RegiInfo

Migración a S/4HANA Cloud Private (ABAP Cloud) del reporte clásico
`ZMM_BAPI_PO_CREATE` que crea/actualiza registros info de compras
(EINA/EINE), incluyendo el seteo de `APLFZ` (Planned Delivery Time),
antes hecho vía ME12/`ZMM_CHANGE_CONDITION_INFO`.

## Objeto

- `src/zcl_api_pur_info_record.clas.abap` — clase única y consolidada
  (sin wrapper interfaz/factory separado). Usa `ZCL_API_REQUEST`
  (clase genérica ya existente en el sistema: `POST_API_SERVICE`,
  `PATCH_API_SERVICE`, `DELETE_API_SERVICE`, resuelve destino SM59
  internamente vía `IV_DESTINATION`) para toda la comunicación HTTP.
  Métodos: `CREATE_JSON`, `CREATE_INFO_RECORD`, `GET_INFO_RECORD_LIST`
  (consulta local vía CDS, ya que `ZCL_API_REQUEST` no expone GET),
  `EXISTS_INFO_RECORD`, `UPDATE_INFO_RECORD`.

## Nota importante sobre GET_INFO_RECORD_LIST

El `RETURNING` visto en el sistema real está tipado como
`TY_UPDATE_INFO_RECORD` (estructura única) — no puede ser correcto para
un método que devuelve una "lista". Se corrigió en este archivo a una
tabla de `TY_INFO_RECORD`; falta aplicar esa corrección en el sistema.

También se detectó, en el cuerpo actual de `GET_INFO_RECORD_LIST` en el
sistema, lógica de creación (POST + `IF lv_status = 201` +
`"Purchase Order created"`) que no corresponde a ese método — revisar
si es código de otro objeto pegado como plantilla.

## Pendiente de verificar en sistema real

- Claves de enlace exactas entre las tablas planas del deep-insert
  (asumidas: `CONDITIONRECORD`/`CONDITIONSEQUENTIALNUMBER` y
  `PURCHASINGINFORECORD`/`PURCHASINGORGANIZATION`/`PLANT`).
- Sintaxis exacta de navegación de `XCO_CP_JSON` para parsear la
  respuesta OData V2 (envuelta en `{"d": {...}}`).
- Valores reales de `C_URI_HEADER` / `C_URI_ORG_PLANT` (ya existentes
  en la clase; se asume que apuntan a `A_PurchasingInfoRecord` y
  `A_PurgInfoRecdOrgPlantData` respectivamente).

## Actualización — JSON con /UI2/CL_JSON (no XCO_CP_JSON)

Se reemplazó `XCO_CP_JSON` por `/UI2/CL_JSON`, ya usado en el sistema
real para deserializar la respuesta (`TY_ODATA_RESPONSE`). Para la
serialización de salida se usa `pretty_name = camel_case` +
`name_mappings` explícito solo para los campos críticos del flujo
(Supplier, Material, PurchasingOrganization, Plant,
MaterialPlannedDeliveryDurn, NetPriceAmount, TaxCode, Currency,
PurchasingGroup).

**Riesgo señalado, no resuelto automáticamente:** los campos ABAP están
declarados sin guion bajo (`materialplanneddeliverydurn`), por lo que
`camel_case` no puede reconstruir el PascalCase real de OData sin la
ayuda del `name_mapping`. Verificar en el sistema si además falta
extender el mapping a otros campos usados en producción.

**Pendiente de confirmar:** el nombre del componente que contiene el
payload exitoso en `TY_ODATA_RESPONSE` (asumido `d`, estándar OData V2)
para completar `ev_po_response` / `ev_purchasinginforecord`.

## Corrección — GET_INFO_RECORD_LIST devolvía TY_INFO_RECORD (anidado)

`TY_INFO_RECORD` no tiene `purchasingorganization`/`plant`/`purchasinggroup`
/`currency`/`materialplanneddeliverydurn` como campos planos (van dentro
del nodo anidado `to_purginforecdorgplantdata`), por lo que el
`SELECT ... INTO CORRESPONDING FIELDS OF TABLE` fallaba en activación.
Se agregó un tipo propio `TY_INFO_RECORD_ROW` (y su tabla
`TT_INFO_RECORD_ROW`), plano, solo con los campos que esta consulta
local trae. `GET_INFO_RECORD_LIST` ahora devuelve `TT_INFO_RECORD_ROW`.

## Nuevo — UPSERT_INFO_RECORD (orquestador check-existencia → create/update)

Replica la lógica del reporte ECC original (`ZMM_BAPI_PO_CREATE`):
1. `EXISTS_INFO_RECORD` (equivalente a `BAPI_INFORECORD_GETLIST` + SELECT
   sobre EINE).
2. Si existe → `UPDATE_INFO_RECORD` (equivalente a `ME_UPDATE_INFORECORD`).
3. Si no existe → `CREATE_INFO_RECORD` (equivalente a
   `ME_INITIALIZE_INFORECORD` + `ME_DIRECT_INPUT_INFORECORD` +
   `ME_POST_INFORECORD`).

Este es el método público a invocar desde el consumidor final en vez de
llamar `CREATE_INFO_RECORD`/`UPDATE_INFO_RECORD` por separado.

## Corrección — UPSERT_INFO_RECORD: incompatibilidad de tipos STRING/LIFNR-MATNR

`IS_UPDATE_INFO_RECORD-SUPPLIER`/`-MATERIAL` son `STRING` (así está
tipada toda `TY_UPDATE_INFO_RECORD`), pero `EXISTS_INFO_RECORD` espera
`LIFNR`/`MATNR`. Se agregó `CONV lifnr(...)` / `CONV matnr(...)` en la
llamada dentro de `UPSERT_INFO_RECORD` en vez de debilitar el tipado de
`EXISTS_INFO_RECORD`.

## Corrección — dominio del número de registro info: INFNR, no EBELN

Todas las referencias al "PurchasingInfoRecord" (número de registro
info de compras) estaban tipadas `EBELN` (dominio de número de pedido)
como placeholder. Se corrigió a `INFNR` (dominio correcto), alineado
con lo que ya está tipado así en el sistema real
(`EXISTS_INFO_RECORD`, `UPSERT_INFO_RECORD`). También se agregó
`CONV string(...)` en la llamada a `UPDATE_INFO_RECORD` dentro de
`UPSERT_INFO_RECORD`, mismo patrón que la corrección anterior
(`IV_PURCHASINGINFORECORD` es `STRING` en `UPDATE_INFO_RECORD`).

## Corrección — IV_EKORG/IV_WERKS: EKORG/WERKS_D vs STRING

Mismo patrón otra vez: `UPSERT_INFO_RECORD` tiene `iv_ekorg`/`iv_werks`
tipados por dominio (`EKORG`/`WERKS_D`), pero `UPDATE_INFO_RECORD` los
espera como `STRING`. Se agregó `CONV string(...)` en ambos, en la
llamada dentro de `UPSERT_INFO_RECORD`.

## Nuevo — soporte para IsDeleted (equivalente al LOEKZ del ECC)

En el ECC, `ME_UPDATE_INFORECORD` limpiaba/marcaba
`IT_EINA-LOEKZ`/`IT_EINE-LOEKZ` (indicador de borrado) en cada
actualización. En la API el campo equivalente es `IsDeleted`
(booleano, en `A_PurgInfoRecdOrgPlantData`).

Se agregó `iv_isdeleted TYPE abap_bool OPTIONAL` a `UPDATE_INFO_RECORD`
y se propagó a través de `UPSERT_INFO_RECORD`. Solo se envía
`"IsDeleted": true` en el body cuando se pasa `abap_true` explícito -
no se manda `false` automáticamente cuando el parámetro simplemente no
se pasa (`ABAP_BOOL` no distingue "no pasado" de "false": ambos son el
valor inicial `' '`).

## Ajuste — IsDeleted se manda SIEMPRE en cada update (no condicional)

Corrección sobre la entrada anterior: no es "solo cuando se pide
borrar" - el ECC limpiaba `LOEKZ` de forma incondicional en cada
`ME_UPDATE_INFORECORD`. Ahora `UPDATE_INFO_RECORD` manda
`"IsDeleted": true/false` en TODA actualización. Si el llamador no
pasa `iv_isdeleted`, el default de `ABAP_BOOL` (`abap_false`) ya
produce `"IsDeleted": false`, que es el comportamiento correcto por
defecto (mantener el registro activo).

## Corrección — faltaba IsDeleted/IsMarkedForDeletion en el name_mapping de CREATE_JSON

`ISDELETED` (cabecera, `TY_INFO_RECORD`/`TY_UPDATE_INFO_RECORD`) y
`ISMARKEDFORDELETION` (nodo org/planta, confirmado en la vista CDS
`I_PURGINFORECDORGPLANTDATA`) son dos campos distintos que sufrían el
mismo problema de casing sin mapping explícito
(`camel_case` los habría mandado como `Isdeleted`/`Ismarkedfordeletion`
en vez de `IsDeleted`/`IsMarkedForDeletion`). Agregados ambos al
`name_mapping` de `CREATE_JSON`.

## Corrección importante — deserialización de la respuesta exitosa (201)

Confirmado con prueba real (ver bitácora abajo): la respuesta exitosa
de `A_PurchasingInfoRecord` viene envuelta en `{"d": {...}}` con todos
los campos de `TY_INFO_RECORD`, incluyendo `PurchasingInfoRecord`
asignado, `IsDeleted`, etc.

Se corrigió `CREATE_INFO_RECORD`: en vez de asumir que `TY_ODATA_RESPONSE`
(el tipo ya usado para parsear errores) también tiene un componente
`d`, se usa un tipo local dedicado solo para el caso de éxito
(`ty_create_response`, con `d TYPE ty_info_record`) - evita depender de
una suposición no verificada sobre `TY_ODATA_RESPONSE`.

También se reordenó el manejo de error: si el status no es `201`, se
intenta parsear igual como `TY_ODATA_RESPONSE` para extraer
`code`/`message`/`target` reales del error de negocio (como el
`06/718` que vimos), en vez de solo devolver el body crudo.

### Confirmación de NetPriceAmount
No hacía falta agregar nada nuevo - `TY_INFO_REC_ORG_PLAN_DATA` ya
tiene el campo `netpriceamount`, y el `name_mapping` de `CREATE_JSON`
ya lo mapea a `NetPriceAmount`. Se confirma con prueba real (POST con
`"NetPriceAmount": "1"` incluido) que llegó a `201 Created` con
respuesta completa:
```json
{
  "PurchasingInfoRecord": "5300000523",
  "Supplier": "10122",
  "Material": "100023",
  "IsDeleted": false,
  "BaseUnit": "PI",
  ...
}
```

## Corrección importante — TY_ODATA_RESPONSE no existía en la clase

`TY_ODATA_RESPONSE` nunca estuvo declarado en `ZCL_API_PUR_INFO_RECORD`
- el código visto en pantalla que lo usaba venía de otra clase abierta
en el mismo editor (`ZCL_API_PURCHASE_ORDER` / `ZCL_API_MATERIAL_DOCUMENT`).
Se declaró correctamente en `PRIVATE SECTION`, con la forma real
confirmada por la prueba del error `06/718`:

```json
{"error": {"code": "...", "message": {"lang": "es", "value": "..."}}}
```

Importante: `message` es un objeto (`lang`/`value`), no un string
plano - se corrigió el acceso a `ls_odata_response-error-message-value`.
No se confirmó un nodo `target` en el envelope de error real, así que
se quitó esa asignación (quedaba vacía siempre).

## Corrección — parámetros redundantes en UPSERT_INFO_RECORD

`iv_ekorg`/`iv_werks`/`iv_aplfz`/`iv_netpr`/`iv_mwskz`/`iv_isdeleted`
ya existían dentro de `it_info_rec_org_plan_data` (como
`purchasingorganization`/`plant`/`materialplanneddeliverydurn`/
`netpriceamount`/`taxcode`/`ismarkedfordeletion`) - pedirlos aparte
permitía que quedaran inconsistentes entre sí.

Se eliminaron esos parámetros de `UPSERT_INFO_RECORD`. Ahora se leen
de la primera fila de `IT_INFO_REC_ORG_PLAN_DATA` (que pasa a ser
obligatoria, no `OPTIONAL`, ya que sin ella no hay de dónde derivar
org/planta). El resto de la firma no cambia.

## Corrección importante — CX_SXML_PARSE_ERROR al deserializar booleanos JSON

Confirmado con prueba real (GET a `A_PurgInfoRecdOrgPlantData`): varios
campos de la API son booleanos JSON genuinos sin comillas
(`"InvoiceIsGoodsReceiptBased": true`), pero los campos ABAP
correspondientes (`TY_INFO_REC_ORG_PLAN_DATA` y similares) están
tipados `STRING`. `/UI2/CL_JSON=>DESERIALIZE` no convierte solo un
booleano crudo hacia un campo STRING - lanza `CX_SXML_PARSE_ERROR`.

Se agregó el método privado `SANITIZE_JSON_BOOLEANS`, que entrecomilla
los literales `true`/`false` sin comillas en el JSON crudo antes de
deserializar (vía regex sobre `:\s*true\b` / `:\s*false\b`). Se aplica
en ambos puntos de deserialización de `CREATE_INFO_RECORD` (error y
éxito). `GET_INFO_RECORD_LIST` no lo necesita - usa `SELECT` local, sin
JSON de por medio.

## Corrección — booleanos con comillas en el JSON de SALIDA (request)

Problema inverso al de la deserialización: los campos ABAP son
`STRING` con valores `'true'`/`'false'`, así que `/UI2/CL_JSON=>SERIALIZE`
los entrecomilla en el JSON de salida (`"InvoiceIsGoodsReceiptBased":"true"`),
pero la API espera un booleano JSON genuino sin comillas ahí
(confirmado por la prueba real anterior que sí funcionó con `true` sin
comillas).

Se agregó `UNQUOTE_JSON_BOOLEANS` (inverso de `SANITIZE_JSON_BOOLEANS`),
aplicado al final de `CREATE_JSON` sobre el JSON ya serializado, antes
de devolverlo. Resumen de los dos sanitizadores:
- `SANITIZE_JSON_BOOLEANS`: JSON de entrada (response) → entrecomilla
  `true`/`false` crudos para que encajen en campos `STRING` al
  deserializar.
- `UNQUOTE_JSON_BOOLEANS`: JSON de salida (request) → quita comillas a
  `"true"`/`"false"` para que la API los reciba como booleano real.

## Corrección — `IsDeleted` inválido en `UPDATE_INFO_RECORD` (nodo org/planta)

Error real capturado en el debugger ABAP al hacer PATCH contra
`A_PurgInfoRecdOrgPlantData` (nodo org/planta) con body
`{"MaterialPlannedDeliveryDurn":"2","NetPriceAmount":"498.00","TaxCode":"V0","IsDeleted":false}`:

```
{"error":{"code":"/IWCOR/CX_DS_EP_PROPERTY_ERROR/...",
"message":{"lang":"es","value":"Eigenschaft 'isDeleted' ist ungültig"},...}}
```

("la propiedad 'isDeleted' no es válida").

Causa: `IsDeleted` es el nombre de propiedad del indicador de borrado
en la entidad de **cabecera** `A_PurchasingInfoRecord`. En el nodo de
**organización/planta** `A_PurgInfoRecdOrgPlantData` (sobre la que
`UPDATE_INFO_RECORD` hace el PATCH), el campo equivalente se llama
**`IsMarkedForDeletion`** — ya usado correctamente con ese nombre en el
`name_mapping` de `CREATE_JSON` y confirmado contra la vista CDS
liberada `I_PURGINFORECDORGPLANTDATA` (campo `ISMARKEDFORDELETION`).

Se corrigió `UPDATE_INFO_RECORD`: el literal enviado en el PATCH pasó
de `"IsDeleted"` a `"IsMarkedForDeletion"`. Lección aprendida: aunque
ambas entidades representan "borrado lógico", cada una tiene su propio
nombre de propiedad OData — no se puede asumir el mismo nombre solo
porque el concepto de negocio es el mismo.

## Sincronización — clase real completa subida por Eli (zcl_api_pur_info_record.txt)

Eli subió al repo el contenido completo y actual de la clase tal como
está en su sistema real (incluye evolución no reflejada antes aquí:
`UPDATE_INFO_RECORD` ahora también recibe `iv_category` y arma la key
del PATCH con `PurchasingInfoRecordCategory` incluida). Se tomó ese
archivo como fuente de verdad, se aplicó sobre él el fix de
`IsDeleted` → `IsMarkedForDeletion` (que aún no estaba aplicado ahí) y
se consolidó todo en `src/zcl_api_pur_info_record.clas.abap`,
reemplazando la versión previa del repo que había quedado desactualizada.
El `.txt` temporal se eliminó porque su contenido ya quedó fusionado en
el `.abap`.

También se restauró el uso de la constante `c_destination` en los
llamados a `zcl_api_request=>post_api_service`/`patch_api_service` (en
el `.txt` subido estaban hardcodeados con el literal `'S4_REG_INFO'`,
probablemente dejado así durante una prueba puntual).

## Corrección — `PurchasingInfoRecordCategory` no es parte de la key en el PATCH

Al agregar `PurchasingInfoRecordCategory` como cuarto campo de la key
en la URI del PATCH contra `A_PurgInfoRecdOrgPlantData`, el gateway
respondió:

```
{"error":{"code":"/IWBEP/CM_MGW_RT/022",
"message":{"lang":"es","value":"Please check key fields of URI and payload"},...}}
```

("compruebe los campos clave de la URI y el payload").

Esto contradice documentación pública del SAP Cloud SDK VDM (que
sugiere una key compuesta de 4 campos: `PurchasingInfoRecord`,
`PurchasingInfoRecordCategory`, `PurchasingOrganization`, `Plant`) —
pero esa documentación corresponde a otra variante de la API (SAP
Cloud SDK VDM / S/4HANA Cloud Public), no necesariamente al servicio
OData V2 real `API_INFORECORD_PROCESS_SRV` consumido aquí en Private
Edition.

La prueba real contra el sistema de Eli es la fuente de verdad: con
la key de **3 campos** (`PurchasingInfoRecord`, `PurchasingOrganization`,
`Plant` — sin categoría), el gateway sí resuelve la entidad
correctamente (la prueba anterior llegó hasta validar el payload,
fallando solo por el nombre de propiedad `isDeleted`/`IsMarkedForDeletion`,
lo que confirma que la key de 3 campos es la correcta).

Se revirtió `UPDATE_INFO_RECORD` a la key de 3 campos y se eliminó el
parámetro `iv_category` (y su paso desde `UPSERT_INFO_RECORD`), que ya
no se usa. Lección aprendida: la documentación pública de un VDM/SDK
puede no coincidir con el contrato real de la API OData V2 expuesta en
un sistema Private Edition específico — siempre validar la key real
contra el comportamiento observado en el sistema, no solo contra
documentación externa.

## Ajuste — `iv_category` se conserva como OPTIONAL en `UPDATE_INFO_RECORD`

Corrección sobre el commit anterior: Eli pidió no eliminar el
parámetro `iv_category` de `UPDATE_INFO_RECORD` para no romper otros
llamadores que ya lo estén enviando. Se restauró como
`iv_category TYPE string OPTIONAL` en la firma (y `UPSERT_INFO_RECORD`
lo sigue pasando igual que antes), pero **a propósito no se usa** para
construir `lv_uri` — la key de la URI del PATCH sigue siendo de 3
campos (`PurchasingInfoRecord`, `PurchasingOrganization`, `Plant`),
por la razón explicada en la entrada anterior del README.

## Ajuste — destino de nuevo hardcodeado (sin constante)

Eli pidió dejar el destino como estaba en su versión original: el
literal `'S4_REG_INFO'` directo en `iv_destination` (con
`c_destination` comentado al lado), en vez de la constante, en los dos
llamados a `zcl_api_request` (`post_api_service` en
`CREATE_INFO_RECORD` y `patch_api_service` en `UPDATE_INFO_RECORD`).
Se revirtió el cambio de limpieza hecho antes.

## Corrección — el supuesto anterior sobre la key de 3 campos era incorrecto

Se probó quitar `PurchasingInfoRecordCategory` de la key del PATCH
(dejándola en 3 campos) y el gateway respondió un error de sintaxis
real:

```
{"error":{"code":"005056A509B11EE1B9A8FEC11C21778E",
"message":{"lang":"es","value":"Die Anforderungs-URI enthält ein ungültiges Schlüsselprädikat."}, ...}}
```

("la URI de la solicitud contiene un predicado de clave no válido").

Esto **confirma que `PurchasingInfoRecordCategory` sí es parte de la
key** de `A_PurgInfoRecdOrgPlantData` (4 campos: `PurchasingInfoRecord`,
`PurchasingInfoRecordCategory`, `PurchasingOrganization`, `Plant`),
coincidiendo con la documentación pública del SAP Cloud SDK VDM que se
había descartado antes.

Se corrige: `PurchasingInfoRecordCategory` vuelve a la key de
`UPDATE_INFO_RECORD`, usando `iv_category`. Lección aprendida: el
error anterior (`/IWBEP/CM_MGW_RT/022` "Please check key fields of URI
and payload") con la key de 4 campos **no era por el campo de más**,
sino casi con certeza por el **valor** enviado (`'0'`), que
probablemente no coincide con el valor real almacenado para ese
registro (el dominio `ESOKZ` de categoría de registro info suele
usar blanco `' '` para "estándar", no `'0'`). Queda pendiente
verificar contra el sistema (SE16/CDS `I_PURCHASINGINFORECORDTP`,
campo `PurchasingInfoRecordCategory`) cuál es el valor real para cada
caso de prueba, en vez de asumir `'0'`.

## Confirmación — el valor `'0'` de categoría es correcto (dato real, no asumido)

Eli confirmó con una captura del debugger (estructura
`TY_INFO_REC_ORG_PLAN_DATA` en tiempo de ejecución) que
`PURCHASINGINFORECORDCATEGORY = '0'` es el valor real almacenado para
el registro de prueba usado (`PurchasingOrganization='CR01'`,
`Plant='CR01'`, etc.), y que la prueba con la key de 4 campos
(incluyendo categoría) ya le había funcionado antes. Se cierra así la
duda dejada pendiente en la entrada anterior del README: `'0'` no era
un valor erróneo del llamador, es el dato real del sistema para ese
caso. El fix vigente (`PurchasingInfoRecordCategory` como parte de la
key en `UPDATE_INFO_RECORD`, con 4 campos) es el correcto y coincide
con la prueba exitosa de Eli.

## Confirmación definitiva — key de 4 campos validada contra `$metadata` real

Se consultó el `$metadata` real del servicio
(`/sap/opu/odata/sap/API_INFORECORD_PROCESS_SRV/$metadata`) y se
confirmó la definición oficial de la key del `EntityType`:

```xml
<EntityType Name="A_PurgInfoRecdOrgPlantDataType" ...>
  <Key>
    <PropertyRef Name="PurchasingInfoRecord"/>
    <PropertyRef Name="PurchasingInfoRecordCategory"/>
    <PropertyRef Name="PurchasingOrganization"/>
    <PropertyRef Name="Plant"/>
  </Key>
```

Esto cierra definitivamente la discusión sobre la key: son 4 campos,
en ese orden, tal como ya está implementado en `UPDATE_INFO_RECORD`
desde el commit `97e445f`. Ya no es una suposición ni se basa en
documentación externa (SDK VDM) — es la definición oficial del
servicio en el sistema real.

El error `/IWBEP/CM_MGW_RT/022` visto en una prueba anterior con esta
misma key de 4 campos (y valor de categoría `'0'`, también confirmado
real vía SE16) no se explica por la estructura de la key ni por el
valor de categoría — ambos quedaron verificados como correctos. Puede
deberse a timing/activación (prueba corrida contra una versión
intermedia del código antes de tener ambos fixes - key de 4 campos +
`IsMarkedForDeletion` - aplicados juntos). Pendiente: volver a probar
el PATCH con la versión actual completa de la clase para confirmar si
el error persiste.

## Confirmación oficial — la URL del PATCH es la documentada por SAP

Se validó contra el catálogo oficial de SAP Business Accelerator Hub
(`api.sap.com/api/OP_API_INFORECORD_PROCESS_SRV_0001`) que la
operación de actualización documentada para este servicio es
exactamente:

```
PATCH /A_PurgInfoRecdOrgPlantData(PurchasingInfoRecord='{PurchasingInfoRecord}',PurchasingInfoRecordCategory='{PurchasingInfoRecordCategory}',PurchasingOrganization='{PurchasingOrganization}',Plant='{Plant}')
```

Esto coincide al 100% con la URI que ya construye `UPDATE_INFO_RECORD`
(key de 4 campos). Además, el catálogo confirma que **no existe**
operación PATCH vía navegación desde la cabecera
(`A_PurchasingInfoRecord(...)/to_PurgInfoRecdOrgPlantData(...)` solo
tiene GET y POST documentados, nunca PATCH) — explica por qué esa ruta
alternativa probada fallo con un error de parseo
(`/IWCOR/CX_DS_URI_NOT_MATCHING`, confirmado en el log de Gateway):
simplemente no es una operación valida de este servicio.

Con esto queda descartada por completo la hipótesis de que el
problema sea la construcción de la URI. El error real
(`/IWBEP/CM_MGW_RT/022` "Please check key fields of URI and payload")
debe originarse en una validación de negocio del backend (BOPF) para
esa combinacion de datos especifica, no en la capa de Gateway/OData.
Pendiente: localizar en `/IWFND/ERROR_LOG` la entrada especifica de esa
prueba (componente `MM-PUR-VM-REC`) para ver la excepcion ABAP real
detras del mensaje generico.

## Intento de fix — incluir la key también en el body del PATCH (corrección de alcance)

Se encontró **KBA 3497096** ("Error in Odata API: API_INFORECORD_PROCESS_SRV
**in SAP S/4HANA Cloud Public Edition**"), que describe un síntoma muy
similar al vivido (error `/IWBEP/CM_MGW_RT/022` "Please check key
fields of URI and payload" al modificar el nodo org/planta) y da como
workaround incluir los campos de la key también en el body del PATCH,
no solo en la URL.

**Corrección importante sobre la entrada anterior de este README:**
esa KBA está documentada explícitamente para **S/4HANA Cloud Public
Edition**, no para Private Edition (que es el landscape real de Eli,
S4CORE 108 FPS3). Public Edition y Private Edition son trenes de
release distintos (numeración 240x vs. Feature Pack Stack/Support
Package), y un fix o bug "corregido en el release 2408" de Public
Edition no se traduce automáticamente a una versión/FPS equivalente en
Private Edition. Presentar ese KBA como si aplicara directamente al
sistema de Eli fue un error — no hay (todavía) una nota o KBA
confirmada específicamente para Private Edition que documente este
mismo comportamiento.

Dicho esto, el cambio de código se deja aplicado como **intento a
probar**, no como fix confirmado: el mecanismo de fondo (el framework
genérico OData/SADL necesitando los campos de key también en el body
para enlazar correctamente el PATCH con la instancia existente) es
infraestructura que Public y Private Edition comparten en buena
medida, así que vale la pena probarlo, pero su efectividad en este
sistema queda pendiente de confirmación real por parte de Eli (prueba
en `SM13` después del PATCH), no de una fuente documental.

Cambio aplicado en `UPDATE_INFO_RECORD`: el body del PATCH ahora
siempre incluye `PurchasingInfoRecord`, `PurchasingInfoRecordCategory`,
`PurchasingOrganization` y `Plant` (repitiendo los mismos valores que
ya van en la URL), además de los campos que efectivamente se quieren
actualizar (`MaterialPlannedDeliveryDurn`, `NetPriceAmount`,
`TaxCode`, `IsMarkedForDeletion`).

Lección aprendida (dos lecciones, no una): (1) un `204` (sin
contenido) de un PATCH OData no garantiza que el update realmente se
haya aplicado en las tablas de negocio — hay que revisar `SM13`/el
estado real de los datos. (2) Al citar una KBA o nota de SAP como
causa de un problema, verificar primero para qué edición/release está
escrita — Public Edition y Private Edition no comparten calendario de
fixes, y una coincidencia de síntoma no es prueba de que la causa (ni
el fix) sean los mismos en ambas ediciones.

## Cambio de enfoque — de la API OData a ME_UPDATE_INFORECORD vía objeto Tier 2

Tras no lograr confirmar con certeza la causa del fallo de actualización
diferida (PATCH `204` sin persistir en EINA/EINE), Eli decidió dejar de
usar `API_INFORECORD_PROCESS_SRV` para el **update** y usar en su lugar
la función interna **`ME_UPDATE_INFORECORD`**.

### Investigación previa a la decisión

- **KBA 3497096** ("Error in Odata API: API_INFORECORD_PROCESS_SRV"):
  es de **S/4HANA Cloud Public Edition** — no aplica directamente a
  este landscape (Private Edition). Se mantiene documentada la
  corrección anterior sobre este punto.
- **KBA 3696517** ("There are various incorrect behaviors with API
  API_INFORECORD_PROCESS_SRV"): esta sí aplica a Private Edition.
  Apunta a comportamientos incorrectos en `CL_MM_PUR_INFO_RECORD_HANDLER`
  (el handler de la API) tras el upgrade a S/4HANA 2023, y menciona el
  feature toggle `MM_CM_PIR` ("Core Modernization for Purchasing
  Inforecord") como causa de algunos de esos comportamientos cuando
  queda mal activado. **Se descartó como causa de este caso puntual**:
  Eli confirmó en `FTG_INTERNAL` que `MM_CM_PIR` ya está desactivado en
  este sistema (el estado que la propia KBA recomienda), así que no es
  la explicación del error visto.
- Sin una causa 100% confirmada dentro de la capa de la API, se decide
  no seguir invirtiendo tiempo ahí y usar la vía interna clásica.

### Objetos

1. **`src/zcl_pur_info_record_upd_t2.clas.abap`** (nuevo) — clase
   **Tier 2** (paquete clásico, Standard ABAP; API State = Released
   para que Tier 1 la pueda consumir). Único método público
   `UPDATE_VIA_FM`: lee el EINA/EINE actual (esto arma `YEINA`/`YEINE`,
   los valores "antes"), arma `XEINA`/`XEINE` (los valores "después",
   con `LOEKZ` limpiado incondicionalmente igual que el ECC, y solo
   los campos efectivamente enviados sobreescritos) y llama
   `CALL FUNCTION 'ME_UPDATE_INFORECORD'`.

   Firma de `ME_UPDATE_INFORECORD` confirmada en SE37 (pestaña
   `Cód.fte.` y pestaña `Excep.`, ambas verificadas contra el sistema
   real, no asumidas):
   ```
   IMPORTING
     VALUE(XEINA)       LIKE EINA STRUCTURE EINA
     VALUE(XEINE)       LIKE EINE STRUCTURE EINE
     VALUE(YEINA)       LIKE EINA STRUCTURE EINA
     VALUE(YEINE)       LIKE EINE STRUCTURE EINE
     VALUE(REG_EINA)    LIKE EINA STRUCTURE EINA
     VALUE(XSGT_RPT)    TYPE T_SGTDATA  OPTIONAL
     VALUE(SGT_STK_DAT) TYPE T_EINSGT   OPTIONAL
   ```
   Sin `TABLES` ni `EXCEPTIONS` (confirmado: pestaña `Excep.` vacía) —
   no lanza error de forma síncrona; si algo falla, es en la tarea de
   actualización diferida (V1), igual que ya se vio en `SM13`.

2. **`src/zcl_api_pur_info_record.clas.abap`** (modificado) — **solo
   el cuerpo** de `UPDATE_INFO_RECORD` cambia: en vez de armar
   `lv_body`/`lv_uri` y llamar `zcl_api_request=>patch_api_service`,
   ahora llama a `ZCL_PUR_INFO_RECORD_UPD_T2=>UPDATE_VIA_FM`. La firma
   de `UPDATE_INFO_RECORD` no cambia (mismos parámetros, incluyendo
   `iv_category` que ya se había dejado `OPTIONAL` por pedido de Eli).
   `UPSERT_INFO_RECORD` **no se toca** — ni firma ni cuerpo — para no
   afectar a otros llamadores. `CREATE_INFO_RECORD`,
   `EXISTS_INFO_RECORD`, `GET_INFO_RECORD_LIST` y `CREATE_JSON` tampoco
   cambian: la API sigue usándose para la creación.

### Pendiente de confirmar por Eli antes de llevar a producción

- Crear el paquete Tier 2 (si no existe uno adecuado ya) con versión de
  lenguaje ABAP estándar (no Cloud), crear ahí
  `ZCL_PUR_INFO_RECORD_UPD_T2`, y liberar su API (API State = Released)
  desde ADT para que `ZCL_API_PUR_INFO_RECORD` (Tier 1) la pueda
  consumir sin romper el chequeo de Clean Core.
- Probar el `UPSERT_INFO_RECORD` completo contra el sistema real y
  confirmar en `SM13` si la actualización diferida ahora sí hace
  `UPDATE` en vez de `INSERT`.

## Rediseño — de llamada directa a ME_UPDATE_INFORECORD, a un BO RAP de cola

La llamada directa a `ME_UPDATE_INFORECORD` (vía `ZCL_PUR_INFO_RECORD_UPD_T2`)
funcionó al probarla suelta, pero al invocarla desde dentro de un
behavior real ya desplegado (`ZI_PED_AUT_HEADER`) produjo un dump:

```
Runtime Error: BEHAVIOR_ILLEGAL_STATEMENT
Statement "RAISE ENTITY EVENT" is not allowed with this status.
Program: CL_BP_R_PURCHASINGINFORECORDTPCP
Execution takes place in a transactional context: A BO implementation
is active for "ZI_PED_AUT_HEADER". Statement "RAISE ENTITY EVENT" is
therefore forbidden.
```

**Causa:** `ME_UPDATE_INFORECORD`, en este release, termina ejecutando
`RAISE ENTITY EVENT` sobre el BO RAP estándar del registro info
(`CL_BP_R_PURCHASINGINFORECORDTPCP`) — eso solo es legal dentro de la
fase `Save` del *propio* LUW/BO. Al invocarse anidado dentro de la
transacción ya abierta de otro BO, RAP lo rechaza.

Se evaluó envolver la llamada en `CALL FUNCTION ... DESTINATION 'NONE'`
(sesión interna nueva = LUW separado) con un `COMMIT WORK AND WAIT` -
pero esto también es ilegal: el propio dump documenta que "operations
that result in the commit of the primary DB connection (such as RFC,
HTTP, WAIT...) are not permitted" dentro de ningún behavior, ni
siquiera en su fase de guardado. Cualquier mecanismo que fuerce un
commit (RFC, HTTP, WAIT) revienta igual.

**Requisito real:** una solución reutilizable desde *cualquier*
behavior, sin importar desde cuál se llame ni en qué fase. La única vía
que RAP permite de forma segura en cualquier fase (validación,
determinación, acción) es EML (`MODIFY ENTITIES`) hacia otro BO -
nunca SQL directo en conexión primaria, ni RFC/commit.

### Arquitectura nueva: BO RAP de cola + ME_UPDATE_INFORECORD vía "IN UPDATE TASK"

En vez de ejecutar el update de una, `UPSERT_INFO_RECORD` ahora
**encola la solicitud** en un BO RAP propio (`ZC_PIR_UPD_QUEUE`) vía
`MODIFY ENTITIES` estándar - legal desde cualquier fase de cualquier
behavior. Ese BO, en su propio método `SAVE` (ahí sí es legal), ejecuta
`CALL FUNCTION 'Z_FM_UPDATE_INFORECORD' IN UPDATE TASK` - que se
"engancha" al `COMMIT WORK` de quien sea que orqueste la transacción
completa (el llamador mismo si es standalone, o el behavior anidante
si se invoca desde dentro de otro BO). Importante: `UPSERT_INFO_RECORD`
**no hace `COMMIT ENTITIES`** - esa responsabilidad queda, como
siempre en EML, en quien orquesta la transacción completa.

Si la transacción completa del llamador termina en rollback, la
solicitud encolada también se revierte (no queda huérfana), porque RAP
coordina el guardado de todos los BOs participantes como una sola
secuencia.

### Objetos nuevos

1. **Tabla `ZPIR_UPD_QUEUE`** (`cds/zpir_upd_queue.tabl.txt`) -
   persistencia de la cola: `request_uuid` (key), datos del registro
   info a actualizar, `status` (`N`uevo/`P`rocesado/`E`rror),
   `error_message`, `created_at`.
2. **Vista CDS de interfaz `ZI_PIR_UPD_QUEUE`**
   (`cds/zi_pir_upd_queue.ddls.txt`).
3. **Behavior Definition de interfaz** (`cds/zi_pir_upd_queue.bdef.txt`)
   - unmanaged, implementación en `ZBP_PIR_UPD_QUEUE`.
4. **`ZBP_PIR_UPD_QUEUE`** (`src/zbp_pir_upd_queue.clas.abap`) - objeto
   **Tier 2** (paquete clásico, Standard ABAP, API State = Released).
   `CREATE` solo arma datos/key en memoria; `SAVE` inserta en
   `ZPIR_UPD_QUEUE` y dispara `Z_FM_UPDATE_INFORECORD` `IN UPDATE TASK`.
5. **Vista CDS de proyección `ZC_PIR_UPD_QUEUE`**
   (`cds/zc_pir_upd_queue.ddls.txt`) - **API State = Released** (se
   marca desde ADT, no en el código fuente).
6. **Behavior Definition de proyección**
   (`cds/zc_pir_upd_queue.bdef.txt`) - expone `create`.
7. **Function Module `Z_FM_UPDATE_INFORECORD`**
   (`src/z_fm_update_inforecord.fugr.abap`) - objeto **Tier 2**, tipo de
   procesamiento "Módulo de actualización" (no RFC). Contiene la lógica
   que antes tenía `ZCL_PUR_INFO_RECORD_UPD_T2` (leer `EINA`/`EINE`,
   armar `XEINA`/`XEINE`, `CALL FUNCTION 'ME_UPDATE_INFORECORD'`), y al
   final actualiza `STATUS`/`ERROR_MESSAGE` en `ZPIR_UPD_QUEUE`.
8. **`ZCL_API_PUR_INFO_RECORD`** (modificado) - `UPDATE_INFO_RECORD`
   ahora hace `MODIFY ENTITIES OF zc_pir_upd_queue ENTITY ... CREATE`
   en vez de llamar a un objeto Tier 2 directo. Firma pública sin
   cambios. `UPSERT_INFO_RECORD` tampoco cambia.

### Eliminado

- **`ZCL_PUR_INFO_RECORD_UPD_T2`** - su lógica se trasladó íntegra al
  function module `Z_FM_UPDATE_INFORECORD`. Se elimina del repo para no
  duplicar código; debe eliminarse también en el sistema real.

### Pendiente de validar por Eli

- Activar los objetos RAP nuevos en ADT (es normal que el quick-fix
  pida algún ajuste menor de sintaxis en objetos RAP creados por
  primera vez en este repo).
- Marcar `ZC_PIR_UPD_QUEUE` (vista y behavior definition de proyección)
  con API State = Released.
- Crear/usar el grupo de funciones Tier 2 para `Z_FM_UPDATE_INFORECORD`
  y marcarlo como "Módulo de actualización" en sus atributos.
- Probar `UPSERT_INFO_RECORD` desde dentro de un behavior real (el
  mismo `ZI_PED_AUT_HEADER` que dio el dump) y confirmar que ya no
  revienta, y que `SM13`/el contenido de `ZPIR_UPD_QUEUE` muestren el
  update aplicado correctamente.
