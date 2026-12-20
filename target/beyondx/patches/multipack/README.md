# Beyondx MultiPack normalization

Shell-only target adaptation of the original resource-only MultiPack APK:

| Original | Named resource | CMF |
| --- | --- | --- |
| wallpaper_11 | wallpaper_gold | zd |
| wallpaper_12 | wallpaper_black | za |
| wallpaper_13 | wallpaper_silver | zs |

Renames drawable files, their public resource names, and themes.json entries.
Resource IDs, image bytes, shared images 1–10, and application order stay intact.
Pack-local wallpaper_cmf metadata uses the shared DressRoom selector and overrides
the obsolete numbered mapping. No device-specific DressRoom callback code is added.

Device patches run before stock_artwork; its copy-if-missing guard preserves this
pack. The normal final APK build compiles the decoded changes. The shared
DressRoom helper places the matching colour image first for all stock packs;
stock-pack staging continues to use the original metadata order. Other targets
do not load this resource-normalization module. Colour-first preview ordering
was confirmed working on beyondx; beyond2lte regression testing remains pending.
