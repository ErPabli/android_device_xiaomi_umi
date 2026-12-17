# aospa_umi_vanilla: FRP, bloqueo de pantalla y huella

Variante sin GApps/GMS de AOSPA Calcite para el Xiaomi Mi 10 (`umi`), pensada para
funcionar como una ROM Vanilla china: sin asistente de Google, sin cuenta y sin FRP
de Google. Estado verificado con la build CLO-UMI-1324 (user/release-keys).

English summary: this Vanilla build has no Google services, so nothing arms Android's
Factory Reset Protection (FRP). On a clean install the lock pattern and the fingerprint
can be created on first boot. The section "Si vienes de una ROM con FRP armado" explains
how to clear a FRP that was armed by a previous GApps ROM.

## Comportamiento esperado (instalación limpia)

- `CLOUmiVanillaProvision` sustituye al asistente. No pide cuenta ni verificación.
- Se puede crear el patrón/PIN y registrar la huella en el primer arranque.
- Probado en el Mi 10: tras `Format Data` con la partición `frp` sin credencial, la
  provisión termina sola (`device_provisioned=1`, `user_setup_complete=1`), el patrón
  nuevo se crea sin errores y la huella se registra y autentica.

## Por qué no se arma el FRP en la Vanilla (código de frameworks/base del árbol)

- El FRP de Android tiene dos capas. La primera es un secreto de 32 bytes en la
  partición `frp` (`PersistentDataBlockService`); si no es el de por defecto (ceros) y
  `/data/system/frp_secret` no lo tiene, el FRP queda activo tras un borrado.
- Solo el paquete de `config_persistentDataPackageName` puede cambiar ese secreto. En
  AOSP el valor está vacío y en la Vanilla `dumpsys persistent_data_block` muestra
  `mAllowedUid: -1`, así que nadie puede armarlo. En las builds GApps lo arma GMS
  (SIN VERIFICAR qué overlay lo configura).
- La segunda capa guarda un handle de la credencial al crear el bloqueo
  (`config_enableCredentialFactoryResetProtection`, true por defecto). Solo se verifica
  si la primera capa está activa.
- Mientras el FRP esté activo, `LockSettingsService.enforceFrpNotActive` impide crear
  bloqueo con `SecurityException: Cannot change credential while factory reset
  protection is active`. Sin bloqueo no se puede registrar la huella.

## Si vienes de una ROM con FRP armado (GApps u otra con cuenta Google)

Síntomas: no se puede crear patrón/PIN, la huella no se registra, y
`adb shell dumpsys persistent_data_block` muestra `FRP state: true`.

`Format Data` NO lo arregla: el FRP vive en la partición `frp`, fuera de `/data`.

La provisión Vanilla muestra, cuando el FRP bloquea, un diálogo con el botón
"Continuar de todos modos". Solo cierra el asistente; el bloqueo seguirá sin poder
crearse hasta limpiar `frp` (botón sin probar en el móvil, SIN VERIFICAR).

Para limpiar `frp` (borra la protección: hazlo solo en un móvil que sea tuyo), desde el
recovery (OrangeFox) con ADB activo y el PC conectado:

    adb shell "dd if=/dev/block/by-name/frp of=/tmp/frp-backup.img bs=4096"
    adb pull /tmp/frp-backup.img frp-backup.img
    adb shell "dd if=/dev/zero of=/dev/block/by-name/frp bs=4096 count=128"

`frp` mide 524288 bytes (128 bloques de 4096) en el Mi 10 y es `/dev/block/sda9`
(`ls -l /dev/block/by-name/frp`). Comprueba el tamaño antes. Reinicia al sistema;
`adb shell dumpsys persistent_data_block` debe mostrar `FRP state: false`.

Efecto secundario conocido: el flag OEM-unlock de la partición queda a 0. El bootloader
sigue desbloqueado; no afecta al arranque.

Otros recoveries (por ejemplo Lineage Recovery) incluyen `wipe-frp`; en OrangeFox no
está comprobado, usa `dd`.

## Qué NO hace esta ROM

- No incluye el bloqueo de activación de Mi Account (Find Device) ni ningún bloqueo en
  la nube: no hay servicio que lo respalde en una ROM no oficial.
- No toca el FRP de ninguna otra manera: sigue el comportamiento de AOSP.
