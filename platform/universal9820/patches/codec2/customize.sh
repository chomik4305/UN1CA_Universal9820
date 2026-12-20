LOG "- Removing legacy Exynos OMX components"
DELETE_FROM_WORK_DIR "vendor" "lib/omx"
DELETE_FROM_WORK_DIR "vendor" "lib64/omx"
if [ -f "$WORK_DIR/vendor/etc/media_codecs_wfd.xml" ]; then
    DELETE_FROM_WORK_DIR "vendor" "etc/media_codecs_wfd.xml"
fi
