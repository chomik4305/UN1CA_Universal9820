LOG_STEP_IN "- Updating Vendor SNAP service to V3"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "etc/vintf/manifest/vendor.samsung.hardware.snap-default.xml"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "lib64/libsnap_compute.so"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "lib64/libsnap_compute_wrapper.so"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "lib64/libsnap_vndk.so"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "lib64/libsnaplite_native.so"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "lib64/libsnaplite_wrapper.so"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "bin/hw/vendor.samsung.hardware.snap-service"
ADD_TO_WORK_DIR "a14nsxx" "vendor" "lib64/vendor.samsung.hardware.snap-V3-ndk.so"
EVAL 'patchelf --add-needed libsnapcompat.so "$WORK_DIR/vendor/bin/hw/vendor.samsung.hardware.snap-service"'
EVAL 'patchelf --add-needed libsnapcompat.so "$WORK_DIR/vendor/lib64/vendor.samsung.hardware.snap-V3-ndk.so"'
LOG_STEP_OUT
