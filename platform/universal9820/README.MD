Universal exynos9820 platform configuration for UN1CA 3

BUGS (25.12.2026):
none

Exclusive features:
- Fully working native One UI 8 Face Unlock
- Resolved performance regressions from One UI 7 to 8
- No repartition needed - just flash the installer .zip over stock partition layout
- FBE v2 encryption
- Working S Pen Air Actions with both Note10 and Note20 pens
- Fixed eSE / Secure element which remained disabled in other ROMs
- All NFC covers working (Clear View, LED Flip Cover, LED Cover)
- Working Object Capture / Dynamic lockscreen clock

- Camera app: Full One UI 8 app
    - Working Ultrawide
    - Resolved the issue with blur affecting camera preview vibrancy
    - Moved top setting panel left of the cutout, at the same place where status bar icons are
    - Fully working post procesing
    - Working portrait mode, without any visual glitches
    - Added back the variable aperture button in Pro mode
    - Added back depth sensor support for front camera Portrait mode
    - Working motion photo

- Heavily updated vendor:
    - Switched to the full Galaxy M62 VNDK33 Android 13 vendor base 
    - Updated the device VINTF compatibility matrix format from 4.0 to 5.0 
    - Uses the shared 33.0 SELinux policy with each target's own contexts. The HRM patch adds API 33 rules for HealthService bridge builds.
    - Updated graphics drivers to r38p1 from M62 (T)
    - Updated Gralloc 2 to Gralloc 4 (LOS Open-Source)
    - Updated Composer service from 2.2 to 2.3 while keeping stock HWC
    - Updated Acrylic to M62 (T)
    - Updated HDR blobs to M62 (T)
    - Restored OpenCL compatibility for the camera
    - Updated OpenVX, the IVA service and the JSQZ image processing library to M62 (T)
    - Updated Live Focus preview and capture, HEIF capture and HiFi Video libraries to M62 (T)
    - Fixed HDMI display output and multichannel audio
    - Updated Audio and Audio Effects HALs to 6.0 with M62 interfaces and utilities, S22 (SM-S901B) service and implementations
    - Updated USB audio, remote submix and ABOX diagnostic tools to M62 (T)
    - Updated several multimedia libraries to M62 (T)
    - Updated Stagefright OMX libraries to M62 (T)
    - Upgraded from OMX to Codec2 (LOS Open-Source)
    - Updated Samsung's Codec2 component store and AAC, AMR, FLAC and MP3 codec libraries to M62 (T)
    - Updated the USB 1.3, Sensors Multi-HAL 2.0, Memtrack 1.0, Gatekeeper 1.0 and ClearKey DRM 1.4 service binaries to M62 (T)
    - Updated the vendor Binder service manager, shell and Toybox utilities to M62 (T)
    - Updated Power HAL to AIDL one from M62 (T)
    - Updated MiscPower to M62 (T)
    - Updated Health HAL to M62 (T)
    - Updated HyPer HAL to M62 (T)
    - Updated EPIC HAL to M62 (T)
    - Updated NNAPI, NPU, EDEN to M62 (T)
    - Updated SNAP to AIDL from M62 (T)

- Disabled A2DP toggle like on stock
- Adjusted QS pull hint arrow on lockscreen for left-cutout devices
- Adjusted QS panel pull area for left-cutout devices
- Fixed Camera Share
- Custom Heart Rate Monitor (HRM) implementation for One UI 8
- Updated to One UI 7 (V) CSC with restored stock S10/N10 app layouts and preserved legacy carriers
