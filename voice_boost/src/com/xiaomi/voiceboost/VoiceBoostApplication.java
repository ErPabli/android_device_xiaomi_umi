// SPDX-License-Identifier: Apache-2.0
package com.xiaomi.voiceboost;

import android.app.Application;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.UserManager;

public final class VoiceBoostApplication extends Application {
    static final String ENABLED = "enabled";
    static final String OWNED = "restore_pending";
    private SharedPreferences preferences;
    private VoiceBoostController controller;

    boolean supported() {
        return "umi".equals(Build.DEVICE) && getSystemService(UserManager.class).isSystemUser();
    }

    @Override public void onCreate() {
        super.onCreate();
        preferences = createDeviceProtectedStorageContext()
                .getSharedPreferences("voice_boost", MODE_PRIVATE);
        if (supported()) {
            controller = new VoiceBoostController(this, preferences);
            controller.start();
        }
    }

    boolean enabled() { return preferences.getBoolean(ENABLED, false); }

    boolean setEnabled(boolean enabled) {
        if (!preferences.edit().putBoolean(ENABLED, enabled).commit()) return false;
        if (controller != null) controller.requestUpdate();
        return true;
    }
}
