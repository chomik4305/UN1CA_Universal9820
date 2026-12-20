SOURCE_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")"
TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"

# Add and patch AirCommand when target firmware includes it and source does not
if [ ! -f "$FW_DIR/$SOURCE_FIRMWARE_PATH/system/system/priv-app/AirCommand/AirCommand.apk" ] && \
   [ -f "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/priv-app/AirCommand/AirCommand.apk" ]; then
    LOG "- Adding AirCommand from b0qxxx"
    ADD_TO_WORK_DIR "b0qxxx" "system" "system/priv-app/AirCommand/AirCommand.apk" 0 0 644 "u:object_r:system_file:s0"
# It also allows connecting Note20 pens on Note10
    LOG_STEP_IN "- Patching AirCommand for legacy BLE S Pen"
    APPLY_PATCH "system" "system/priv-app/AirCommand/AirCommand.apk" \
        "$MODPATH/0001-Fix-legacy-BLE-spen.patch"
    LOG_STEP_OUT
else
    LOG "- Skipping AirCommand (already in source or unsupported by target)"
fi

unset SOURCE_FIRMWARE_PATH TARGET_FIRMWARE_PATH
