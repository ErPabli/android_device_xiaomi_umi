# CLO-UMI-274: opt-in from the device product makefile.
# Do not include automatically; evaluate init import / vendor path first.
PRODUCT_COPY_FILES += \
    device/xiaomi/umi/rootdir/etc/init/clo_umi_boottrace.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/clo_umi_boottrace.rc
