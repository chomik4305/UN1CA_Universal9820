SOC="$(GET_PROP "vendor" "ro.product.board")"
FSTAB="$WORK_DIR/vendor/etc/fstab.$SOC"

LOG "- Patching /vendor/etc/fstab.$SOC"

# Move S10's to F2FS - they had ext4 on stock, and F2FS is simply better, Note10 already uses it
LOG "- Changing /data fs to F2FS"
if [[ "$SOC" == "exynos9820" ]]; then
    EVAL "sed -E -i 's|^([^#[:space:]]+[[:space:]]+/data)[[:space:]]+ext4[[:space:]]+[^[:space:]]+[[:space:]]+|\1\tf2fs\tnoatime,nosuid,nodev,discard,usrquota,grpquota,fsync_mode=nobarrier,reserve_root=32768,resgid=5678\t|' \"$FSTAB\""
fi

# Enable FBEv2
LOG "- Enabling FBEv2"
EVAL "sed -E -i '/^[^#[:space:]]+[[:space:]]+\/data[[:space:]]/ {
    /[[:space:]]f2fs[[:space:]]/ s/,check,/,/
    s|fileencryption=ice|fileencryption=aes-256-xts:aes-256-cts:v2,latemount,keydirectory=/metadata/vold/metadata_encryption,formattable|
}' \"$FSTAB\""

EVAL "sed -E -i '/^[^#[:space:]]+[[:space:]]+\/keydata[[:space:]]/ s/,fileencryption=ice//' \"$FSTAB\""

EVAL "sed -E -i 's|^([^#[:space:]]+/by-name/keyrefuge)[[:space:]]+/keyrefuge[[:space:]].*|\1\t/metadata\text4\tnoatime,nosuid,nodev,discard\twait,check|' \"$FSTAB\""
unset FSTAB SOC
