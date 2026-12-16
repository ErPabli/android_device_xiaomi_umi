#
# Copyright (C) 2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),umi)

# CLO-UMI-1052: AOSPA ships Google WebViewGoogle64.apk, whose multiArch
# declaration is rejected by Android 17 on the arm64+arm umi device.
# Select the AOSP Chromium system WebView included in this checkout and
# override the incompatible Google APK using native build packaging rules.
# No post-install package manager commands or user-data modifications.
include $(CLEAR_VARS)
LOCAL_MODULE := CLOUmiWebView
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_MODULE_TAGS := optional
LOCAL_PREBUILT_MODULE_FILE := external/chromium-webview/145.0.7632.218/arm64/webview.apk
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_PRODUCT_MODULE := true
LOCAL_OVERRIDES_PACKAGES := WebViewGoogle64 webview
LOCAL_DEX_PREOPT := false
include $(BUILD_PREBUILT)

# CLO-UMI-1264: common/vendor/Android.mk only visits immediate children.
# common/vendor/media has no Android.mk, so explicitly import CLO's legacy
# FastCV header module for the OMX encoder, without modifying upstream.
ifeq ($(TARGET_MEDIA_COMPONENT_VARIANT),media-legacy)
ifeq ($(strip $(ALL_MODULES.fastcv_headers.PATH)),)
include device/qcom/common/vendor/media/legacy/Android.mk
LOCAL_PATH := device/xiaomi/umi
endif
endif

include $(call all-makefiles-under,$(LOCAL_PATH))

# CLO-UMI-1124: supply the raw DTBO input required by AOSP recovery and AVB.
# Generate after the native Qualcomm kernel target, using its Xiaomi overlays.
ifeq ($(BOARD_KERNEL_SEPARATED_DTBO),true)
$(PRODUCT_OUT)/prebuilt_dtbo.img: PRIVATE_CLO_DTBO_DIR := $(PRODUCT_OUT)/obj/kernel/xiaomi/sm8250/arch/arm64/boot/dts/vendor/qcom
$(PRODUCT_OUT)/prebuilt_dtbo.img: PRIVATE_CLO_MKDTIMG := $(HOST_OUT_EXECUTABLES)/mkdtimg$(HOST_EXECUTABLE_SUFFIX)
$(PRODUCT_OUT)/prebuilt_dtbo.img: $(PRODUCT_OUT)/kernel $(HOST_OUT_EXECUTABLES)/mkdtimg$(HOST_EXECUTABLE_SUFFIX)
	$(hide) test -s $(PRIVATE_CLO_DTBO_DIR)/umi-sm8250-overlay.dtbo
	$(hide) $(PRIVATE_CLO_MKDTIMG) create $@ --page_size=4096 $(PRIVATE_CLO_DTBO_DIR)/alioth-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/apollo-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/cas-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/cmi-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/dagu-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/enuma-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/elish-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/lmi-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/munch-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/psyche-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/thyme-sm8250-overlay.dtbo $(PRIVATE_CLO_DTBO_DIR)/umi-sm8250-overlay.dtbo
endif
endif
