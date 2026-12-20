# Add Snap libs
DELETE_FROM_WORK_DIR "system" "system/lib64/libenn_wrapper_system.so"
ADD_TO_WORK_DIR "r9sxxx" "system" "system/lib64/libeden_wrapper_system.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "r9sxxx" "system" "system/lib64/libsnap_aidl.snap.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"

# Add camera libs
DELETE_FROM_WORK_DIR "system" "system/lib64/libdualcam_refocus_gallery_48.so"
DELETE_FROM_WORK_DIR "system" "system/lib64/libdualcam_refocus_gallery_54.so"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing10.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing20.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing20Day.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing30.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing30Tuning.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libPortraitDistortionCorrectionCali.arcsoft.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/vendor.samsung_slsi.hardware.MultiFrameProcessing20@1.0.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/vendor.samsung_slsi.hardware.iva@1.0.so" 0 0 644 "u:object_r:system_lib_file:s0"

# Add SWISP libs and models
ADD_TO_WORK_DIR "r9sxxx" "system" "system/lib64/libSwIsp_core.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "r9sxxx" "system" "system/lib64/libSwIsp_wrapper_v1.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "r9sxxx" "vendor" "saiv/swisp_1.0"

# Downgrade object capture blobs to T
# We either do this or update GPU drivers to r49p, which causes a performance regression
# T blobs are the last to support Bifrost r38p
ADD_TO_WORK_DIR "c2sxxx" "system" "system/lib64/libobjectcapture.arcsoft.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "c2sxxx" "system" "system/lib64/libobjectcapture_jni.arcsoft.so" 0 0 644 "u:object_r:system_lib_file:s0"

# Add camera and Photo Remaster models
ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "vendor" "etc/VslMesDetector/moire_detection.tflite" 0 0 644 "u:object_r:vendor_configs_file:s0"
ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "vendor" "saiv/mpi_model"

# Enable HDR10+ video recording support
# [mov.w r6, #0x2000] -> [mov.w r6, #0x1000]
HEX_PATCH "$WORK_DIR/system/system/lib/libmediaplayerservice.so" "4ff0060a4ff400567a44" "4ff0060a4ff480567a44"
