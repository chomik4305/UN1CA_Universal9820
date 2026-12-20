# shellcheck disable=SC2034
SKIPUNZIP=1

# SEC_PRODUCT_FEATURE_SECURITY_CONFIG_ESE_COS_NAME
if [[ "$TARGET_SECURITY_CONFIG_ESE_COS_NAME" != "UT5.0" ]]; then
    LOG "- Target has no eSE to patch"
    return 0
fi

# Leave the COS name for the shared eSE patch
APPLY_PATCH "system" "system/app/SecureElement/SecureElement.apk" \
    "$MODPATH/SecureElement.apk/0001-Use-legacy-eSE-terminal.patch"

LOG_STEP_IN "- Patching sem_daemon for Gemalto UT5.0"

# "_not_found" -> ro.security.ese.cosname.default
# [adrp x9, #0x5000] -> [adrp x0, #0xc000]
# [add x9, x9, #0xdf0] -> [add x0, x0, #0xb]
# [mov w8, #0x646e] -> [mov x1, sp]
# [ldr x9, [x9]] -> [bl #0x33300]
# [strh w8, [sp, #8]] -> [nop]
# [str x9, [sp]] -> [nop]
HEX_PATCH "$WORK_DIR/system/system/bin/sem_daemon" \
    "6e7f0094e000003589ffffd029c13791c88d8c52290140f9e8130079e90300f9e0030091" \
    "6e7f0094e0000035c0ffffb0002c0091e1030091697f00941f2003d51f2003d5e0030091"

# Use secure SPI in setCosNameProp (CONFIG_ESE_SECURE)
# [mov w0, wzr] -> [mov w0, #0x1]
HEX_PATCH "$WORK_DIR/system/system/bin/sem_daemon" "12040094e0031f2ae1050094" "1204009420008052e1050094"

# "NXP" -> "GEMALTO"
# [adr x1, #0x659f] -> [adr x1, #0xc37f]
HEX_PATCH "$WORK_DIR/system/system/bin/sem_daemon" "1f2003d5a170ea70e0030091" "1f2003d5a15fed70e0030091"

# Default eSE vendor
# [0x1] -> [0x3]
HEX_PATCH "$WORK_DIR/system/system/bin/sem_daemon" "0000000001000000002e696e" "0000000003000000002e696e"

# Skip the direct SPI patch level query
# [bl #0x162a8] -> [nop]
HEX_PATCH "$WORK_DIR/system/system/bin/sem_daemon" "147c009469080094e0031f2a" "147c00941f2003d5e0031f2a"
HEX_PATCH "$WORK_DIR/system/system/bin/sem_daemon" "357b00948a070094e0030032" "357b00941f2003d5e0030032"
HEX_PATCH "$WORK_DIR/system/system/bin/sem_daemon" "987a0094ed060094e0030032" "987a00941f2003d5e0030032"

# HEX_PATCH replaces the executable with a temporary file
EVAL 'chmod 755 "$WORK_DIR/system/system/bin/sem_daemon"'
LOG_STEP_OUT
