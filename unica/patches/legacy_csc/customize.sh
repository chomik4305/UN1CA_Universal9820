if ${TARGET_USE_DYNAMIC_PARTITIONS:-false} &&
        ! ${TARGET_RETROFIT_DYNAMIC_PARTITIONS:-false}; then
    return 0
fi

TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"
TARGET_MODEL="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")"

LOG_STEP_IN "- Installing OMC pack for legacy devices"

# Download G998B CSC from external repo
CSC_REPOSITORY="https://github.com/majaahh/proprietary_vendor_samsung_exynos/releases/download"
CSC_RELEASE="G998BXXSJHZC2_XEO_OXM"
CSC_TAR="HOME_CSC_OXM_G998BOXMJHZC2_MQB107295400_REV01_user_low_ship_MULTI_CERT.tar.md5"
CSC_DIR="$ODIN_DIR/SM-G998B_XEO"

# Keep the tars because they are big
if [ ! -s "$CSC_DIR/$CSC_TAR" ] || [ ! -f "$CSC_DIR/.downloaded" ] ||
        [ "$(cat "$CSC_DIR/.downloaded")" != "$CSC_RELEASE/$CSC_TAR" ]; then
    LOG "- Downloading $CSC_TAR"
    EVAL "mkdir -p \"$CSC_DIR\""
    DOWNLOAD_FILE "$CSC_REPOSITORY/$CSC_RELEASE/$CSC_TAR" "$CSC_DIR/$CSC_TAR" || return 1

    LOG "- Verifying $CSC_TAR"
    FILE_NAME="${CSC_TAR%.md5}"

    # Samsung stores the output of `md5sum` at the very end of the file
    LENGTH="32" # Length of MD5 hash
    LENGTH="$((LENGTH + 2))" # 2 whitespace chars
    LENGTH="$((LENGTH + ${#FILE_NAME}))" # File name without .md5 extension
    LENGTH="$((LENGTH + 1))" # 1 newline char

    STORED_HASH="$(tail -c "$LENGTH" "$CSC_DIR/$CSC_TAR" | cut -d " " -f 1 -s)"
    CALCULATED_HASH="$(head -c-$LENGTH "$CSC_DIR/$CSC_TAR" | md5sum | cut -d " " -f 1 -s)"

    if [ ! "$STORED_HASH" ] || [[ "${#STORED_HASH}" != "32" ]] || [[ "$STORED_HASH" != "$CALCULATED_HASH" ]]; then
        LOGE "MD5 error for $CSC_TAR"
        rm -f "$CSC_DIR/$CSC_TAR"
        unset FILE_NAME LENGTH STORED_HASH CALCULATED_HASH CSC_REPOSITORY CSC_RELEASE CSC_TAR CSC_DIR TARGET_FIRMWARE_PATH TARGET_MODEL
        LOG_STEP_OUT
        return 0
    fi

    echo -n "$CSC_RELEASE/$CSC_TAR" > "$CSC_DIR/.downloaded"

    unset FILE_NAME LENGTH STORED_HASH CALCULATED_HASH
fi

CSC_TMP="$(mktemp -d)"
CSC_MNT="$CSC_TMP/mnt"
EVAL "mkdir -p \"$CSC_MNT\""

rm -rf "$WORK_DIR/prism" "$WORK_DIR/optics"
EVAL "mkdir -p \"$WORK_DIR/configs\""

for PARTITION in "prism" "optics"; do
    LOG "- Extracting $PARTITION.img from $CSC_TAR"
    if tar tf "$CSC_DIR/$CSC_TAR" "$PARTITION.img.lz4" &> /dev/null; then
        tar xf "$CSC_DIR/$CSC_TAR" -C "$CSC_TMP" "$PARTITION.img.lz4"
        lz4 -d --rm "$CSC_TMP/$PARTITION.img.lz4" "$CSC_TMP/$PARTITION.img"
    elif tar tf "$CSC_DIR/$CSC_TAR" "$PARTITION.img.ext4" &> /dev/null; then
        tar xf "$CSC_DIR/$CSC_TAR" -C "$CSC_TMP" "$PARTITION.img.ext4"
        mv -f "$CSC_TMP/$PARTITION.img.ext4" "$CSC_TMP/$PARTITION.img"
    elif tar tf "$CSC_DIR/$CSC_TAR" "$PARTITION.img" &> /dev/null; then
        tar xf "$CSC_DIR/$CSC_TAR" -C "$CSC_TMP" "$PARTITION.img"
    fi

    simg2img "$CSC_TMP/$PARTITION.img" "$CSC_TMP/$PARTITION.raw.img"
    mv -f "$CSC_TMP/$PARTITION.raw.img" "$CSC_TMP/$PARTITION.img"

    LOG "- Installing $PARTITION from G998B stock CSC"
    sudo mount -o ro "$CSC_TMP/$PARTITION.img" "$CSC_MNT"
    EVAL "sudo cp -a -T \"$CSC_MNT\" \"$WORK_DIR/$PARTITION\""
    sudo chown -hR "$(whoami):$(whoami)" "$WORK_DIR/$PARTITION"
    [ -d "$WORK_DIR/$PARTITION/lost+found" ] && rm -rf "$WORK_DIR/$PARTITION/lost+found"

    # Generate metadata as in extract_fw.sh. Skip the discarded lost+found tree.
    LOG "- Generating fs_config/file_context for $PARTITION.img..."
    # Keep generated metadata owned by the build user.
    # shellcheck disable=SC2024
    sudo find "$CSC_MNT" -path "$CSC_MNT/lost+found" -prune -o -print | sudo xargs -I "{}" -P "$(nproc)" stat -c "%n %u %g %a capabilities=0x0" "{}" > "$WORK_DIR/configs/fs_config-$PARTITION"
    # shellcheck disable=SC2024
    sudo find "$CSC_MNT" -path "$CSC_MNT/lost+found" -prune -o -print | sudo xargs -I "{}" -P "$(nproc)" sh -c 'echo "$1 $(getfattr -n security.selinux --only-values -h --absolute-names "$1")"' "sh" "{}" > "$WORK_DIR/configs/file_context-$PARTITION"
    sort -o "$WORK_DIR/configs/fs_config-$PARTITION" "$WORK_DIR/configs/fs_config-$PARTITION"
    sort -o "$WORK_DIR/configs/file_context-$PARTITION" "$WORK_DIR/configs/file_context-$PARTITION"
    EVAL "sed -i \"s|$CSC_MNT|/$PARTITION|g\" \"$WORK_DIR/configs/file_context-$PARTITION\""
    EVAL "sed -i -e \"s|$CSC_MNT | |g\" -e \"s|$CSC_MNT|$PARTITION|g\" \"$WORK_DIR/configs/fs_config-$PARTITION\""
    EVAL "$(printf '%q ' sed -i -e "s|\.|\\\.|g" -e "s|\+|\\\+|g" -e "s|\[|\\\[|g" \
        -e "s|\]|\\\]|g" -e "s|\*|\\\*|g" "$WORK_DIR/configs/file_context-$PARTITION")"

    sudo umount "$CSC_MNT" 2> /dev/null || true
done

rm -rf "$CSC_TMP"
unset CSC_REPOSITORY CSC_RELEASE CSC_TAR CSC_DIR CSC_TMP CSC_MNT PARTITION

LOG_STEP_OUT

# Update model and OS version tags in optics
LOG "- Patching CSC model"
EVAL "$(printf '%q ' find "$WORK_DIR/optics" -type f -exec sed -i -e "s/SAOMC_SM-G998B/SAOMC_${TARGET_MODEL}/g" \
    -e '/SAOMC_/s/_15_/_16_/g' {} +)"

# Restore home screen and app drawer layouts from target stock CSC
LOG_STEP_IN "- Restoring home screen and app layout from target stock CSC"
TARGET_OMC="$FW_DIR/$TARGET_FIRMWARE_PATH/product/omc"
if [ ! -d "$TARGET_OMC" ]; then
    LOG "- No target stock CSC found in ${FW_DIR//$SRC_DIR\//}/$TARGET_FIRMWARE_PATH/product, keeping G998B layouts"
else
    PATCHED=0
    SKIPPED=0
    IDENTICAL=0
    for DONOR_DIR in "$WORK_DIR/prism/etc/carriers/"* "$WORK_DIR/prism/etc/carriers/single/"*; do
        [ -d "$DONOR_DIR" ] || continue
        CSC="$(basename "$DONOR_DIR")"
        [ "$CSC" = "single" ] && continue
        for LAYOUT_FILE in "default_workspace.xml" "default_application_order.xml"; do
            [ -f "$DONOR_DIR/$LAYOUT_FILE" ] || continue
            STOCK_LAYOUT=""
            if [ -f "$TARGET_OMC/$CSC/etc/$LAYOUT_FILE" ]; then
                STOCK_LAYOUT="$TARGET_OMC/$CSC/etc/$LAYOUT_FILE"
            elif [ -f "$TARGET_OMC/single/$CSC/etc/$LAYOUT_FILE" ]; then
                STOCK_LAYOUT="$TARGET_OMC/single/$CSC/etc/$LAYOUT_FILE"
            fi
            if [ -n "$STOCK_LAYOUT" ]; then
                if cmp -s "$STOCK_LAYOUT" "$DONOR_DIR/$LAYOUT_FILE"; then
                    IDENTICAL=$((IDENTICAL + 1))
                    continue
                fi
                # Redirect keeps the existing destination inode/permissions,
                # so fs_config/file_context entries stay valid
                cat "$STOCK_LAYOUT" > "$DONOR_DIR/$LAYOUT_FILE"
                PATCHED=$((PATCHED + 1))
            else
                SKIPPED=$((SKIPPED + 1))
            fi
        done
    done
    LOG "- Patched $PATCHED layout files from target stock CSC ($SKIPPED kept as G998B, no stock match, $IDENTICAL already identical)"
    unset PATCHED SKIPPED IDENTICAL DONOR_DIR CSC LAYOUT_FILE STOCK_LAYOUT
fi
unset TARGET_OMC
LOG_STEP_OUT

# Stage prism and optics inside /product and bind-mount on early-init
LOG_STEP_IN "- Staging Prism and Optics in product"

for PARTITION in "prism" "optics"; do
    if [[ ! -d "$WORK_DIR/system/$PARTITION" || -L "$WORK_DIR/system/$PARTITION" ]]; then
        LOGE "Missing root mount point /$PARTITION"
        continue
    fi
    if [[ -e "$WORK_DIR/product/$PARTITION" || -L "$WORK_DIR/product/$PARTITION" ]]; then
        LOGE "Conflicting CSC path /product/$PARTITION"
        continue
    fi

    awk -v part="$PARTITION" -v dest="product" '
        $1 == "/" part || index($1, "/" part "/") == 1 {print "/" dest $0; count++}
        END {exit count == 0}
    ' "$WORK_DIR/configs/file_context-$PARTITION" >> "$WORK_DIR/configs/file_context-product"
    awk -v part="$PARTITION" -v dest="product" '
        /^[[:space:]]/ && NF {print dest "/" part $0; next}
        $1 == part || index($1, part "/") == 1 {print dest "/" $0; count++}
        END {exit count == 0}
    ' "$WORK_DIR/configs/fs_config-$PARTITION" >> "$WORK_DIR/configs/fs_config-product"
    mv -- "$WORK_DIR/$PARTITION" "$WORK_DIR/product/$PARTITION" || return 1
    if [[ "$PARTITION" == "prism" ]]; then
        LOG_STEP_IN "- Debloating prism"
        DELETE_FROM_WORK_DIR "product" "prism/app"
        DELETE_FROM_WORK_DIR "product" "prism/priv-app"
        DELETE_FROM_WORK_DIR "product" "prism/sipdb/SwiftKey"
        DELETE_FROM_WORK_DIR "product" "prism/sipdb/SOGOUDB"
        DELETE_FROM_WORK_DIR "product" "prism/sipdb/Xt9"
        DELETE_FROM_WORK_DIR "product" "prism/HWRDB/data/hwr_ko_KR.dat"
        DELETE_FROM_WORK_DIR "product" "prism/HWRDB/data/hwr_zh_CN.dat"
        DELETE_FROM_WORK_DIR "product" "prism/HWRDB/data/hwr_zh_HK.dat"
        DELETE_FROM_WORK_DIR "product" "prism/HWRDB/data/hwr_zh_TW.dat"
        DELETE_FROM_WORK_DIR "product" "prism/media"
        LOG_STEP_OUT
    fi
done
unset PARTITION

INIT_RC="$WORK_DIR/system/system/etc/init/hw/init.rc"
if grep -Eq '^on early-init[[:space:]]*$' "$INIT_RC" 2> /dev/null; then
    EVAL "$(printf '%q ' sed -i "/^on early-init[[:space:]]*$/a\\    mount none /product/prism /prism bind\n    mount none /product/optics /optics bind" "$INIT_RC")"
fi
unset INIT_RC
LOG_STEP_OUT

unset TARGET_FIRMWARE_PATH TARGET_MODEL
