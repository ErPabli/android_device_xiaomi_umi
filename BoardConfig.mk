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
TARGET_KERNEL_CONFIG += vendor/xiaomi/umi.config

# Optional kernel root variants
ifeq ($(WITH_RESUKISU_SUSFS),true)
TARGET_KERNEL_CONFIG += vendor/xiaomi/umi-resukisu-susfs.config
else ifeq ($(WITH_RESUKISU),true)
TARGET_KERNEL_CONFIG += vendor/xiaomi/umi-resukisu.config
else
TARGET_KERNEL_CONFIG += vendor/xiaomi/umi-no-resukisu.config
endif

# Optional kernel build parallelism
ifneq ($(KERNEL_JOBS),)
TARGET_KERNEL_ADDITIONAL_FLAGS += -j$(KERNEL_JOBS)
endif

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
