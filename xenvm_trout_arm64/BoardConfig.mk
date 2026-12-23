
TARGET_USERDATAIMAGE_PARTITION_SIZE := 21474836480 # 20 GiB

SYSTEM_DLKM_SRC := $(GKI_PREBUILT_DIR)

include device/google/trout/trout_arm64/BoardConfig.mk

# Keep this after trout include
TARGET_RECOVERY_UI_LIB := librecovery_ui_vm

ifeq ($(TARGET_PREBUILT_MODULES_DIR),)
$(error TARGET_PREBUILT_MODULES_DIR is not set)
endif

VENDOR_MODULES_DIR := $(TARGET_PREBUILT_MODULES_DIR)

# GKI modules needed in the first boot stage
GKI_RAMDISK_MODULES := virtio_pci_legacy_dev.ko virtio_pci_modern_dev.ko virtio_pci.ko \
                       virtio_blk.ko virtio_console.ko virtio_balloon.ko \
                       vmw_vsock_virtio_transport.ko

GKI_ALL_MODULES := $(notdir $(wildcard $(GKI_PREBUILT_DIR)/*.ko))

# Vendor modules, excluding those already provided by GKI
VENDOR_MODULES := $(filter-out $(addprefix %/,$(GKI_ALL_MODULES)), \
                      $(shell find $(VENDOR_MODULES_DIR) -type f -name '*.ko'))

BOARD_VENDOR_RAMDISK_KERNEL_MODULES := \
    $(addprefix $(GKI_PREBUILT_DIR)/,$(GKI_RAMDISK_MODULES)) \
    $(VENDOR_MODULES)

# Automatically load everything EXCEPT the following modules
BOARD_MODULES_FILTEROUT = %/disfwk_fe.ko %/snd-aloop.ko %/camfwk_fe.ko %/vivid.ko %/virtio-media.ko
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD = $(filter-out $(BOARD_MODULES_FILTEROUT), $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES))
BOARD_VENDOR_KERNEL_MODULES := $(VENDOR_MODULES)
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(filter-out $(BOARD_MODULES_FILTEROUT), $(VENDOR_MODULES))

BOARD_DO_NOT_STRIP_VENDOR_RAMDISK_MODULES := true
BOARD_DO_NOT_STRIP_VENDOR_MODULES := true

BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648 # 2 GB

SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += device/epam/aosp-xenvm-trout/sepolicy/private

BOARD_BOOTCONFIG := androidboot.fstab_name=fstab
BOARD_BOOTCONFIG += androidboot.fstab_suffix=trout_xenvm
BOARD_BOOTCONFIG += androidboot.vendor.apex.com.android.hardware.keymint=com.android.hardware.keymint.rust_nonsecure
BOARD_BOOTCONFIG += androidboot.vendor.apex.com.android.hardware.gatekeeper=com.android.hardware.gatekeeper.nonsecure
BOARD_BOOTCONFIG += androidboot.vendor.vehiclehal.server.cid=2
BOARD_BOOTCONFIG += androidboot.vendor.vehiclehal.server.port=9210
BOARD_BOOTCONFIG += androidboot.vendor.vehiclehal.server.psf=/data/data/power.file
BOARD_BOOTCONFIG += androidboot.vendor.vehiclehal.server.pss=/data/data/power.socket
BOARD_BOOTCONFIG += androidboot.android_dt_dir=/proc/device-tree/firmware#1/android/
BOARD_BOOTCONFIG += kernel.vmw_vsock_virtio_transport_common.virtio_transport_max_vsock_pkt_buf_size=16384
BOARD_BOOTCONFIG += androidboot.load_modules_parallel=true
BOARD_BOOTCONFIG += androidboot.lcd_density=160
BOARD_BOOTCONFIG += androidboot.boot_devices=33000000.pcie
BOARD_BOOTCONFIG += androidboot.openthread_node_id=1

# Reuse trout androidboot properties
BOARD_BOOTCONFIG += androidboot.hardware=xenvm_trout_arm64
BOARD_BOOTCONFIG += androidboot.cf_devcfg=1

# Add WiFi configuration for VirtWifi network
BOARD_BOOTCONFIG += androidboot.wifi_mac_prefix=5554

# Define exact hwwcomposer
BOARD_BOOTCONFIG += androidboot.vendor.apex.com.android.hardware.graphics.composer=com.android.hardware.graphics.composer.drm_hwcomposer.apex

# Needed by cts VtsBootloaderTest#BootloaderSetDdrSizeProperty
# DomA RAM size is defined in the Xen domain config. If you change it there,
# update androidboot.ddr_size here as well.
BOARD_BOOTCONFIG += androidboot.ddr_size=8192MB

# Override trout cmdline
BOARD_KERNEL_CMDLINE = enforcing=0
BOARD_KERNEL_CMDLINE += mac80211_hwsim.radios=0
BOARD_KERNEL_CMDLINE += audit=1
BOARD_KERNEL_CMDLINE += panic=-1
BOARD_KERNEL_CMDLINE += 8250.nr_uarts=1

BOARD_VENDOR_SEPOLICY_DIRS += device/google/cuttlefish/shared/virgl/sepolicy

override TARGET_BOARD_PLATFORM := x5h

PRODUCT_COPY_FILES := $(filter-out \
    device/google/trout/product_files/etc/automotive/evs/config_override.json:%, \
    $(PRODUCT_COPY_FILES))

PRODUCT_COPY_FILES := $(filter-out \
    device/google/trout/product_files/vendor/etc/automotive/evs/evs_configuration_override.xml:%, \
    $(PRODUCT_COPY_FILES))

# Exclude Trout-specific fstab files from the generic ramdisk for VTS compliance
PRODUCT_COPY_FILES := $(filter-out \
    device/google/trout/product_files/fstab.trout:$(TARGET_COPY_OUT_RAMDISK)/fstab.trout \
    device/google/trout/product_files/fstab.trout:$(TARGET_COPY_OUT_RAMDISK)/first_stage_ramdisk/fstab.trout, \
    $(PRODUCT_COPY_FILES))

BOARD_SHIPPING_API_LEVEL := 202604

