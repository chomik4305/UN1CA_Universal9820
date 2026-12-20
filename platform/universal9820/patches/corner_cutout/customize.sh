# Only Beyond (S10 series) has corner cutout
if [[ "$TARGET_CODENAME" == *"beyond"* ]]; then
    LOG "- Restoring status bar support for the right cutout"
    APPLY_PATCH "system_ext" "priv-app/SystemUI/SystemUI.apk" \
        "$MODPATH/patches/system_ext/priv-app/SystemUI/SystemUI.apk/0001-Restore-status-bar-support-for-right-cutout.patch"
    LOG "- Extending QS panel pull area"
    APPLY_PATCH "system_ext" "priv-app/SystemUI/SystemUI.apk" \
        "$MODPATH/patches/system_ext/priv-app/SystemUI/SystemUI.apk/0002-Extend-QS-panel-pull-area.patch"
    LOG "- Keeping the lock screen QS arrow clear of the cutout"
    APPLY_PATCH "system_ext" "priv-app/SystemUI/SystemUI.apk" \
        "$MODPATH/patches/system_ext/priv-app/SystemUI/SystemUI.apk/0003-Keep-lock-screen-QS-arrow-clear-of-cutout.patch"
    LOG "- Aligning the AOD battery transition with the lock screen"
    APPLY_PATCH "system" "system/priv-app/AODService_v80/AODService_v80.apk" \
        "$MODPATH/patches/system/priv-app/AODService_v80/AODService_v80.apk/0001-Align-AOD-battery-transition-with-lock-screen.patch"
    APPLY_PATCH "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" \
        "$MODPATH/patches/system/priv-app/SamsungCamera/SamsungCamera.apk/0001-Adjust-camera-UI-for-right-cutout.patch"
fi
