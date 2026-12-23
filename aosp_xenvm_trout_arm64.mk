GKI_PREBUILT_DIR   ?= vendor/google/gki

TARGET_KERNEL_PATH := $(GKI_PREBUILT_DIR)/Image

PRODUCT_VENDOR_PROPERTIES += \
   dalvik.vm.usejit=false \

# Configure single touch device
PRODUCT_COPY_FILES += \
    device/epam/aosp-xenvm-trout/conf/Vendor_0627_Product_0003.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/Vendor_0627_Product_0003.idc

# Install media_codecs_c2.xml
PRODUCT_COPY_FILES += \
    device/epam/aosp-xenvm-trout/conf/media_codecs_c2.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_c2.xml

# Disable UWB HAL
PRODUCT_COPY_FILES += \
    device/generic/car/common/android.hardware.disable.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.uwb.xml \

PRODUCT_COPY_FILES += \
    device/epam/aosp-xenvm-trout/init/xenvm_trout.init.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/xenvm_trout.init.rc \

UEVENTD_ODM_COPY_FILE = device/epam/aosp-xenvm-trout/init/ueventd.xenvm.rc

LOCAL_OEMLOCK_PRODUCT_PACKAGE := android.hardware.oemlock-service.example

# To override VHAL, declare LOCAL_VHAL_PRODUCT_PACKAGE
# prior to device/google/trout/aosp_trout_arm64.mk include
LOCAL_VHAL_PRODUCT_PACKAGE = android.hardware.automotive.vehicle@2.0-default-service

PRODUCT_VENDOR_PROPERTIES += \
    ro.carwatchdog.client_healthcheck.interval=20 \
    ro.carwatchdog.vhal_healthcheck.interval=10 \

ENABLE_EVS_SERVICE := false
ENABLE_EVS_SAMPLE := false

# Enable Thread Network HAL with simulation RCP
PRODUCT_PACKAGES += \
    com.android.hardware.threadnetwork-simulation-rcp

TARGET_RECOVERY_FSTAB := device/epam/aosp-xenvm-trout/shared/config/fstab.trout_xenvm

PRODUCT_VENDOR_PROPERTIES += \
	persist.vendor.otsim.local_interface=eth1

# Testing tools
PRODUCT_PACKAGES += \
    lisot \
    scmitest

LOCAL_DUMPSTATE_PRODUCT_PACKAGE = android.hardware.dumpstate-service.img \
	android.hardware.dumpstate.aidl-service.img.rc \
	img_vintf_android.hardware.dumpstate.aidl-service.img.xml


PRODUCT_DEFAULT_PROPERTY_OVERRIDES += ro.surface_flinger.max_frame_buffer_acquired_buffers=3

# Dumpstate
PRODUCT_PACKAGES += \
    android.hardware.dumpstate@1.1 \
    android.hardware.dumpstate@1.1.vendor \
    android.hardware.dumpstate-V1-ndk.vendor

 # Testing tool for for display
 PRODUCT_PACKAGES += \
    modetest \

# Install PCIe firmware to ramfs, because PCIe requires it on a probe
PRODUCT_COPY_FILES += \
    vendor/prebuilts/renesas/firmware/rcar_gen5_pcie6_dccm.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/lib/firmware/rcar_gen5_pcie6_dccm.bin \
    vendor/prebuilts/renesas/firmware/rcar_gen5_pcie6_iccm.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/lib/firmware/rcar_gen5_pcie6_iccm.bin

# RTL8821AU USB Wi-Fi (TP-Link 2357:0120, rtw88_8821au) firmware.
# rtw88 modules are loaded from the vendor ramdisk in first stage and the
# USB device probes immediately, so the firmware must be in the ramdisk.
# Also install to /vendor/firmware for re-probe after second stage.
PRODUCT_COPY_FILES += \
    device/epam/aosp-xenvm-trout/wifi/firmware/rtw88/rtw8821a_fw.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/lib/firmware/rtw88/rtw8821a_fw.bin \
    device/epam/aosp-xenvm-trout/wifi/firmware/rtw88/rtw8821a_fw.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/rtw88/rtw8821a_fw.bin

# Display settings for multi-display support
# Must be before the emulator's vendor.mk.
PRODUCT_COPY_FILES += \
    device/epam/aosp-xenvm-trout/display_settings.xml:$(TARGET_COPY_OUT_VENDOR)/etc/display_settings.xml

# Display layout for multi-display support
# Must be before the emulator's vendor.mk.
PRODUCT_COPY_FILES += \
    device/epam/aosp-xenvm-trout/display_layout_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_layout_configuration.xml

# Display permissions for multi-display support
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.software.activities_on_secondary_displays.xml:system/etc/permissions/android.software.activities_on_secondary_displays.xml

# CarService RRO overlay for multi-display support
PRODUCT_PACKAGES += CarServiceOverlayXenVm
# Default launcher package for secondary display for multi-display and multi-user support
PRODUCT_PACKAGES += com.android.car.carlauncher

PRODUCT_PACKAGES += FrameworkResOverlayXenVm

# ---- Multi-display / Multi-user (UserPicker) configuration ----
# Enable visible background users on secondary displays.
# This is the key property that gates UserPicker, CarUserService callbacks,
# and the entire multi-user-on-multi-display feature.
# The overlay sets config_multiuserVisibleBackgroundUsers=true, but we also
# set the system property explicitly to ensure it takes effect early at boot
# (before Resources.getSystem() overlay application).
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += fw.visible_bg_users=true

PRODUCT_PACKAGES += \
    SettingsProviderOverlayXenVm

# Auto-populate 1 passenger user so display 1 shows UserPicker at boot
# (same as Cuttlefish auto_md reference)
# PRODUCT_SYSTEM_DEFAULT_PROPERTIES += com.android.car.internal.debug.num_auto_populated_users=1

DEVICE_PRODUCT_COMPATIBILITY_MATRIX_FILE += device/epam/aosp-xenvm-trout/compatibility_matrix.xml

# Enable auto ethernet setup and config scripts for eth1
# interface used for host-guest communication in xenvm
PRODUCT_PACKAGES += \
    auto_ethernet_setup_script_xenvm \
    auto_ethernet_config_script_xenvm

TARGET_NO_TELEPHONY := true

# Camera HAL selection: c2 (default) or evs
CAMERA_HAL_TYPE ?= c2

ifeq ($(CAMERA_HAL_TYPE),c2)

# Camera2 HAL
PRODUCT_PROPERTY_OVERRIDES += config.disable_cameraservice=false
PRODUCT_PROPERTY_OVERRIDES += camera2.portability.force_api=2

PRODUCT_PACKAGES += android.hardware.camera.provider-V1-xt-service

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.camera.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.xml \

ENABLE_EVS_SAMPLE := falase
ENABLE_EVS_SERVICE := false
ENABLE_REAR_VIEW_CAMERA_SAMPLE := true
ENABLE_CAREVSSERVICE_SAMPLE := true
ENABLE_CAMERA_SERVICE := true


else ifeq ($(CAMERA_HAL_TYPE),evs)

# EVS Camera HAL
PRODUCT_PACKAGES += \
    android.hardware.automotive.evs-xt \
    evs_app-xt \
    evsmanagerd-xt \
    TroutEvsOverlay \

ENABLE_EVS_SAMPLE := true
ENABLE_EVS_SERVICE := true
ENABLE_REAR_VIEW_CAMERA_SAMPLE := true
ENABLE_CAREVSSERVICE_SAMPLE := true

else
$(error Unsupported CAMERA_HAL_TYPE '$(CAMERA_HAL_TYPE)', expected 'c2' or 'evs')
endif

$(call inherit-product, device/epam/aosp-xenvm-trout/build/graphics.mk)
LOCAL_GNSS_PRODUCT_PACKAGE = com.android.hardware.gnss.xenvm

# Select the product sub-HAL list before inheriting Trout so this copy wins the
# shared vendor destination.
# Google IIO SensorsSubHal::setOperationMode() accepts DATA_INJECTION even
# when its sensors do not advertise injection support. See
# device/google/trout/hal/sensors/2.1/SensorsSubHal.cpp.
# VtsAidlHalSensorsTargetTest (SensorsAidlTest.SetOperationMode) expects an
# unsupported-operation or illegal-argument error in this case. Load the policy
# sub-HAL first so it rejects the request before Google IIO changes mode.
PRODUCT_COPY_FILES += \
    device/epam/aosp-xenvm-trout/hals/sensors/policy/hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

$(call inherit-product, device/google/trout/aosp_trout_arm64.mk)

# Cuttlefish auto/aosp_cf.mk sets LOCAL_SENSOR_PRODUCT_PACKAGE unconditionally
# to com.android.hardware.sensors. Install our sensor packages explicitly and
# use phony_override_packages to remove the inherited sensors APEX.
PRODUCT_PACKAGES += \
    android.hardware.sensors-service.multihal \
    android.hardware.sensors-service.multihal.rc \
    android.hardware.sensors@2.1-Xenvm-Policy-Subhal \
    android.hardware.sensors@2.1-Google-IIO-Subhal

$(call inherit-product, device/epam/aosp-xenvm-trout/aosp_xenvm_trout_common.mk)
$(call inherit-product, device/epam/aosp-xenvm-trout/optee/optee.mk)

# Override inherited defaults by removing any previous Codec2 HAL selection,
# then setting a single device-specific value.
PRODUCT_PROPERTY_OVERRIDES += media.c2.hal.selection=aidl

LOCAL_BT_PROPERTIES = \
 vendor.ser.bt-uart=/dev/hvc5 \

PRODUCT_NAME := aosp_xenvm_trout_arm64
PRODUCT_DEVICE := xenvm_trout_arm64
PRODUCT_MODEL := xenvm arm64 trout
PRODUCT_MANUFACTURER := Renesas
PRODUCT_BRAND := Renesas

# Ship compressed APEXes (.capex) like GSI does, so that the platform is
# exercised with the same APEX format as the generic system image.
PRODUCT_COMPRESSED_APEX := true
