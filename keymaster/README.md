# UMI QTI wrapped storage-key compatibility

Validated in OrangeFox with the installed Qualcomm Keymaster 4.0 backend:
STORAGE_KEY only: generate=0, export=-17, delete=0.
STORAGE_KEY plus FBE_ICE: generate=0, export=0, delete=0.
Through this wrapper: both variants generate/export/delete=0.

generateKey adds vendor BOOL tag 16201 only for STORAGE_KEY=true when the tag
is absent. All other Keymaster 4.0 calls and caller-supplied ICE values are retained.
The QTI local factory and all proprietary backend libraries remain unchanged.
This change does not repair previously generated key blobs.

For aospa_umi only, device.mk includes the new binary and explicitly retains
libqtikeymaster4. The new binary overrides the stock binary package. The existing
vendor copy rule selects this RC at the stock RC destination; other products
continue using the stock RC. There is no second init RC or second default HAL.
The service keeps keymaster-4-0, early_hal, system/system+drmrpc and the existing
vendor_hal_keymaster_qti_exec label. No shared policy or platform source is changed.

Recovery validation is complete. Normal Android boot, linker namespace, vendor
packaging, SELinux build and boot-time behavior still require validation.
Do not erase metadata or replace existing encryption keys as part of this patch.

Public implementation references reviewed before this integration:
https://github.com/gpablo1/android_vendor_xiaomi_sm8250-common
https://github.com/LineageOS/android_hardware_interfaces/blob/lineage-24.0/keymaster/4.0/IKeymasterDevice.hal
https://android.googlesource.com/platform/hardware/interfaces/+/master/keymaster/4.0/types.hal
