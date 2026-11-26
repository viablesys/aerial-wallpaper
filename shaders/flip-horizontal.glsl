// Mirrors the video (horizontal) on the GPU; vf=hflip/vflip would run on the CPU and turn hardware decoding off.
// Loaded by bin/wall-aerial for video-flip=horizontal.
//!HOOK MAIN
//!BIND HOOKED
//!DESC aerial-wallpaper flip horizontal
vec4 hook() {
    return HOOKED_tex(vec2(1.0 - HOOKED_pos.x, HOOKED_pos.y));
}
