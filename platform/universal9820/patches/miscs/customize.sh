TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"

# For some reason we are missing 2 permissions here: android.hardware.security.model.compatible and android.software.controls
# First one is related to encryption and second one to SmartThings Device Control
LOG "- Patching vendor permissions"
EVAL "sed -i '\$d' \"$WORK_DIR/vendor/etc/permissions/handheld_core_hardware.xml\""
{
    echo ""
    echo "    <!-- Indicate support for the Android security model per the CDD. -->"
    echo "    <feature name=\"android.hardware.security.model.compatible\"/>"
    echo ""
    echo "    <!--  Feature to specify if the device supports controls.  -->"
    echo "    <feature name=\"android.software.controls\"/>"
    echo "</permissions>"
} >> "$WORK_DIR/vendor/etc/permissions/handheld_core_hardware.xml"

# Restore the dedicated Bixby key on targets without the Side key menu.
if [[ "$(GET_FLOATING_FEATURE_CONFIG "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/etc/floating_feature.xml" \
        "SEC_FLOATING_FEATURE_SETTINGS_SUPPORT_FUNCTION_KEY_MENU")" != "TRUE" ]]; then
    LOG "- Restoring bixby key support"
    APPLY_PATCH "system" "system/framework/services.jar" \
        "$MODPATH/patches/system/framework/services.jar/0001-Restore-dedicated-Bixby-key-support.patch"
fi

unset TARGET_FIRMWARE_PATH
