// Mirrors the video (both) on the GPU; vf=hflip/vflip would run on the CPU and turn hardware decoding off.
// Loaded by bin/wall-aerial for video-flip=both.
//!HOOK MAIN
//!BIND HOOKED
//!DESC aerial-wallpaper flip both
vec4 hook() {
    return HOOKED_tex(vec2(1.0) - HOOKED_pos);
}
