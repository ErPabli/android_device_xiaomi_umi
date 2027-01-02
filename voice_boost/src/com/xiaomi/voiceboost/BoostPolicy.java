// SPDX-License-Identifier: Apache-2.0
package com.xiaomi.voiceboost;

/** Pure decision rule; constants match AudioManager and AudioSystem on UMI. */
final class BoostPolicy {
    static boolean wanted(boolean enabled, int mode, int route, int volume, int max,
            boolean muted) {
        return enabled && mode == 2 && route == 1 && max > 0 && volume == max && !muted;
    }
    static Boolean requested(String parameters) {
        if (parameters == null) return null;
        for (String entry : parameters.split(";")) {
            if ("voice_volume_boost=true".equals(entry.trim())) return Boolean.TRUE;
            if ("voice_volume_boost=false".equals(entry.trim())) return Boolean.FALSE;
        }
        return null;
    }
}
