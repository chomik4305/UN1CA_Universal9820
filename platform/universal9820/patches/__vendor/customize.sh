# shellcheck disable=SC2034
SKIPUNZIP=1

SOURCE_VENDOR="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")/vendor"
EXTRA_FW_DIR="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$TARGET_EXTRA_FIRMWARES")_$(cut -d "/" -f 2 -s <<< "$TARGET_EXTRA_FIRMWARES")"
TARGET_VENDOR="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")/vendor"
SOC="$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.product.board")"

LOG_STEP_IN "- Adding Galaxy M62 Android 13 vendor base"
EVAL 'cp -a "$EXTRA_FW_DIR/fs_config-vendor" "$EXTRA_FW_DIR/file_context-vendor" "$WORK_DIR/configs/"'
EVAL 'rsync -ac --delete "$EXTRA_FW_DIR/vendor" "${WORK_DIR:?}/"'
LOG_STEP_OUT

# Donor recovery and HAL cleanup
LOG_STEP_IN "- Removing donor APEX and recovery artifacts"
DELETE_FROM_WORK_DIR "vendor" "apex"
DELETE_FROM_WORK_DIR "vendor" "recovery-from-boot.p"
DELETE_FROM_WORK_DIR "vendor" "bin/install-recovery.sh"
DELETE_FROM_WORK_DIR "vendor" "etc/init/vendor_flash_recovery.rc"
DELETE_FROM_WORK_DIR "vendor" "etc/recovery-resource.dat"
DELETE_FROM_WORK_DIR "vendor" "etc/sysconfig/vendor-apex-allowlist.xml"
LOG_STEP_OUT

LOG_STEP_IN "- Removing incompatible M62 services and libraries"
DELETE_FROM_WORK_DIR "vendor" "bin/hw/android.hardware.drm@1.4-service.widevine"
DELETE_FROM_WORK_DIR "vendor" "bin/hw/android.hardware.dumpstate-service"
DELETE_FROM_WORK_DIR "vendor" "bin/hw/android.hardware.graphics.composer@2.2-service"
DELETE_FROM_WORK_DIR "vendor" "bin/hw/vendor.samsung.hardware.tlc.kg@1.1-service"
DELETE_FROM_WORK_DIR "vendor" "etc/audio_policy_configuration_sec.xml"
DELETE_FROM_WORK_DIR "vendor" "etc/init/android.hardware.graphics.composer@2.2-service.rc"
DELETE_FROM_WORK_DIR "vendor" "lib/lib_SoundAlive_play_plus_ver500.so"
DELETE_FROM_WORK_DIR "vendor" "lib/soundfx/libswspatializer.so"
DELETE_FROM_WORK_DIR "vendor" "lib64/hw/camera.exynos9825.so"
DELETE_FROM_WORK_DIR "vendor" "lib64/lib_SoundAlive_play_plus_ver500.so"
DELETE_FROM_WORK_DIR "vendor" "lib64/libexynoscamera3.so"
DELETE_FROM_WORK_DIR "vendor" "lib64/soundfx/libswspatializer.so"
LOG_STEP_OUT

# Shared vendor overlay
LOG_STEP_IN "- Adding shared vendor files and Mali wrapper"
# Give the M62 driver its own SONAME before installing the EGL wrapper.
EVAL 'patchelf --set-soname libGLES_mali_m62.so --output "$WORK_DIR/vendor/lib64/egl/libGLES_mali_m62.so" "$WORK_DIR/vendor/lib64/egl/libGLES_mali.so"'
SET_METADATA "vendor" "lib64/egl/libGLES_mali_m62.so" 0 0 644 "u:object_r:same_process_hal_file:s0"
ADD_TO_WORK_DIR "$MODPATH" "vendor" "." 0 2000 755 "u:object_r:vendor_file:s0"
LOG_STEP_OUT

# Vendor properties
LOG_STEP_IN "- Restoring source firmware sound defaults"
SET_PROP "vendor" "ro.config.ringtone" "$(GET_PROP "$SOURCE_VENDOR/build.prop" "ro.config.ringtone")"
SET_PROP "vendor" "ro.config.notification_sound" "$(GET_PROP "$SOURCE_VENDOR/build.prop" "ro.config.notification_sound")"
SET_PROP "vendor" "ro.config.alarm_alert" "$(GET_PROP "$SOURCE_VENDOR/build.prop" "ro.config.alarm_alert")"
SET_PROP "vendor" "ro.config.media_sound" "$(GET_PROP "$SOURCE_VENDOR/build.prop" "ro.config.media_sound")"
SET_PROP "vendor" "ro.config.ringtone_2" "$(GET_PROP "$SOURCE_VENDOR/build.prop" "ro.config.ringtone_2")"
SET_PROP "vendor" "ro.config.notification_sound_2" "$(GET_PROP "$SOURCE_VENDOR/build.prop" "ro.config.notification_sound_2")"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target device and board properties"
SET_PROP "vendor" "ro.product.vendor.brand" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.product.vendor.brand")"
SET_PROP "vendor" "ro.product.vendor.device" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.product.vendor.device")"
SET_PROP "vendor" "ro.product.vendor.manufacturer" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.product.vendor.manufacturer")"
SET_PROP "vendor" "ro.product.vendor.model" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.product.vendor.model")"
SET_PROP "vendor" "ro.product.vendor.name" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.product.vendor.name")"
SET_PROP "vendor" "ro.soc.manufacturer" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.soc.manufacturer")"
SET_PROP "vendor" "ro.soc.model" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.soc.model")"
SET_PROP "vendor" "ro.product.first_api_level" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.product.first_api_level")"
SET_PROP "vendor" "ro.product.board" "$SOC"
SET_PROP "vendor" "ro.board.platform" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.board.platform")"
SET_PROP "vendor" "ro.hardware.chipname" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.hardware.chipname")"
SET_PROP "vendor" "ro.sf.lcd_density" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.sf.lcd_density")"
if [ -n "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.sf.init.lcd_density")" ]; then
    SET_PROP "vendor" "ro.sf.init.lcd_density" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.sf.init.lcd_density")"
fi
if [ -n "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.storage.support.sdcard")" ]; then
    SET_PROP "vendor" "ro.storage.support.sdcard" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.storage.support.sdcard")"
fi
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target modem and radio properties"
SET_PROP "vendor" "ro.vendor.sec.radio.def_network" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.sec.radio.def_network")"
SET_PROP "vendor" "vendor.sec.rild.libpath" "$(GET_PROP "$TARGET_VENDOR/build.prop" "vendor.sec.rild.libpath")"
SET_PROP "vendor" "ro.radio.noril" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.radio.noril")"
SET_PROP "vendor" "ro.telephony.default_cdma_sub" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.telephony.default_cdma_sub")"
SET_PROP "vendor" "ro.vendor.radio.first_api_level" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.radio.first_api_level")"
if [ -n "$(GET_PROP "$TARGET_VENDOR/build.prop" "exynos.modempath")" ]; then
    SET_PROP "vendor" "exynos.modempath" "$(GET_PROP "$TARGET_VENDOR/build.prop" "exynos.modempath")"
    SET_PROP "vendor" "exynos.slog.path" "$(GET_PROP "$TARGET_VENDOR/build.prop" "exynos.slog.path")"
fi
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target security properties"
SET_PROP "vendor" "ro.hardware.keystore_desede" "-d"
SET_PROP "vendor" "ro.security.fips_skc.ver" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.security.fips_skc.ver")"
SET_PROP "vendor" "ro.security.fips_scrypto.ver" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.security.fips_scrypto.ver")"
SET_PROP "vendor" "ro.security.fips_fmp.ver" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.security.fips_fmp.ver")"
SET_PROP "vendor" "ro.security.cass.feature" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.security.cass.feature")"
SET_PROP "vendor" "ro.hardware.keystore" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.hardware.keystore")"
SET_PROP "vendor" "ro.security.keystore.keytype" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.security.keystore.keytype")"
SET_PROP "vendor" "ro.security.vpnpp.ver" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.security.vpnpp.ver")"
SET_PROP "vendor" "ro.security.vpnpp.release" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.security.vpnpp.release")"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target NFC properties"
SET_PROP "vendor" "ro.vendor.nfc.feature.chipname" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.feature.chipname")"
SET_PROP "vendor" "ro.vendor.nfc.support.advancedsetting" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.support.advancedsetting")"
SET_PROP "vendor" "ro.vendor.nfc.support.autoselect" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.support.autoselect")"
SET_PROP "vendor" "ro.vendor.nfc.support.defaultaid" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.support.defaultaid")"
SET_PROP "vendor" "ro.vendor.nfc.support.nonaid" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.support.nonaid")"
SET_PROP "vendor" "ro.vendor.nfc.support.othercategory" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.support.othercategory")"
SET_PROP "vendor" "ro.vendor.nfc.support.uicc" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.support.uicc")"
SET_PROP "vendor" "ro.vendor.nfc.info.antpos" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.info.antpos")"
SET_PROP "vendor" "ro.vendor.nfc.support.ese" "$(GET_PROP "$TARGET_VENDOR/build.prop" "ro.vendor.nfc.support.ese")"
LOG_STEP_OUT

# Device configuration and permissions
LOG_STEP_IN "- Restoring target floating_feature.xml and hardware permissions"
DELETE_FROM_WORK_DIR "vendor" "etc/permissions/android.hardware.hardware_keystore.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/floating_feature.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.camera.ar.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.camera.concurrent.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.camera.full.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.camera.raw.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.sensor.barometer.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.telephony.gsm.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.telephony.ims.xml"
LOG_STEP_OUT

# Firmware and calibration
LOG_STEP_IN "- Restoring target firmware and calibration"
DELETE_FROM_WORK_DIR "vendor" "firmware/dual_cal_wide_sub.bin"
DELETE_FROM_WORK_DIR "vendor" "firmware/setfile_3l6.bin"
DELETE_FROM_WORK_DIR "vendor" "firmware/setfile_gc5035.bin"
DELETE_FROM_WORK_DIR "vendor" "firmware/setfile_gc5035_macro.bin"
DELETE_FROM_WORK_DIR "vendor" "firmware/setfile_imx616.bin"
DELETE_FROM_WORK_DIR "vendor" "firmware/setfile_imx682.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/APBargeIn_AUDIO_SLSI.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/APBiBF_AUDIO_SLSI.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/APDV_AUDIO_SLSI.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/APTV_AUDIO_SLSI.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/AP_AUDIO_SLSI.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/SoundBoosterParam.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/calliope_dram.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/calliope_dram_2.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/calliope_sram.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/calliope_sram_2.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs35l40-bot-dsp1-spk-prot-calib.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs35l40-bot-dsp1-spk-prot.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs35l40-rcv-dsp1-spk-prot-calib.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs35l40-rcv-dsp1-spk-prot.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs35l40-rcv-dsp1-spk-prot.wmfw"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/dual_cal_front_subfront.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/dual_cal_wide_tele.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/fimc_is_fw_mcu.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/fimc_is_lib.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/fimc_is_rta.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/setfile_2l4.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/setfile_3j1.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/setfile_3p9.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/setfile_4ha.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/txse1.bin"
LOG_STEP_OUT

# Overlays, kernel modules and board configuration
LOG_STEP_IN "- Restoring target overlays, DLKM and board configuration"
DELETE_FROM_WORK_DIR "vendor" "overlay"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "overlay"
DELETE_FROM_WORK_DIR "vendor" "vendor_dlkm"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "vendor_dlkm"
DELETE_FROM_WORK_DIR "vendor" "odm_dlkm"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "odm_dlkm"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/dpolicy"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/hqm_device.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mercury.json"
LOG_STEP_OUT

# Init services and VINTF fragments
LOG_STEP_IN "- Updating hardware-specific init services"
DELETE_FROM_WORK_DIR "vendor" "etc/init/android.hardware.drm@1.4-service.widevine.rc"
DELETE_FROM_WORK_DIR "vendor" "etc/init/dumpstate-default.rc"
DELETE_FROM_WORK_DIR "vendor" "etc/init/teegris.rc"
DELETE_FROM_WORK_DIR "vendor" "etc/init/vendor.samsung.hardware.health-service.rc"
DELETE_FROM_WORK_DIR "vendor" "etc/init/vendor.samsung.hardware.tlc.kg@1.1-service.rc"
DELETE_FROM_WORK_DIR "vendor" "etc/init/vendor.sem.rilchip.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.configstore@1.1-service.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.drm@1.3-service.widevine.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.drm@1.4-service.clearkey.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.dumpstate@1.1-service-lazy.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.media.omx@1.0-service.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.sensors@2.0-service-multihal.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.gps.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.vendor.sysfw.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/mppserver.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/secure_storage_daemon.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/teegris_v3.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung.hardware.security.sem@1.0-service.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung.hardware.tlc.ddar@1.0-service.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung.hardware.tlc.snap@1.0-service.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung.hardware.wifi@2.0-service.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung_slsi.hardware.MultiFrameProcessing20@1.0-service.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vndservicemanager.rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/wifi.rc"
LOG_STEP_OUT

LOG_STEP_IN "- Updating hardware-specific VINTF fragments"
DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/bluetooth_audio.xml"
DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/dumpstate-default.xml"
DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/manifest_android.hardware.drm@1.4-service.widevine.xml"
DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/manifest_vendor.samsung.hardware.security.widevine.keyprov@1.0-service.xml"
DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/vendor.samsung.hardware.tlc.kg@1.1-manifest.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/vintf/manifest/android.hardware.dumpstate@1.1-service-lazy.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/vintf/manifest/deviceManifest.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/vintf/manifest/manifest_android.hardware.drm@1.3-service.widevine.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/vintf/manifest/vendor.samsung.hardware.tlc.ddar@1.0-manifest.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/vintf/manifest/vendor.samsung.hardware.tlc.snap@1.0-manifest.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/vintf/manifest/vendor.samsung.hardware.wifi@2.0-service.xml"
LOG_STEP_OUT

# Graphics
LOG_STEP_IN "- Patching Vulkan driver layout"
# Vulkan executable PT_LOAD file and memory sizes [0x90] -> [0x70]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "90000000000000009000000000000000" \
    "70000000000000007000000000000000"
# GNU build ID [8f0555baa773519c5fcba421e6299e2d] -> [1ed2d6558b140b5ebf7a2dc97e7c772a]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "8f0555baa773519c5fcba421e6299e2d" \
    "1ed2d6558b140b5ebf7a2dc97e7c772a"
# mali_vk_vendor_stub address [0x1030] -> [0x1014]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "1000000012000c003010000000000000" \
    "1000000012000c001410000000000000"
# .eh_frame_hdr function offsets [0xc28, 0xc38, 0xc48] -> [0xc24, 0xc28, 0xc2c]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "48000000280c000060000000380c000078000000480c0000" \
    "48000000240c000060000000280c0000780000002c0c0000"
# .eh_frame PC offset at 0x450 [0xbc0] -> [0xbbc]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "1400000034000000c00b000004000000" \
    "1400000034000000bc0b000004000000"
# .eh_frame PC offset at 0x468 [0xbb8] -> [0xba8]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "140000004c000000b80b000004000000" \
    "140000004c000000a80b000004000000"
# .eh_frame PC offset at 0x480 [0xbb0] -> [0xb94]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "1400000064000000b00b000018000000" \
    "1400000064000000940b000018000000"
# Vulkan .text and .plt [16-byte function alignment] -> [4-byte function alignment]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "1a00001400000000c0035fd6000000000000000000000000fcffff17000000000000000000000000e0031faae1031faae2031faae3031faae4031faa0f0000140000000000000000f07bbfa9100000b011ee40f91062079120021fd61f2003d51f2003d51f2003d5100000b011f240f91082079120021fd6100000b011f640f910a2079120021fd6" \
    "12000014c0035fd6ffffff17e0031faae1031faae2031faae3031faae4031faa0e00001400000000f07bbfa9100000b011ee40f91062079120021fd61f2003d51f2003d51f2003d5100000b011f240f91082079120021fd6100000b011f640f910a2079120021fd60000000000000000000000000000000000000000000000000000000000000000"
# .fini_array function address [0x1020] -> [0x1010]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "00200000000000002010000000000000" \
    "00200000000000001010000000000000"
# .got.plt resolver addresses [0x1050, 0x1050] -> [0x1030, 0x1030]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "000000000000000050100000000000005010000000000000002e66696e695f61" \
    "000000000000000030100000000000003010000000000000002e66696e695f61"
# .gnu_debugdata compressed block size field [0xcf] -> [0xce]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "372797d6e002b700cf5d003f91458468" \
    "372797d6e002b700ce5d003f91458468"
# .gnu_debugdata [M62 symbols] -> [symbols for the relocated Vulkan stub]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "7b205f81767d24894fdcf87e322af671cba949ee408485778e491f3672af75cea231182a3895c13bdf0e05df1e34bf6f1a122eef2910271e5db51d2a0c16c5e182220618e8bd3bd0da33f83aad7e6c55c37f6304cc61395aa73b8ceca63acc451d97034e932217e6ed000000389767bd0001e701b8050000c972792b3e300d8b" \
    "7b205f81767d2488f2db2d8e3420bdc376c672dd14cf5bb3f0f1eb201c9cdbeda437c2bc866ab25ad2d386923c3b23bab47643b3fbba6d6c6be5145845bc3636d7e6f9a2e991baba3d3707bf6325e42b67a4dd8d541c2085dae17881b17154976e199c6669695d96e50000006d979aa00001e601b80500006ca125e03e300d8b"
# .text section size [0x48] -> [0x2c]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "00100000000000004800000000000000" \
    "00100000000000002c00000000000000"
# .text section alignment [0x10] -> [0x4]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "2c000000000000000000000000000000100000000000000000000000000000003500000001000000" \
    "2c000000000000000000000000000000040000000000000000000000000000003500000001000000"
# .plt address and file offset [0x1050] -> [0x1030]
HEX_PATCH "$WORK_DIR/vendor/lib64/hw/vulkan.mali.so" \
    "50100000000000005010000000000000" \
    "30100000000000003010000000000000"
LOG_STEP_OUT

LOG_STEP_IN "- Adding Composer 2.3 HAL from c2sxxx"
ADD_TO_WORK_DIR "c2sxxx" "vendor" "bin/hw/android.hardware.graphics.composer@2.3-service"
ADD_TO_WORK_DIR "c2sxxx" "vendor" "lib64/android.hardware.graphics.composer@2.3.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target graphics libraries"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libExynosHWCService.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdrmresource.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libexynosdisplay.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libexynosgraphicbuffer.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libExynosHWCService.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdrmresource.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libexynosgraphicbuffer.so"
LOG_STEP_OUT

# Audio
LOG_STEP_IN "- Adding audio compatibility libs from r0sxxx"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/android.hardware.audio.effect@2.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/android.hardware.audio@2.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/audio.a2dpsink.default.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/libaudioparamupdate.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/liblastaboxmsg.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.audio.common-util.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.audio.common@2.0-util.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/android.hardware.audio.effect@2.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/android.hardware.audio@2.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/audio.a2dpsink.default.so"
LOG_STEP_OUT

# Keep M62 Audio 6.0 interfaces and utilities. S901B supplies the service and HAL implementations.
LOG "- Adding Audio and Audio Effects 6.0 HALs from r0sxxx"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/android.hardware.audio.common-util.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/android.hardware.audio.common@2.0-util.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "bin/hw/android.hardware.audio.service"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/android.hardware.audio@6.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/android.hardware.audio.effect@6.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/android.hardware.audio@6.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/android.hardware.audio.effect@6.0-impl.so"

LOG_STEP_IN "- Adding Bluetooth audio blobs from r0sxxx"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/audio.bluetooth.default.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/vendor.samsung.hardware.bluetooth.a2dpsink@1.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/vendor.samsung.hardware.bluetooth.audio@2.1-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/libbluetooth_a2dpsink_session.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/libsehbluetooth_audio_session.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/vendor.samsung.hardware.bluetooth.a2dpsink@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/vendor.samsung.hardware.bluetooth.audio@2.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/vendor.samsung.hardware.bluetooth.audio@2.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/audio.bluetooth.default.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/vendor.samsung.hardware.bluetooth.a2dp@1.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/vendor.samsung.hardware.bluetooth.a2dpsink@1.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/hw/vendor.samsung.hardware.bluetooth.audio@2.1-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/libbluetooth_a2dpsink_session.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/libsehbluetooth_audio_session.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.bluetooth.a2dp@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.bluetooth.a2dpsink@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.bluetooth.audio@2.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.bluetooth.audio@2.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung_slsi.hardware.ExynosA2DPOffload@3.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/hw/vendor.samsung.hardware.bluetooth.a2dp@1.0-impl.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/vendor.samsung.hardware.bluetooth.a2dp@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/vendor.samsung_slsi.hardware.ExynosA2DPOffload@3.0.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target audio configuration and libraries"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/android.hardware.audio.common@5.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.audio.common@5.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libeffects.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libeffects.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/SoundBoosterParam.txt"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/a2dp_audio_policy_configuration.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/audio_policy_configuration.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mixer_gains.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mixer_paths.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/situation_audio_policy_volumes_sec.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/audio.primary.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/audio.sec_primary.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/lib_SoundAlive_AlbumArt_ver105.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/lib_SoundAlive_play_plus_ver400.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/lib_soundaliveresampler.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libalsautils.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libalsautils_sec.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libaudio_soundtrigger.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libaudioproxy.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libsecaudiocoreutils.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libsecaudioinfo.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libaudioeffectoffload.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libaudiopreprocessing.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libaudiosaplus_sec.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libbundlewrapper.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libdownmix.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libdynproc.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libeffectproxy.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libldnhncr.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libmysound.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libmyspace.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libreverbwrapper.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libsamsungSoundbooster_plus.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libswdap.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/soundfx/libvisualizer.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/audio.primary.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/audio.sec_primary.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/lib_SoundAlive_AlbumArt_ver105.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/lib_SoundAlive_play_plus_ver400.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libalsautils.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libsecaudiocoreutils.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libsecaudioinfo.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libaudioeffectoffload.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libaudiopreprocessing.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libaudiosaplus_sec.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libbundlewrapper.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libdownmix.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libdynproc.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libeffectproxy.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libldnhncr.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libmysound.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libmyspace.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libreverbwrapper.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libsamsungSoundbooster_plus.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libswdap.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/soundfx/libvisualizer.so"
if [ -f "$TARGET_VENDOR/etc/audio_effects_vr360.xml" ]; then
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/audio_effects_vr360.xml"
fi
LOG_STEP_OUT

# Wi-Fi and Bluetooth
LOG_STEP_IN "- Adding Wi-Fi supplicant interfaces from r0sxxx"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.wifi.supplicant@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.wifi.supplicant@1.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.wifi.supplicant@1.2.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.wifi.supplicant@1.3.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.wifi.supplicant@1.4.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.wifi.supplicant@3.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.wifi.supplicant@3.1.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target Wi-Fi and Bluetooth firmware"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcm4375B1_murata.hcd"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcm4375B1_semco.hcd"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcm4375B1_semco_sem.hcd"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcmdhd_clm.blob"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcmdhd_mfg.bin_b1"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcmdhd_mon.bin_b1"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcmdhd_sta.bin_b1"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_1rh_es11_b0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_1rh_es12_b0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_1rh_es13_b0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_1rh_es43_b1"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_CS01_semco_b1"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_ES00_semco_b0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_ES01_semco_b0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_ES02_semco_b0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_ES03_semco_b0"
if [ -f "$TARGET_VENDOR/firmware/bcm4375B0_murata.hcd" ]; then
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcm4375B0_murata.hcd"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bcm4375B0_semco.hcd"
else
    LOG "- Target uses BCM4375 B1 firmware only"
fi
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target Wi-Fi and Bluetooth services"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.bluetooth@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.wifi@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/hostapd"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/macloader"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/mfgloader"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.wifi@2.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/wlan_common_rc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libbt-vendor.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libwifi-hal.so"
LOG_STEP_OUT

# NFC and GNSS
LOG_STEP_IN "- Restoring target NFC firmware and configuration"
DELETE_FROM_WORK_DIR "vendor" "firmware/nfc/sec_s3nrn4v_firmware.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nfc/sec_s3nrn82_firmware.bin"
DELETE_FROM_WORK_DIR "vendor" "etc/nfc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/nfc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/sec.android.hardware.nfc@1.2-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/libnfc-sec-vendor.conf"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/nfc_nci_sec.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target GNSS services and configuration"
DELETE_FROM_WORK_DIR "vendor" "etc/gnss/gps.gsi.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/gnss/gps.debug.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/gnss/gps.issuetracker.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/gnss/gps.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/gps.sh"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.gnss@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.gnss@1.1.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.gnss@2.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.gnss@2.1.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.gnss@2.0.so"
LOG_STEP_OUT

# Radio and modem
LOG_STEP_IN "- Adding radio services and interfaces from r0sxxx"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "bin/hw/rild"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/libdatamod.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib/libsecril-client.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio.config@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio.config@1.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio.config@1.2.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio.config@1.3.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio.deprecated@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio@1.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio@1.2.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio@1.3.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio@1.4.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio@1.5.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/android.hardware.radio@1.6.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/librilutils.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/libsecril-client.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.radio.bridge@2.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.radio.bridge@2.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.radio.channel@2.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.radio@2.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.radio@2.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.radio@2.2.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target radio configuration and modem binaries"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/cbd"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/secril_config_svc"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/plmn_delta.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/plmn_delta_hktw.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/plmn_se13.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libsec_semRil.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libsec_semRil.so"
LOG_STEP_OUT

# LTE and 5G modem configuration
if [ -f "$TARGET_VENDOR/etc/init/init.vendor.onebinary.rc" ]; then
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.vendor.onebinary.rc"
else
    LOG_STEP_IN "- Adding target 5G modem support"
    DELETE_FROM_WORK_DIR "vendor" "etc/init/init.vendor.onebinary.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.baseband.rc"
    if [ -f "$TARGET_VENDOR/etc/init/init.rilmcpsd.rc" ]; then
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.rilmcpsd.rc"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/mcpsd"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/mcpsr"
    fi
    LOG_STEP_OUT
fi

# Sensors and peripherals
LOG_STEP_IN "- Adding Light HAL from o1sxxx"
ADD_TO_WORK_DIR "o1sxxx" "vendor" "bin/hw/vendor.samsung.hardware.light-service"
ADD_TO_WORK_DIR "o1sxxx" "vendor" "lib64/vendor.samsung.hardware.light-V1-ndk_platform.so"
LOG_STEP_OUT

LOG_STEP_IN "- Adding SysInput 1.3 HAL from r0sxxx"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "bin/hw/vendor.samsung.hardware.sysinput@1.3-service"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.sysinput@1.0.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.sysinput@1.1.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.sysinput@1.2.so"
ADD_TO_WORK_DIR "r0sxxx" "vendor" "lib64/vendor.samsung.hardware.sysinput@1.3.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target sensor and fingerprint HALs"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/sensors/hals.conf"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.biometrics.fingerprint@3.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/fingerprint.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libqfp_sensortest.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libsynaFpSensorTestNwd.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/sensors.bio.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/sensors.grip.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/sensors.sensorhub.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.biometrics.fingerprint@2.1.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/fingerprint.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libqfp_sensortest.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libsynaFpSensorTestNwd.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/sensors.bio.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/sensors.grip.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.biometrics.fingerprint@3.0.so"
LOG_STEP_OUT

# M62 Health HAL under legacy service names
LOG_STEP_IN "- Adding Health HAL from Galaxy M62 under legacy service and manifest names"
EVAL 'cp -a "$WORK_DIR/vendor/bin/hw/vendor.samsung.hardware.health-service" "$WORK_DIR/vendor/bin/hw/android.hardware.health@2.1-service-samsung"'
SET_METADATA "vendor" "bin/hw/android.hardware.health@2.1-service-samsung" 0 2000 755 "u:object_r:hal_health_default_exec:s0"
EVAL 'cp -a "$WORK_DIR/vendor/etc/vintf/manifest/vendor.samsung.hardware.health-service.xml" "$WORK_DIR/vendor/etc/vintf/manifest/android.hardware.health@2.1-samsung.xml"'
SET_METADATA "vendor" "etc/vintf/manifest/android.hardware.health@2.1-samsung.xml" 0 0 644 "u:object_r:vendor_configs_file:s0"
DELETE_FROM_WORK_DIR "vendor" "bin/hw/vendor.samsung.hardware.health-service"
DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/vendor.samsung.hardware.health-service.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.health@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.health@2.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.health@2.1.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.health@2.0.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target thermal and vibrator HALs"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.thermal@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/android.hardware.thermal@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/android.hardware.thermal@2.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/android.hardware.thermal@1.0-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/vibrator.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/vendor.samsung.hardware.thermal@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.thermal@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.thermal@2.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.vibrator@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.vibrator@1.1.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.vibrator@1.2.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.vibrator@1.3.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/android.hardware.thermal@1.0-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/vibrator.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.thermal@1.0.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring shared vendor services and dependencies"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.configstore@1.1-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.dumpstate@1.1-service-lazy"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libpa.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.dumpstate@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.dumpstate@1.1.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libavservices_minijail_vendor.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libhwminijail.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libpa.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.hyper-V2-ndk_platform.so"
LOG_STEP_OUT

# TrustZone and secure storage
LOG_STEP_IN "- Restoring target TrustZone and secure storage"
DELETE_FROM_WORK_DIR "vendor" "tee"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "tee"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/secure_storage_daemon"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/vendor.samsung.hardware.security.engmode@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/vendor.samsung.hardware.security.proca@2.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/vendor.samsung.hardware.security.vaultkeeper@2.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/vendor.samsung.hardware.security.wsm@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libbauthserver.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libbauthtzcommon.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libpassese.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libsecure_storage.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libspictrl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libbauthserver.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libbauthtzcommon.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libpassese.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libsecure_storage.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libspictrl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.security.drk@2.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.security.sem@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.security.skpm@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.tlc.ddar@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.tlc.iccc@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.tlc.payment@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.tlc.snap@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.tlc.ucm@2.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/vendor.samsung.hardware.security.securestorage@3.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libmdf_vendor.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libsec_semHalTlc.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libtlc_comm_ddar.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libtlc_comm_snap.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libtlc_direct_comm_ddar.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libtlc_direct_comm_snap.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.security.securestorage@3.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.security.sem@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.tlc.ddar@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.tlc.snap@1.0-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.tlc.snap@1.0.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring target Keymaster service and libraries"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.keymaster@4.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.keymaster@3.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.keymaster@4.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/android.hardware.keymaster@4.1.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libkeymaster4.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libkeymaster4_1support.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libkeymaster4support.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libkeymaster_helper.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libkeymaster_messages.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libkeymaster_portable.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libpuresoftkeymasterdevice.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libskeymaster4device.so"
LOG_STEP_OUT

LOG_STEP_IN "- Restoring Widevine and Wi-Fi Display HDCP"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.drm@1.3-service.widevine"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/vendor.samsung.hardware.security.widevine.keyprov@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libwvhidl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.security.hdcp.wifidisplay-V2-ndk_platform.so" 0 0 644 "u:object_r:vendor_file:s0"
# DT_NEEDED [android.hardware.common-V2-ndk_platform.so] -> [android.hardware.common-V2-ndk.so]
HEX_PATCH "$WORK_DIR/vendor/lib64/vendor.samsung.hardware.security.hdcp.wifidisplay-V2-ndk_platform.so" \
    "616e64726f69642e68617264776172652e636f6d6d6f6e2d56322d6e646b5f706c6174666f726d2e736f00" "616e64726f69642e68617264776172652e636f6d6d6f6e2d56322d6e646b2e736f00000000000000000000"
LOG_STEP_OUT

# Camera and multimedia
LOG_STEP_IN "- Restoring target camera HAL, multimedia libraries and tuning"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung_slsi.hardware.MultiFrameProcessing20@1.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung_slsi.hardware.MultiFrameProcessing20@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.media.mpp-V1-ndk_platform.so" 0 0 644 "u:object_r:vendor_file:s0"
# DT_NEEDED [android.hardware.common-V2-ndk_platform.so] -> [android.hardware.common-V2-ndk.so]
HEX_PATCH "$WORK_DIR/vendor/lib64/vendor.samsung.hardware.media.mpp-V1-ndk_platform.so" \
    "616e64726f69642e68617264776172652e636f6d6d6f6e2d56322d6e646b5f706c6174666f726d2e736f00" "616e64726f69642e68617264776172652e636f6d6d6f6e2d56322d6e646b2e736f00000000000000000000"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.camera.provider@4.0-service"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/frc_forced_params.ini"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/fruc_kernels.exynos9820.bin"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/camera.device@1.0-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/camera.device@3.2-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/camera.device@3.3-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/camera.device@3.4-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/camera.device@3.5-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/camera.unihal.default.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libBeauty_v4.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libDualCamBokehCapture.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libIDDQD_interface.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libMultiFrameProcessing20Core.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libMultiFrameProcessing20Service.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libMultiFrameProcessing20Tuning.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libOpenCv.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcam_refocus_image.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcam_refocus_video.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libexifa.camera.samsung.so"
SET_METADATA "vendor" "lib/libexifa.camera.samsung.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libexynoscamera3.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libfocuspeaking_interface.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhifistill.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhifistill_tuning.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhifivideo.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhifivideo_interface.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhypermotion_core.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhypermotion_interface.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/librecordalive.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libuniapi.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libuniplugin.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libvdis_core.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libvdis_interface.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/unihal_uniplugin@1.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/vendor.samsung.hardware.camera.device@5.0-impl.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/vendor.samsung.hardware.camera.device@5.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/vendor.samsung.hardware.camera.provider@4.0-legacy.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/vendor.samsung.hardware.camera.provider@4.0.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libBeauty_v4.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libDualCamBokehCapture.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libMultiFrameProcessing20Core.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libMultiFrameProcessing20Service.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libMultiFrameProcessing20Tuning.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libOpenCv.camera.samsung.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdualcam_refocus_image.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libfocuspeaking_interface.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libhifistill.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libhifistill_tuning.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libhypermotion_core.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libhypermotion_interface.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libvdis_core.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libvdis_interface.so"
LOG_STEP_OUT

# Telephoto camera
if [ -f "$TARGET_VENDOR/lib/libdualcam_optical_zoom.so" ]; then
    LOG_STEP_IN "- Adding telephoto camera support"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/djsk"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcam_refocus_image_wt.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcam_refocus_video_wt.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcapture.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcapture_interface.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualpreview_interface.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdualcam_optical_zoom.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdualcam_refocus_image_wt.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdualcapture.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdualcapture_interface.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdualpreview_interface.so"
    if [ "$SOC" = "exynos9820" ]; then
        ADD_TO_WORK_DIR "$MODPATH/exynos9820" "vendor" "lib/egl/libOpenCL_r32p.so"
        ADD_TO_WORK_DIR "$MODPATH/exynos9820" "vendor" "lib/libdualcam_optical_zoom.so"
    fi
    LOG_STEP_OUT
else
    LOG "- Target has no telephoto camera"
fi

# Dual front camera
if [ -f "$TARGET_VENDOR/lib/libdualcam_refocus_image_front.so" ]; then
    LOG_STEP_IN "- Adding dual front camera refocus support"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcam_refocus_image_front.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdualcam_refocus_video_front.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdualcam_refocus_image_front.so"
    LOG_STEP_OUT
else
    LOG "- Target has no dual front camera"
fi

# ToF camera
if [ -f "$TARGET_VENDOR/lib/libTOFProc_interface.so" ]; then
    LOG_STEP_IN "- Adding time-of-flight camera support"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libTOFProc_interface.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libiu456_datapath_processor.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libTOFProc_interface.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libiu456_datapath_processor.so"

    if [ -f "$TARGET_VENDOR/lib/libTOFProc_interface_316.so" ]; then
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libTOFProc_interface_316.so"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdatazip.so"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libdatazip_316.so"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libiu456_datapath_processor_316.so"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libTOFProc_interface_316.so"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdatazip.so"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libdatazip_316.so"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libiu456_datapath_processor_316.so"
    fi
    LOG_STEP_OUT
fi

# Exynos 9820 hardware
if [ "$SOC" = "exynos9820" ]; then
    LOG_STEP_IN "- Removing incompatible Exynos 9825 HALs"
    DELETE_FROM_WORK_DIR "vendor" "bin/hw/vendor.samsung.hardware.gnss@2.1-service"
    DELETE_FROM_WORK_DIR "vendor" "etc/beauty/settings.dat"
    DELETE_FROM_WORK_DIR "vendor" "etc/fstab.exynos9825"
    DELETE_FROM_WORK_DIR "vendor" "etc/gnss/hardware_factors.conf"
    DELETE_FROM_WORK_DIR "vendor" "etc/init/init.exynos9825.cbd.rc"
    DELETE_FROM_WORK_DIR "vendor" "etc/init/init.exynos9825.rc"
    DELETE_FROM_WORK_DIR "vendor" "etc/init/init.exynos9825.usb.rc"
    DELETE_FROM_WORK_DIR "vendor" "etc/init/init.recovery.exynos9825.rc"
    DELETE_FROM_WORK_DIR "vendor" "etc/init/vendor.samsung.hardware.gnss@2.1-service.rc"
    DELETE_FROM_WORK_DIR "vendor" "firmware/listenbackeffect.bin"
    DELETE_FROM_WORK_DIR "vendor" "firmware/sv.bin"
    DELETE_FROM_WORK_DIR "vendor" "lib/hw/audio.primary.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib/hw/camera.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib/hw/gatekeeper.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib/hw/hwcomposer.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib/hw/memtrack.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib/hw/thermal.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib/libFace_Landmark_API.camera.samsung.so"
    DELETE_FROM_WORK_DIR "vendor" "lib/lib_SoundBooster_ver1050.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/hw/android.hardware.gnss@2.1-impl.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/hw/gatekeeper.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/hw/hwcomposer.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/hw/memtrack.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/hw/thermal.exynos9825.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/hw/vendor.samsung.hardware.gnss@2.1-impl.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/libFace_Landmark_API.camera.samsung.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/lib_SoundBooster_ver1050.so"
    DELETE_FROM_WORK_DIR "vendor" "lib64/vendor.samsung.hardware.gnss@2.1.so"
    # Restore the system camera list after deleting both vendor Face Landmark libraries.
    ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "system" "system/etc/public.libraries-camera.samsung.txt"
    LOG_STEP_OUT

    LOG_STEP_IN "- Adding and patching Exynos 9820 HALs and board files"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/gpsd"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/lhd"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung.hardware.security.drk@2.0-service.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mixer_usb_default.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mixer_usb_gray.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mixer_usb_white.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/sensor/lhd.conf"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/APSV_AUDIO_SLSI.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/bidirmic.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/calliope2.dt"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs35l40-bot-dsp1-spk-prot.wmfw"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/dual_cal_wide_swide.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/fmsb.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/rxse.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/txse2.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/txse3.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libLocalTM_capture_core.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libLocalTM_wrapper.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/lib_SoundAlive_SRC384_ver320.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/flp.default.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/gps.default.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libLocalTM_capture_core.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libLocalTM_wrapper.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "ueventd.rc"
    EVAL 'echo "/dev/jsqz                 0660   mediacodec     camera" >> "$WORK_DIR/vendor/ueventd.rc"'
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.cas@1.2-service-lazy"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/lhd.sh"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.gnss@2.0-service"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/fstab.exynos9820"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.cas@1.2-service-lazy.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.exynos9820.cbd.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.exynos9820.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.exynos9820.usb.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.recovery.exynos9820.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung.hardware.gnss@2.0-service.rc"
    ADD_TO_WORK_DIR "$MODPATH/exynos9820" "vendor" "etc/vintf/manifest.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/dnn.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/setfile_3m3.bin"
    SET_METADATA "vendor" "firmware/a2dpcom.bin" 0 0 644 "u:object_r:vendor_file:s0"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/audio.primary.exynos9820.so"
    # HDMI audio
    # AUDIO_OUTPUT_FLAG_MULTI_CH [0x01000000] -> [0x02000000]
    HEX_PATCH "$WORK_DIR/vendor/lib/hw/audio.primary.exynos9820.so" \
        "28d05feaca1028d45feaca70" \
        "28d05fea8a1028d45feaca70"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/camera.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/gatekeeper.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/gralloc.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/hwcomposer.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/memtrack.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/sound_trigger.primary.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/thermal.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/lib_SoundBooster_ver1000.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/unihal_cutils@2.1.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/unihal_main@2.1.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/android.hardware.gnss@2.0-impl.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/gatekeeper.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/gralloc.exynos9820.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9820" "vendor" "lib64/hw/hwcomposer.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/memtrack.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/sound_trigger.primary.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/thermal.exynos9820.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/vendor.samsung.hardware.gnss@2.0-impl.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9820" "vendor" "lib64/libOpenCL_r32p.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/lib_SoundBooster_ver1000.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9820" "vendor" "lib64/sensors.sensorhub.so"
    LOG_STEP_OUT
fi

# Exynos 9825 hardware
if [ "$SOC" = "exynos9825" ]; then
    LOG_STEP_IN "- Adding and patching Exynos 9825 HALs and board files"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/dolby/dax-default.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/gnss/gps.cer"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/emservice.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.nfc.samsung.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/vendor.samsung.hardware.hqm@1.0-service.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/dax_param.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/vts.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libFacePreProcessing.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libDLInterface.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libFacePreProcessing.camera.samsung.so"
    DELETE_FROM_WORK_DIR "vendor" "bin/hw/android.hardware.cas@1.2-service-lazy"
    DELETE_FROM_WORK_DIR "vendor" "etc/init/android.hardware.cas@1.2-service-lazy.rc"
    DELETE_FROM_WORK_DIR "vendor" "etc/permissions/android.hardware.audio.pro.xml"
    DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/android.hardware.cas@1.2-service-lazy.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/android.hardware.cas@1.2-service"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/hw/vendor.samsung.hardware.gnss@2.1-service"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "bin/vendor.samsung.hardware.security.hdcp.wifidisplay-service" 0 2000 755 "u:object_r:hal_hdcp_default_exec:s0"
    # DT_NEEDED [android.hardware.common-V2-ndk_platform.so] -> [android.hardware.common-V2-ndk.so]
    HEX_PATCH "$WORK_DIR/vendor/bin/vendor.samsung.hardware.security.hdcp.wifidisplay-service" \
        "616e64726f69642e68617264776172652e636f6d6d6f6e2d56322d6e646b5f706c6174666f726d2e736f00" "616e64726f69642e68617264776172652e636f6d6d6f6e2d56322d6e646b2e736f00000000000000000000"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/fstab.exynos9825"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/android.hardware.cas@1.2-service.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/init/init.exynos9825.rc"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mixer_gains_r18.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/mixer_paths_r18.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/permissions/android.hardware.wifi.rtt.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/vintf/manifest/android.hardware.cas@1.2-service.xml"
    ADD_TO_WORK_DIR "$MODPATH/exynos9825" "vendor" "etc/vintf/manifest.xml"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/CP_AUDIO_SLSI_SEA.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/CP_AUDIO_SLSI_SWA.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs40l20.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs40l20.wmfw"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs40l25a.wmfw"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs40l25a_cal.wmfw"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs40l25a_clab.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs40l25a_clab.wmfw"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/cs40l25a_exc.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_1rh_es32_b0"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_1rh_es41_b1"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/nvram.txt_1rh_es42_b1"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "firmware/setfile_3m5.bin"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/android.hardware.camera.provider@2.4-legacy.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/android.hardware.camera.provider@2.5-legacy.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9825" "vendor" "lib/egl/libOpenCL_r32p.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/audio.primary.exynos9825.so"
    # HDMI audio
    # AUDIO_OUTPUT_FLAG_MULTI_CH [0x01000000] -> [0x02000000]
    HEX_PATCH "$WORK_DIR/vendor/lib/hw/audio.primary.exynos9825.so" \
        "28d05feaca1028d45feaca70" \
        "28d05fea8a1028d45feaca70"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/camera.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/gatekeeper.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/gralloc.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/hwcomposer.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/memtrack.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/sound_trigger.primary.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/thermal.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/hw/vendor.samsung.hardware.camera.provider@4.0-impl.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libFace_Landmark_API.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/lib_SamsungRec_08020.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/LVACFS_Calibration.dat"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/LVACFS_Configuration.txt"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/LVACFS_ControlParams.txt"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/lib_lvacfs.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9825" "vendor" "lib/libdualcam_optical_zoom.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhumantracking.arcsoft.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libhumantracking_util.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/libveengine.arcsoft.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/unihal_cutils@2.0.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib/unihal_main@2.0.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/gatekeeper.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/gralloc.exynos9825.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9825" "vendor" "lib64/hw/hwcomposer.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/memtrack.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/sound_trigger.primary.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/hw/thermal.exynos9825.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libFace_Landmark_API.camera.samsung.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9825" "vendor" "lib64/libOpenCL_r32p.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libhumantracking.arcsoft.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libhumantracking_util.camera.samsung.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/libveengine.arcsoft.so"
    ADD_TO_WORK_DIR "$MODPATH/exynos9825" "vendor" "lib64/sensors.sensorhub.so"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "lib64/vendor.samsung.hardware.gnss@2.1.so"
    LOG_STEP_OUT
fi

LOG "- Patching init.$SOC.rc"
EVAL "$(printf '%q ' sed -i -E -e '/^    # EAS stune boosting interfaces$/i\
    # SurfaceFlinger GPIS changes the mask of this child cpuset.\
    mkdir /dev/cpuset/sf 0755 system system\
    copy /dev/cpuset/mems /dev/cpuset/sf/mems\
    copy /dev/cpuset/cpus /dev/cpuset/sf/cpus\
    chown system system /dev/cpuset/sf/tasks\
    chown system system /dev/cpuset/sf/cgroup.procs\
    chown system system /dev/cpuset/sf/cpus\
    chmod 0664 /dev/cpuset/sf/tasks\
    chmod 0664 /dev/cpuset/sf/cgroup.procs\
    chmod 0664 /dev/cpuset/sf/cpus\
' \
        -e "/^    chmod 664 \/dev\/cpuset\/(top-app\/|foreground\/|background\/|system-background\/|restricted\/)?cpus$/s/664/0664/" \
        -e "/^    mount_all \/vendor\/etc\/fstab\.$SOC$/s/$/ --early/" "$WORK_DIR/vendor/etc/init/init.$SOC.rc") &&
    $(printf '%q ' echo "# Keystore2 and the vendor Keymaster service run in early_hal.
on late-fs
    class_start early_hal
    mount_all /vendor/etc/fstab.$SOC --late") >> $(printf '%q' "$WORK_DIR/vendor/etc/init/init.$SOC.rc")"

SET_METADATA "vendor" "lib64/libDLInterface.camera.samsung.so" 0 0 644 "u:object_r:vendor_file:s0"

# Target SELinux contexts and API 33 policy
LOG_STEP_IN "- Restoring target SELinux contexts and 33.0 policy"
DELETE_FROM_WORK_DIR "vendor" "etc/selinux"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/selinux_denial_metadata"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/sk/authorize.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vendor_file_contexts"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vendor_hwservice_contexts"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vendor_mac_permissions.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vendor_property_contexts"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vendor_seapp_contexts"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vendor_sepolicy_version"
LOG "- Setting Samsung SE metadata to Android 13 and the local build time"
EVAL 'sed -i -E "/^VE=SEPF_[^_]+_12_/s/_12_/_13_/; s/^BD=.*/BD=$(LC_ALL=C date "+%a %b %d %T %Y")/" "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy_version"'
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vendor_service_contexts"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "vendor" "etc/selinux/vndservice_contexts"
ADD_TO_WORK_DIR "$MODPATH/selinux" "vendor" "etc/selinux/plat_sepolicy_vers.txt" 0 0 644 "u:object_r:vendor_configs_file:s0"
ADD_TO_WORK_DIR "$MODPATH/selinux" "vendor" "etc/selinux/plat_pub_versioned.cil" 0 0 644 "u:object_r:vendor_configs_file:s0"
ADD_TO_WORK_DIR "$MODPATH/selinux" "vendor" "etc/selinux/vendor_sepolicy.cil" 0 0 644 "u:object_r:vendor_configs_file:s0"
LOG_STEP_OUT

LOG_STEP_IN "- Sorting vendor metadata"
EVAL 'sort -u -o "$WORK_DIR/configs/fs_config-vendor" "$WORK_DIR/configs/fs_config-vendor"'
EVAL 'sort -u -o "$WORK_DIR/configs/file_context-vendor" "$WORK_DIR/configs/file_context-vendor"'
LOG_STEP_OUT
unset SOURCE_VENDOR EXTRA_FW_DIR TARGET_VENDOR SOC
