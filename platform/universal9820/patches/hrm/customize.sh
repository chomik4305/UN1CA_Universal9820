# shellcheck disable=SC2034
SKIPUNZIP=1

TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"

if [ ! -f "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/priv-app/HealthServicePAR/HealthServicePAR.apk" ]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    unset TARGET_FIRMWARE_PATH
    return 0
fi

# Some targets retain 32-bit vendor libraries but only run arm64 apps.
HRM_ARM64_ONLY=false
if [ "$(GET_PROP vendor ro.zygote)" = "zygote64" ] ||
    [ "$(GET_PROP system ro.system.product.cpu.abilist)" = "arm64-v8a" ] ||
    { [ -f "$WORK_DIR/system/system/bin/app_process64" ] && [ ! -f "$WORK_DIR/system/system/bin/app_process32" ]; }; then
    HRM_ARM64_ONLY=true
fi

# Stock HRM support
LOG_STEP_IN "- Adding stock HRM blobs"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/permissions/privapp-permissions-com.sec.android.service.health.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/permissions/android.hardware.sensor.heartrate.xml"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/permissions/com.sec.feature.spo2.xml"
if ! $HRM_ARM64_ONLY; then
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib/libhr.so"
fi
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libhr.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/priv-app/HealthServicePAR/HealthServicePAR.apk"
LOG_STEP_OUT

# Samsung ships arm64 PlatformStrings beside the APK, which only embeds armeabi.
if $HRM_ARM64_ONLY; then
    HRM_PLATFORM_LIB="$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/priv-app/HealthServicePAR/lib/arm64/libPlatformStrings.so"
    if [ -f "$HRM_PLATFORM_LIB" ]; then
        LOG_STEP_IN "- Adding arm64 support to HealthServicePAR"
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/priv-app/HealthServicePAR/lib/arm64/libPlatformStrings.so"
        DECODE_APK "system" "system/priv-app/HealthServicePAR/HealthServicePAR.apk"
        HRM_APK_LIB="$APKTOOL_DIR/system/priv-app/HealthServicePAR/HealthServicePAR.apk/lib/arm64-v8a"
        EVAL 'install -Dm644 "$HRM_PLATFORM_LIB" "$HRM_APK_LIB/libPlatformStrings.so"'
        unset HRM_APK_LIB
        LOG_STEP_OUT
    else
        LOG "- Target firmware lacks arm64 libPlatformStrings.so for HealthServicePAR"
    fi
    unset HRM_PLATFORM_LIB
fi
unset TARGET_FIRMWARE_PATH

LOG "- Granting BODY_SENSORS on Samsung Health installation"
APPLY_PATCH "system" "system/framework/services.jar" \
    "$MODPATH/patches/system/framework/services.jar/0001-Grant-BODY_SENSORS-to-Samsung-Health.patch"

# HealthService bridge
if ! $HRM_ARM64_ONLY; then
    LOG_STEP_IN "- Adding HRM bridge runtime libraries"
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/lib/libhealth_hrm_bridge.so" 0 0 644 "u:object_r:system_lib_file:s0"
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/lib64/libhealth_hrm_bridge.so" 0 0 644 "u:object_r:system_lib_file:s0"
    LOG_STEP_OUT
else
    LOG "- Adding HRM bridge runtime library"
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/lib64/libhealth_hrm_bridge.so" 0 0 644 "u:object_r:system_lib_file:s0"
fi
unset HRM_ARM64_ONLY

LOG "- Patching HealthService for HRM bridge"
APPLY_PATCH "system" "system/priv-app/HealthServicePAR/HealthServicePAR.apk" \
    "$MODPATH/patches/system/priv-app/HealthServicePAR/HealthServicePAR.apk/0001-Fix-HRM.patch"

# Read-only access to the HRM configuration
HRM_CIL="$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"
LOG_STEP_IN "- Adding HRM bridge SELinux rules"
EVAL 'cat "$MODPATH/hrm.cil" >> "$HRM_CIL"'
unset HRM_CIL
LOG_STEP_OUT
