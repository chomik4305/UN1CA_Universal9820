LOG_STEP_IN "- Use Mali r32p OpenCL for front Portrait capture"
# Keep the format argument and use the freed string space for the driver name.
HEX_PATCH "$WORK_DIR/vendor/lib64/libdualcam_refocus_image_front.so" \
    "47656e6572617465204f70456e7620666f72204f702054797065203a202564206661696c6564210a00" "4f70456e76202564206661696c6564210a0000000000006c69624f70656e434c5f723332702e736f00"
# Pass libOpenCL_r32p.so to android_load_sphal_library.
HEX_PATCH "$WORK_DIR/vendor/lib64/libdualcam_refocus_image_front.so" \
    "201e00f000dc00914120805200013fd6" "201e00f000a821914120805200013fd6"
# Pass libOpenCL_r32p.so to dlopen.
HEX_PATCH "$WORK_DIR/vendor/lib64/libdualcam_refocus_image_front.so" \
    "201e00f000dc0091412080527769f397" "201e00f000a82191412080527769f397"
LOG_STEP_OUT
