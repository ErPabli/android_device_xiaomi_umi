#
# SPDX-FileCopyrightText: Paranoid Android
# SPDX-License-Identifier: Apache-2.0
#

ifeq (aospa_umi,$(TARGET_PRODUCT))

# CLO-UMI-1313: preserve the GApps product.
TARGET_DISABLES_GMS := false

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)

# Inherit from the device configuration.
$(call inherit-product, device/xiaomi/umi/device.mk)

# Inherit common AOSPA configuration.
$(call inherit-product, device/xiaomi/umi/vanilla_common.mk)

# CLO-UMI-1052: Prefer our device-specific compatible WebView APK over the
# Google WebViewGoogle64 prebuilt (rejected by Android 17 multiArch ABI check).
# CLOUmiWebView uses Make's native LOCAL_OVERRIDES_PACKAGES integration.
PRODUCT_PACKAGES += CLOUmiWebView

# CLO-UMI-1054: choose installed AOSP WebView as the default in a
# UMI-local product RRO. GMS still ships its general configuration overlays.
PRODUCT_PACKAGES += CLOUmiWebViewProviderOverlay

PRODUCT_NAME := aospa_umi
PRODUCT_DEVICE := umi
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := Mi 10
PRODUCT_MANUFACTURER := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

# Boot animation resolution.
TARGET_BOOT_ANIMATION_RES := 1080

endif
