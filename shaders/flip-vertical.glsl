// Mirrors the video (vertical) on the GPU; vf=hflip/vflip would run on the CPU and turn hardware decoding off.
// Loaded by bin/wall-aerial for video-flip=vertical.
//!HOOK MAIN
//!BIND HOOKED
//!DESC aerial-wallpaper flip vertical
vec4 hook() {
    return HOOKED_tex(vec2(HOOKED_pos.x, 1.0 - HOOKED_pos.y));
}
