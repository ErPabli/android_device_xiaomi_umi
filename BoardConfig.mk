#
# Copyright (C) 2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from sm8250-common
include device/xiaomi/sm8250-common/BoardConfigCommon.mk

DEVICE_PATH := device/xiaomi/umi

# Display
TARGET_SCREEN_DENSITY := 440

# Kernel
KERNEL_FRAGMENT_CONFIG += vendor/xiaomi/umi.config

# CLO-UMI-986: native Qualcomm kernelscripts selector (kernel_definitions.mk).
# This selects the proven K384 Clang r547379 toolchain instead of platform Clang r584948.
KERNEL_CLANG_VERSION := r547379

# CLO-UMI-972: transient boot diagnostics; undo after collecting recovery logs.
# Make init fatal failures observable in pstore/ramoops if supported.
BOARD_KERNEL_CMDLINE += printk.devkmsg=on printk.always_kmsg_dump=1 androidboot.init_fatal_panic=true

# Optional kernel root variants
ifeq ($(WITH_RESUKISU_SUSFS),true)
KERNEL_FRAGMENT_CONFIG += vendor/xiaomi/umi-resukisu-susfs.config
else ifeq ($(WITH_RESUKISU),true)
KERNEL_FRAGMENT_CONFIG += vendor/xiaomi/umi-resukisu.config
else
KERNEL_FRAGMENT_CONFIG += vendor/xiaomi/umi-no-resukisu.config
endif

# Optional kernel build parallelism
ifneq ($(KERNEL_JOBS),)
TARGET_KERNEL_ADDITIONAL_FLAGS += -j$(KERNEL_JOBS)
endif

# PowerShare: Xiaomi Mi 10 reverse wireless charging sysfs node.
TARGET_POWERSHARE_NODE := /sys/class/power_supply/wireless/reverse_chg_mode

# OTA assert
TARGET_OTA_ASSERT_DEVICE := umi

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Sepolicy
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# Inherit from the proprietary version
include vendor/xiaomi/umi/BoardConfigVendor.mk

# CLO-UMI-1291: QSSI declares the uninstalled system QCC HAL.
# Merge this after the QSSI system manifest, without altering vendor GNSS.
DEVICE_FRAMEWORK_MANIFEST_FILE += $(DEVICE_PATH)/vintf/manifest_disable_uninstalled_qcc.xml

# CLO-UMI-1270: Vanilla has no Flipendo domain from Google Pixel.
# BoardConfigCommon already imports QCOM vendor policy. Import the remaining
# QCOM common policy here, excluding only the Pixel-specific rule directory,
# and prevent the later BoardConfigQcom import from adding it again.
ifeq ($(TARGET_PRODUCT),aospa_umi_vanilla)
include device/qcom/common/sepolicy/SEPolicy.mk
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS := $(filter-out device/qcom/common/sepolicy/pixel/private,$(SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS))
TARGET_EXCLUDE_QCOM_SEPOLICY := true
endif
