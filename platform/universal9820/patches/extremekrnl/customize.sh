# [
EXTREMEKRNL_REPO="https://github.com/chomik4305/M62-backport-retrofit.git"

BUILD_KERNEL()
(
    cd "$KERNEL_TMP_DIR"
    EVAL "./build.sh -m \"$TARGET_CODENAME\" -k y -r n"
)

SAFE_PULL_CHANGES()
(
    set -eo pipefail

    cd "$KERNEL_TMP_DIR"

    EVAL "git fetch origin"

    LOCAL=$(git rev-parse @)
    REMOTE=$(git rev-parse origin/main)
    BASE=$(git merge-base @ origin/main)

    if [[ "$LOCAL" == "$REMOTE" ]]; then
        LOG "- Local branch is up-to-date with remote."
    elif [[ "$LOCAL" == "$BASE" ]]; then
        LOG "- Fast-forward possible. Pulling."
        EVAL "git pull --ff-only"
    elif [[ "$REMOTE" == "$BASE" ]]; then
        LOGW "- Local branch is ahead of remote. Not doing anything."
    else
        ABORT "ExtremeKRNL history has diverged from origin/main. Reconcile local changes before rebuilding."
    fi
)

REPLACE_KERNEL_BINARIES()
{
    local KERNEL_TMP_DIR="$OUT_DIR/kernel_tmp-$TARGET_PLATFORM-paradigm"
    local KERNEL_OUTPUT="$KERNEL_TMP_DIR/build/out/$TARGET_CODENAME"

    if [[ -d "$KERNEL_TMP_DIR/.git" ]]; then
        LOG "- Checking for ExtremeKRNL updates"
        SAFE_PULL_CHANGES
    else
        LOG "- Cloning ExtremeKRNL Paradigm"
        EVAL "git clone --branch main --single-branch --recurse-submodules \"$EXTREMEKRNL_REPO\" \"$KERNEL_TMP_DIR\""
    fi

    LOG "- Building ExtremeKRNL"
    BUILD_KERNEL

    if [[ ! -s "$KERNEL_OUTPUT/boot.img" || ! -s "$KERNEL_OUTPUT/dtb.img" || ! -s "$KERNEL_OUTPUT/dtbo.img" ]]; then
        ABORT "ExtremeKRNL build did not produce boot, dtb and dtbo images for $TARGET_CODENAME."
    fi

    EVAL "mkdir -p \"$WORK_DIR/kernel\""
    EVAL "cp -f \"$KERNEL_OUTPUT/boot.img\" \"$WORK_DIR/kernel/boot.img\""
    EVAL "cp -f \"$KERNEL_OUTPUT/dtb.img\" \"$WORK_DIR/kernel/dt.img\""
    EVAL "cp -f \"$KERNEL_OUTPUT/dtbo.img\" \"$WORK_DIR/kernel/dtbo.img\""
}
# ]

REPLACE_KERNEL_BINARIES
unset -f REPLACE_KERNEL_BINARIES SAFE_PULL_CHANGES BUILD_KERNEL
unset EXTREMEKRNL_REPO
