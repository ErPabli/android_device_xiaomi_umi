# UMI Keymaster storage diagnostic — review before execution

This is a standalone HIDL 4.0 client, not a replacement service or a ROM patch.
It has not been compiled against the ServerHive Android tree or executed on a device.
No user repository has been modified.

It requests two NEW disposable AES-256 storage keys from `default`:

- A: ALGORITHM AES, KEY_SIZE 256, PURPOSE ENCRYPT and DECRYPT, STORAGE_KEY.
- B: exactly A plus Qualcomm BOOL tag `(7 << 28) | 16201` (FBE_ICE).

It attempts RAW export only for a successful generation returning a nonempty blob.
It never prints or saves blobs, exported material, existing keys, or metadata contents.
It requests `deleteKey` only for blobs returned by these two generation calls. If A
reports a cleanup failure, B is not generated. An RAII
guard retries cleanup if the first request fails. **Cleanup is not guaranteed**:
HAL/transport failure or termination can prevent deletion, including a generation
that succeeds remotely but whose callback is lost. This is an active TEE operation,
not a read-only test. Obtain explicit approval to run it after reviewing this code.
It must not be run until authorized. The acknowledgement argument is an additional
execution guard, not a substitute for approval.

Build preparation, once approved to add diagnostics to an allowed device repository:
put these two source files in its own subdirectory scanned by Soong, then explicitly
build module `umi_keymaster_storage_probe` using the already configured build shell.
Do not add it to PRODUCT_PACKAGES. No init service is included. `installable: false`
keeps this module out of the product vendor/bin and vendor image; its binary is found
under its Soong intermediates after an explicit build. It builds only for 64-bit.
The binary requires access to the existing Keymaster HIDL service. `tryGetService`
does not wait for an absent service to register.
Do not change SELinux or start a replacement HAL to make this test work.

The executable refuses HAL access without the exact argument `--allow-tee-test`.
No execution command is prescribed until authorization and the build are reviewed.

Output: exactly eight application stdout lines: GENA, EXPORTA, DELA, GENB, EXPORTB,
DELB, RESULTADO, RC. HAL/framework diagnostics can independently appear on stderr or
logcat. Capture them to a log if terminal output must remain bounded. `100001` means
not attempted/no callback; `100002` means transport failure. Other codes are HAL codes.
RC=0 means the comparisons completed without a reported transport/cleanup failure;
it does not mean exports succeeded. Inspect both generation and export codes.
Any failed DEL requires retaining the result for follow-up, not calling deleteAllKeys.

Primary references checked:

- HIDL 4.0 KeyParameter union `f.boolValue`, enum/integer fields:
  https://android.googlesource.com/platform/hardware/interfaces/+/master/keymaster/4.0/types.hal
- HIDL generateKey/exportKey/deleteKey signatures:
  https://android.googlesource.com/platform/hardware/interfaces/+/57b63bd35606007d7f97d2b2098aec2d150859a4/keymaster/4.0/IKeymasterDevice.hal
- STORAGE_KEY BOOL 722 (introduced in 4.1, explicitly cast for legacy QTI 4.0):
  https://android.googlesource.com/platform/hardware/interfaces/+/master/keymaster/4.1/types.hal
- Existing QTI ICE generation practice:
  https://github.com/Corvus-AOSP/android_system_vold/blob/13/KeyStorage.cpp
- CLO generator under investigation:
  https://git.codelinaro.org/clo/la/platform/system/vold/-/blob/7d163651aff155848091dbf2cfef070b2a2d7b50/KeyUtil.cpp

Interpretation limit: this directly tests the vendor HAL and bypasses keystore2
compatibility translation. If B succeeds and A fails, that supports a missing ICE
generation tag; it does not yet validate a wrapper, existing blobs, fscrypt FBE v1
descriptor construction, or complete ROM boot.
