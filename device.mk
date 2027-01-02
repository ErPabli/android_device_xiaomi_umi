#
# Copyright (C) 2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Fingerprint
TARGET_HAS_UDFPS := true

# Inherit from sm8250-common
$(call inherit-product, device/xiaomi/sm8250-common/kona.mk)

# CLO-UMI-1260: stock SM8250 QTI HIDL Bluetooth audio sessions consume
# AVDTP delay in 100us units and convert to ms internally. Use CLO's
# existing legacy compatibility option; keep AOSP HIDL/AIDL in ns.
$(call soong_config_set_bool,qssi_bluetooth,enable_delay_in_ms,true)

# CLO-UMI-1055: install UMI's stock FM HIDL library in /odm/lib64 via Soong,
# avoiding the generated HIDL interface module's /vendor/lib64 install path.
PRODUCT_PACKAGES += vendor.qti.hardware.fm@1.0-umi

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxhdpi

# Audio configs
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/audio/,$(TARGET_COPY_OUT_VENDOR)/etc)

# Boot animation
TARGET_SCREEN_HEIGHT := 2340
TARGET_SCREEN_WIDTH := 1080

# Camera
PRODUCT_PACKAGES += \
    libMegviiFacepp-0.5.2 \
    libmegface \
    libpiex_shim

# Display
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,qdcm_calib_data_*.xml,$(LOCAL_PATH)/qdcm/,$(TARGET_COPY_OUT_VENDOR)/etc/)

# DSP Volume Synchronizer
PRODUCT_PACKAGES += \
    DSPVolumeSynchronizer

# Call volume boost (opt-in, earpiece only)
PRODUCT_PACKAGES += \
    UmiVoiceBoost

# Init
$(call soong_config_set,xiaomi_kona,variant_lib,//$(LOCAL_PATH):libvariant_xiaomi_umi)

# Overlays
PRODUCT_PACKAGES += \
    ApertureOverlayDevice \
    FrameworkResOverlayDevice \
    SystemUIOverlayDevice

DEVICE_PACKAGE_OVERLAYS += \
    $(LOCAL_PATH)/overlay \
    $(LOCAL_PATH)/overlay-lineage

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.sensor.barometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.barometer.xml

# UMI always has NFC; do not rely on the optional ODM SKU selector.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.nfc.ese.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/android.hardware.nfc.ese.xml \
    frameworks/native/data/etc/android.hardware.nfc.hce.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/android.hardware.nfc.hce.xml \
    frameworks/native/data/etc/android.hardware.nfc.hcef.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/android.hardware.nfc.hcef.xml \
    frameworks/native/data/etc/android.hardware.nfc.uicc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/android.hardware.nfc.uicc.xml \
    frameworks/native/data/etc/android.hardware.nfc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/android.hardware.nfc.xml \
    frameworks/native/data/etc/android.hardware.se.omapi.ese.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/android.hardware.se.omapi.ese.xml \
    frameworks/native/data/etc/com.android.nfc_extras.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/com.android.nfc_extras.xml \
    frameworks/native/data/etc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/com.nxp.mifare.xml

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 29

# CLO-UMI perf: el kernel va sin STACKPROTECTOR/CFI/SCS (como N0Kernel);
# no exigir los requisitos VINTF de kernel al generar la OTA.
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# PowerShare: use AOSPA's native AIDL service instead of LineageOS HAL.
PRODUCT_PACKAGES += \
    vendor.aospa.powershare-service

# Rootdir
PRODUCT_PACKAGES += \
    init.device.rc

# Sensors
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sensors/hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Haptic feedback
PRODUCT_VENDOR_PROPERTIES += \
    sys.haptic.down.weak=0 \
    sys.haptic.down.normal=2 \
    sys.haptic.down.strong=4 \
    sys.haptic.down=3,2 \
    sys.haptic.tap.normal=3,2 \
    sys.haptic.tap.light=3,1 \
    sys.haptic.flick=3,2 \
    sys.haptic.flick.light=3,1 \
    sys.haptic.switch=3,1 \
    sys.haptic.mesh.heavy=3,2 \
    sys.haptic.mesh.normal=3,1 \
    sys.haptic.mesh.light=3,0 \
    sys.haptic.long.press=3,2 \
    sys.haptic.popup.normal=3,2 \
    sys.haptic.popup.light=3,1 \
    sys.haptic.pickup=3,2 \
    sys.haptic.scroll.edge=3,0 \
    sys.haptic.trigger.drawer=3,0 \
    sys.haptic.hold=3,2 \
    sys.haptic.runin=13

# Inherit from vendor blobs
$(call inherit-product, vendor/xiaomi/umi/umi-vendor.mk)

# Call HyperOS Gallery,GalleryEditor,VideoPlayer
$(call inherit-product-if-exists, vendor/xiaomi/miui-apps/miui-apps.mk)

# Viper4AndroidFX
$(call inherit-product-if-exists, packages/apps/ViPER4AndroidFX/config.mk)

# Camera
#$(call inherit-product-if-exists, vendor/xiaomi/miuicamera-sm8250/miuicamera.mk)
$(call inherit-product-if-exists, device/xiaomi/camera/miuicamera.mk)

# CLO-UMI-1136: retain the local RisingOS UMI Mialgo fallback.
PRODUCT_VENDOR_PROPERTIES += persist.vendor.camera.mialgoengine.bypass=1

# Miuiapps
$(call inherit-product-if-exists, vendor/xiaomi/miuiapps/config.mk)

# GcamGo
$(call inherit-product-if-exists, vendor/gcgop/config.mk)

# Dex2oat: improve SystemServer AOT compilation
PRODUCT_SYSTEM_PROPERTIES += \
    dalvik.vm.systemservercompilerfilter=speed

PRODUCT_COPY_FILES += $(LOCAL_PATH)/rootdir/etc/init/clo_umi_boot_milestones.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/clo_umi_boot_milestones.rc

# CLO-UMI-960: persist boot-stage markers in /metadata/bootstat and /cache.
# Unlike pstore, these files can identify a failed normal boot after entering recovery.
PRODUCT_COPY_FILES += $(LOCAL_PATH)/rootdir/etc/clo_umi_boottrace.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/clo_umi_boottrace.rc

PRODUCT_COPY_FILES += $(LOCAL_PATH)/rootdir/etc/init/init.clo_umi_ncm.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.clo_umi_ncm.rc

# CLO-UMI-1024: UMI-only legacy Qualcomm FBE_ICE Keymaster wrapper.
# Only the original QTI backend is used; other products retain the stock service.
ifneq ($(filter aospa_umi aospa_umi_vanilla,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGES += \
    umi_keymaster_storage_service \
    libqtikeymaster4
endif

# CLO-UMI: MIUI color modes (stock QDCM + displayfeature)
PRODUCT_PACKAGES += \
    CLOUmiColorModesOverlay \
    CLOUmiColorModesSettingsOverlay
