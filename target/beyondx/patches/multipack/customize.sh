#!/usr/bin/env bash

# Normalize the S10 5G resource pack before the shared stock_artwork mod runs.
# stock_artwork preserves an APK already present in the work directory.
_BEYONDX_PACK="system/priv-app/MultipleWallpaperResource/MultipleWallpaperResource.apk"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/priv-app/MultipleWallpaperResource" \
    0 0 755 "u:object_r:system_file:s0" || return 1
DECODE_APK "system" "$_BEYONDX_PACK" || return 1

beyondx_normalize_multipack()
{
    local decoded="$1" number name
    local theme="$decoded/assets/themes.json"
    local public="$decoded/res/values/public.xml"

    # Validate the entire input before changing it; never normalize another pack.
    grep -q 'com.samsung.android.beyondx.p00.wallpapermulti' \
        "$decoded/AndroidManifest.xml" || return 1
    for number in 11 12 13; do
        [ -f "$decoded/res/drawable-xxhdpi-v4/wallpaper_$number.jpg" ] || return 1
        grep -q "\"wallpaper_$number.jpg\"" "$theme" || return 1
        grep -q "name=\"wallpaper_$number\"" "$public" || return 1
    done

    # User-verified artwork: 11 = gold, 12 = black, 13 = silver.
    # Retain resource IDs, image bytes, and wallpaper_files ordering.
    for number in 11 12 13; do
        case "$number" in
            11) name=gold ;;
            12) name=black ;;
            13) name=silver ;;
        esac
        mv "$decoded/res/drawable-xxhdpi-v4/wallpaper_$number.jpg" \
            "$decoded/res/drawable-xxhdpi-v4/wallpaper_$name.jpg" || return 1
        EVAL "$(printf '%q ' sed -i "s/\"wallpaper_$number.jpg\"/\"wallpaper_$name.jpg\"/g" "$theme")" || return 1
        EVAL "$(printf '%q ' sed -i "s/name=\"wallpaper_$number\"/name=\"wallpaper_$name\"/g" "$public")" || return 1
    done

    # Pack-local metadata takes precedence over the old numbered registry.
    # Match the stock beyondx static wallpaper CMF codes.
    EVAL "$(printf '%q ' sed -i '1a\    "wallpaper_cmf": {"wallpaper_silver.jpg": ["zs"], "wallpaper_black.jpg": ["za"], "wallpaper_gold.jpg": ["zd"]},' \
        "$theme")" || return 1
}

beyondx_normalize_multipack "$APKTOOL_DIR/$_BEYONDX_PACK" || return 1
unset -f beyondx_normalize_multipack
unset _BEYONDX_PACK
