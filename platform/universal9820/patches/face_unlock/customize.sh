SKIPUNZIP=1

LOG "- Updating Face Unlock stack to AIDL"
ADD_TO_WORK_DIR "m62xx" "system" "system/etc/permissions/android.hardware.biometrics.face.xml" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "bin/hw/vendor.samsung.hardware.biometrics.face-service" 0 2000 755 "u:object_r:hal_face_default_exec:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "etc/init/face-default-sec.rc" 0 0 644 "u:object_r:vendor_configs_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "etc/vintf/manifest/face-default-sec.xml" 0 0 644 "u:object_r:vendor_configs_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/android.frameworks.cameraservice.device@2.1.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/android.frameworks.cameraservice.service@2.2.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/android.hardware.biometrics.common-V2-ndk.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/android.hardware.biometrics.face-V2-ndk.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/libFaceService.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/libgui_vendor.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/libsecfr_engine.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/libsecfr_model.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "m62xx" "vendor" "lib64/vendor.samsung.hardware.biometrics.face-V2-ndk.so" 0 0 644 "u:object_r:vendor_file:s0"

# Keep the target camera NDK and expose the M62 Keymaster interface to vendor.
EVAL 'cp "$SRC_DIR/prebuilts/samsung/m62xx/vendor/lib64/libcamera2ndk_vendor.so" "$WORK_DIR/vendor/lib64/libcamera2ndk-v33.so"'
SET_METADATA "vendor" "lib64/libcamera2ndk-v33.so" 0 0 644 "u:object_r:vendor_file:s0"
EVAL 'cp "$SRC_DIR/prebuilts/samsung/m62xx/system/lib64/android.hardware.keymaster-V3-ndk.so" "$WORK_DIR/vendor/lib64/android.hardware.keymaster-V3-ndk.so"'
SET_METADATA "vendor" "lib64/android.hardware.keymaster-V3-ndk.so" 0 0 644 "u:object_r:vendor_file:s0"

# Wait for /data before opening face storage.
EVAL "sed -i 's/^service sec-biometrics-face-aidl /service vendor.face_hal /;s/^    class hal$/    class late_start/' \"$WORK_DIR/vendor/etc/init/face-default-sec.rc\""

LOG_STEP_IN "- Use the M62 camera NDK only for face recognition"
# "libcamera2ndk_vendor.so" -> "libcamera2ndk-v33.so"
HEX_PATCH "$WORK_DIR/vendor/lib64/libcamera2ndk-v33.so" \
    "6c696263616d657261326e646b5f76656e646f722e736f00" \
    "6c696263616d657261326e646b2d7633332e736f00000000"
# "libcamera2ndk_vendor.so" -> "libcamera2ndk-v33.so"
HEX_PATCH "$WORK_DIR/vendor/lib64/libFaceService.so" \
    "6c696263616d657261326e646b5f76656e646f722e736f00" \
    "6c696263616d657261326e646b2d7633332e736f00000000"
# Camera ID filter [id <= 19] -> [id == 91] (protected front RGB)
HEX_PATCH "$WORK_DIR/vendor/lib64/libFaceService.so" \
    "1f4c0071e0d79f1a" \
    "1f6c0171e0079f1a"
# initEnroll [mov w2, w0] -> [ldr w2, [x19, #0x98]] (active user ID)
HEX_PATCH "$WORK_DIR/vendor/lib64/libFaceService.so" \
    "3dd20094e203002a" \
    "3dd20094629a40b9"
# initTemplate [cached token] -> [authentication arguments and cached token]
HEX_PATCH "$WORK_DIR/vendor/lib64/libFaceService.so" \
    "8826c9a9230108cb21ffffd042fffff0213c089142b83f918000805270d0009400e4006f602240f9ffd305f8e00302ad\
     e00301ade1830091c5d10094619a40b9e4830091e00313aae20317aae30314aac3d10094" \
    "9442029100e4006f602240f9ffd305f8e00302ade00301ade1830091ccd10094f55bbfa9619a40b9e4030091e00313aa\
     e20317aae30314aac9d10094ff43009105000014e00313aae20317aae30314aac3d10094"
# Front camera tag loop [b.ne] -> [nop]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_model.so" \
    "040d009400030035bf0217eb61ffff54" \
    "040d009400030035bf0217eb1f2003d5"
LOG_STEP_OUT

LOG_STEP_IN "- Report Class 1 face recognition"
# SensorStrength [WEAK] -> [CONVENIENCE]
HEX_PATCH "$WORK_DIR/vendor/bin/hw/vendor.samsung.hardware.biometrics.face-service" \
    "e9530039" \
    "ff530039"
LOG_STEP_OUT

LOG_STEP_IN "- Adapt the M62 engine to the Exynos 982x trusted app"
# Executable PT_LOAD file and memory sizes [0xbbe0] -> [0xc000]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "e0bb000000000000e0bb000000000000" \
    "00c000000000000000c0000000000000"
# Writable PT_LOAD memory size [0x40] -> [0xc750] (challenge and authentication state)
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "1a000000000000004000000000000000" \
    "1a0000000000000050c7000000000000"
# Primary buffer allocation [0x212214] -> [0x212010]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "89428452" \
    "09028452"
# Primary dispatch [TEEC_InvokeCommand] -> [translated command filter]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "bc2b0094" \
    "9f080094"
# Primary reply size [0x212214] -> [0x212010]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "82428452" \
    "02028452"
# Preview buffer allocation [0x72f00] -> [0x72cfc]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "09e08552" \
    "899f8552"
# Secondary dispatch [TEEC_InvokeCommand] -> [pre-enrollment and preview filter]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "f4180094" \
    "6c1b0094"
# Preview reply size [0x72f00] -> [0x72cfc]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "02e08552" \
    "829f8552"
# Preview request [mov w1, #1] -> [mov w1, #2]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "e4430091e00316aa21008052" \
    "e4430091e00316aa41008052"
# Preview command [mov w1, #1] -> [mov w1, #2]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "e00316aa21008052" \
    "e00316aa41008052"
# Security level command [mov w1, #17] -> [mov w1, #19]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "21028052" \
    "61028052"
LOG_STEP_OUT

LOG_STEP_IN "- Translate challenge, enrollment and protected preview requests"
# Challenge generation [primary command] -> [secondary trusted app]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "00e4006f080c84520801a072090e84520901a0720a1084520a01a07282408052e1031f2abf6600b9bfc205f8a06aa83c\
     081284520801a072a06aa93ca94a4891a06aaa3c38a10191a06aa83c081484520801a072e00318aabf6a28b8e5260094\
     8004000fe2ffff9042380191e00315aa81008052e30318aab75a0c29a02e00fde0260094f603002a" \
    "e00315aae103172ae203162ae30314aa38280094f603002a600800341c0000141f2003d51f2003d51f2003d51f2003d5\
     1f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d5\
     1f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d5"
# Enrollment [M62 request] -> [legacy request and final frame template capture]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "00e4006f894a489139a101918862019182408052e00319aae1031f2a7f0300f980c28f3c80c28e3c80c28d3c80c28c3c\
     80c28b3c80c28a3c80c2893c80c2883c80c2873c80c2863c80c2853c00d18f3c00418f3c00418e3c00418d3c00418c3c\
     00418b3c442600942004000f802e00fd0003c03d8082873c008740ad020fc03d08d343f88082883c8182893c82828a3c\
     88520bf897d20bb8c8024039c90640f91f01007208fd41d30801899a480300b9c8024039c90640f91f0100720afd41d3\
     4301899a7f9001f108010054c90a40f91f01007280060391e20303aa2115969ae125009407000014c1fffff0c2fffff0\
     a000805221f43e9142d425918a250094a80640f9e2ffff9089e60491424c1791e00314aa21008052e30319aa48c300f8\
     a80240b9480700b9a80640b9480b00b9a81a40f9484303f8a83a40b9483f00b988260591a18240ad0001803d2101803d\
     0d260094" \
    "e00314aae10318aae203172ae30316aae40315aaf62700944f0000141f2003d51f2003d5880a4291095d40b93f0d0071\
     e14d0054888e4591096140b969020035880a4491097140b93f910171e1010054196940b9b90100343f03427168010054\
     e00315aae103192aeb250094a00240f9810a429121a00191e203192afa250094880a42913302001459020014880a4291\
     19a11191290340b989ffff343f01107148ffff54294340f809ffffb4560200143f10007100be0454452800141f2003d5\
     1f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d5\
     1f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d5\
     1f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d51f2003d5\
     1f2003d5"
# Enrollment progress offset [0x82010] -> [0x102014]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "010c005400e4006fa90a42912081019182858052e1031f2aa80a4291aa8e4591ab4a4891b3831ff818a10191" \
    "010c005400e4006fa90a42912081019182858052e1031f2aa80a4491aa8e4591ab4a4891b3831ff818b10191"
# Enrollment frame command [mov w1, #2] -> [mov w1, #3]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "4240249141008052" \
    "4240249161008052"
# Enrollment rectangle offset [0x82424] -> [0x102228]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "898f84520901a072" \
    "095084520902a072"
# Final frame [clear reply] -> [validate progress and copy template before clearing]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "61040054880a4291" \
    "61040054b6fdff17"
# Enrollment completion command [mov w1, #3] -> [mov w1, #4]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "e00314aa61008052" \
    "e00314aa81008052"
# Completion reply [M62 fields] -> [validated legacy UID length and authenticator ID]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "2a000014880a4291" \
    "2a000014a6fdff17"
# Template source [completion reply] -> [final frame]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "084340f8c80200f9a02640a9" \
    "284340f8c80200f911000014"
LOG_STEP_OUT

LOG_STEP_IN "- Translate lock screen authentication and template delivery"
# Authentication setup [separate request] -> [validate pending transaction and dispatch translated commands]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "c106005400e4006ff90314aa82408052e1031f2a20cf853c281300d1294b48913631009120830eade00316aa20830dad\
     00418f3c00418e3c00418d3c00418c3c00418b3c880084520801a07220830cad20830bad20830aad208309ad208308ad\
     2043803d208304ad208303ad208302ad208301ad208300ad3f6b28f87d230094a004000f382301b920c31ffce92240a9\
     030109cb680400d11ffd03f1e8020054c1ffffd0c2ffffd021f43e91426c1f9180008052db220094e92240a980e20191\
     080109cb027d4092887a01b9e10240f92423009410000014c1ffffd0c2ffffb021f43e9142400791c0008052cd220094\
     340080122b000014837a41b9c1ffffd0c2ffffb0a000805221f43e9142543691c4220094a92240a9030109cb680400d1\
     1f1d03f1e8000054834a02b980020691a10240f9e20303aa0a23009407000014" \
    "c1020054a80000f0090140f93f0114eb41020054092941a93f0117ebe10100545f01186ba1010054091140f93f0115eb\
     41010054890a42912a5d40b95f590071c1000054898e4591346140b91f7d01a91f1100f9530000143400801251000014\
     a90a42912a5d40b95f1d0071410400542a6d40b95fe12e71e1030054a98e45912a6140b98a030035a80a429139020014\
     a80000f0090140f93f0115ebc1020054090940b92a0500515ffd0f71480200541f0100f9a96604b9a092019101a10091\
     e203092a27230094a00000f0010080520285805267230094a00a429100a00191e10318aaa20880521e230094c2ffffb0\
     2c02001434008012940200143f340071806304543f180071406304543f1c0071006304543f200071c06204543f580071\
     61a4ff5468264b291f590071610000543f590071e0610454e0ff9f12c0035fd6"
# Authentication command [mov w1, #5] -> [mov w1, #6]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "a1008052" \
    "c1008052"
# Authentication result and rectangle offsets [0x82010, 0x82420] -> [0x82014, 0x82220]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "080340b9098f8452" \
    "080740b9094f8452"
# Verification [prepare reply] -> [require a matching frame from the trusted app first]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "61050054a80a4291" \
    "61050054bdfdff17"
# Verification request [M62 fields] -> [original token and secure user ID at legacy offsets]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "0005000fc2ffff90" \
    "bdfdff170005000f"
# initTemplate [load templates first] -> [start authentication before template transfer]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "8072019122978052e1031f2a884a489116a10191a9200094080c8452824080520801a072e00316aae1031f2a9f6a28f8\
     a2200094e006000f996200b9802e00fd08034039090740f91f01007208fd41d30801899a88ca00b908034039090740f9\
     1f0100720afd41d34301899a7f9001f1a8060054090b40f91f01007280920191e20303aa2115989a48200094e002c03d\
     894213918036813de08a40ade8d243f8e10ec03d803a813d823e813d28d103f88142813da92240a9030109cb7f041071\
     83ce04b9e2040054a10240f980320391627c409235200094c2ffff90e102805242843791e00314aae30316aa77200094\
     f403002a40040034c1ffffb0c2ffff9021f43e9142740891c0008052e303142ad61f00949fa20f31" \
    "b60000d0df0200f9c02200910100805202848052a92000948062019101008052024c8052a5200094c004000f802e00fd\
     997a00b909034039227d01530107009169000036028740a9030000145f5800f108060054490400d13f8d01f1a8050054\
     82e200b980f2019150200094e80240f9010940a9420001cb5f0004f1a804005482e601b9620000b48092039147200094\
     e80a40b988ea01b9e18a41a9420001cb5f2003f16803005482b602b9620000b480b207913d200094a10a40a9420001cb\
     490400d13ffd0ff148020054c20a00b9c0a2009135200094e82640a9c82601a9e8620091c81200f9e00314aac1008052\
     c2ffff9042a41391e3031faadff6ff9740000035d40200f9f403002a1c000014340080121a000014"
# Template request tags [6, 6] -> [22, 22]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "20200094c004000f" \
    "20200094c006000f"
# Template transfer command [mov w1, #6] -> [mov w1, #22]
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "42c42a91c1008052" \
    "42c42a91c1028052"
# upgradeTemplate [command 22] -> [return -EOPNOTSUPP] (22 is reserved for template transfer)
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "4a1f0094" \
    "c00b8012"
# Executable padding at 0x17be0 -> ARM64 challenge, enrollment and command filters
HEX_PATCH "$WORK_DIR/vendor/lib64/libsecfr_engine.so" \
    "20021fd6$(printf '%02056d' 0)" \
    "20021fd6fd7bb9a9fd030091f35301a9f55b02a9f76303a9f96b04a9fb7305a9e26f00b9430100b533008012f55b42a9\
     e003132af35341a9f76343a9f96b44a9fb7345a9fd7bc7a8c0035fd6170000d0f60300aafc022491f903012a21008052\
     80ff5f08817f0208c2ffff35e0fd07379a23009101838052e0031aaaa1000094820780d201008052f40303aae00303aa\
     9dfeff97e00316aa87d5ff97f303002a40050035d52640f982a380d201008052bb420191e0031baa93feff97e00300b2\
     a02a00f940008052a05a00b9030080d2e00315aa020000902100805242e03b91cde4ff97b8b240f9f303002a80010035\
     380300b4a26a45b9400400511ffc0f71a8020054a1a205918073009196e300a9821b00b9e203022a37feff9781a38052\
     e0031baa77000094e00316aa86d5ff976001003593010034e002249101838052002000916f000094f7022491fffe9f08\
     b7ffff1733008012f1ffff1733008012f6ffff17e06f40b99902002900a68e52980600f9803a00b9f4ffff17fd7bbba9\
     fd030091f35301a9f30300aaf55b02a9150000d0f60301aaa0022491f76303a9f803022a22008052f92300f901fc5f08\
     027c0508c5ffff35010a003701200091000440f91f0013eb41090054240900b4160900b4e30800b4200440f9a00800b4\
     820440f91f0002eb41080054201040b9000400511ffc0f71c807005474004039f4060037941e41d377040091c00280d2\
     1f0014ebe306005479620191a29a80d201008052e00319aa37feff97e00300b2602e00f9e10316aaa20880d260e20191\
     edfdff97a102249160f60291362000912170009122c05fb8e7fdff9760021091c11240b9e20314aa01d00bb8e10317aa\
     18100cb860161391dffdff976002189102000090420c3c91030080d221008052149012b8e00313aa8bd4ff97e303002a\
     a19a8052e00319aa16000094b502249101838052a022009112000094bffe9f08f35341a9e003032af55b42a9f76343a9\
     f92340f9fd7bc5a8c0035fd6770840f9970000b4740440f9800c80d2c9ffff1723008012eeffff1723008012f1ffff17\
     2100000be20300aa000400915f0000393f00006b81ffff54c0035fd67072655f656e726f6c6c00696e6974456e726f6c\
     6c000000000000000000000000000000000000000000000000000000000000000000000000000000000000003f0c0071\
     600100543f040071200100543f380071e00000543f4c0071a0000054e9ffa752e9ff9f723f00096b410000549efdff17\
     e0ff9f12c0035fd600000000000000000000000000000000000000000000000000000000000000000000000000000000\
     0000000000000000000000000000000000000000000000000000000000000000000000003f040071a100005486fdff17\
     e0ff9f12c0035fd6000000003f08007160ffff54fbffff17"
LOG_STEP_OUT
