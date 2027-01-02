// SPDX-License-Identifier: Apache-2.0
package com.xiaomi.voiceboost;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.media.AudioManager;
import android.media.AudioSystem;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.PowerManager;
import android.util.Log;
import java.util.concurrent.Executor;

/** One serial writer. Never records audio or changes stream volume/mixer gains. */
final class VoiceBoostController {
    private static final String TAG = "UmiVoiceBoost";
    private static final String KEY = "voice_volume_boost";
    private final Context context;
    private final SharedPreferences preferences;
    private final AudioManager audio;
    private final Handler handler;
    private final PowerManager.WakeLock wake;
    private final Runnable update = this::reconcile;
    private boolean recovering;
    private boolean fallbackPolling;
    private String lastError;

    VoiceBoostController(Context context, SharedPreferences preferences) {
        this.context = context;
        this.preferences = preferences;
        audio = context.getSystemService(AudioManager.class);
        HandlerThread thread = new HandlerThread("UmiVoiceBoost");
        thread.start();
        handler = new Handler(thread.getLooper());
        wake = context.getSystemService(PowerManager.class)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "UmiVoiceBoost:update");
        wake.setReferenceCounted(false);
        recovering = preferences.getBoolean(VoiceBoostApplication.OWNED, false);
    }

    void start() {
        handler.post(() -> {
            Executor executor = command -> handler.post(command);
            try {
                audio.addOnModeChangedListener(executor, mode -> requestUpdate());
                audio.addOnCommunicationDeviceChangedListener(executor, device -> requestUpdate());
            } catch (RuntimeException error) {
                fallbackPolling = true;
                Log.e(TAG, "Audio listeners unavailable; using fallback checks", error);
            }
            IntentFilter filter = new IntentFilter();
            // Protected system broadcasts; package has no exported mutation receiver.
            filter.addAction("android.media.VOLUME_CHANGED_ACTION");
            filter.addAction("android.media.STREAM_DEVICES_CHANGED_ACTION");
            try {
                context.registerReceiver(new BroadcastReceiver() {
                    @Override public void onReceive(Context ignored, Intent intent) { requestUpdate(); }
                }, filter, null, handler, Context.RECEIVER_EXPORTED);
            } catch (RuntimeException error) {
                fallbackPolling = true;
                Log.e(TAG, "Audio broadcasts unavailable; using fallback checks", error);
            }
            reconcile();
        });
    }

    void requestUpdate() {
        handler.removeCallbacks(update);
        handler.post(update);
    }

    private void error(String message) {
        if (!message.equals(lastError)) Log.w(TAG, message);
        lastError = message;
    }

    private boolean write(boolean enabled) {
        // Journal BEFORE enabling, so a process restart can restore an orphaned request.
        if (enabled && !preferences.edit().putBoolean(VoiceBoostApplication.OWNED, true).commit()) {
            error("Cannot save restore journal; activation cancelled");
            return false;
        }
        int result = AudioSystem.setParameters(KEY + "=" + enabled);
        Boolean readback = BoostPolicy.requested(AudioSystem.getParameters(KEY));
        if (result != 0 || readback == null || readback != enabled) {
            error("Request " + enabled + " failed: status=" + result + " readback=" + readback);
            return false;
        }
        if (!enabled && !preferences.edit().putBoolean(VoiceBoostApplication.OWNED, false).commit()) {
            error("Normal request restored, but restore journal could not be cleared");
            return false;
        }
        lastError = null;
        Log.i(TAG, "Requested " + KEY + "=" + enabled + "; HAL readback agrees (not DSP proof)");
        return true;
    }

    private void reconcile() {
        handler.removeCallbacks(update);
        boolean owned = preferences.getBoolean(VoiceBoostApplication.OWNED, false);
        boolean enabled = preferences.getBoolean(VoiceBoostApplication.ENABLED, false);
        boolean activeCall = false;
        boolean retry = false;
        // No HAL access, polling, or wakelock while disabled with nothing to restore.
        if (!enabled && !owned) return;
        try {
            wake.acquire(5000);
            if (recovering) {
                if (!write(false)) { retry = true; return; }
                recovering = false;
                owned = false;
            }
            if (!enabled) {
                if (owned) retry = !write(false);
                return;
            }
            int mode = audio.getMode();
            activeCall = mode == AudioManager.MODE_IN_CALL;
            boolean desired = BoostPolicy.wanted(enabled, mode,
                    AudioSystem.getDevicesForStream(AudioManager.STREAM_VOICE_CALL),
                    audio.getStreamVolume(AudioManager.STREAM_VOICE_CALL),
                    audio.getStreamMaxVolume(AudioManager.STREAM_VOICE_CALL),
                    audio.isStreamMute(AudioManager.STREAM_VOICE_CALL));
            Boolean current = BoostPolicy.requested(AudioSystem.getParameters(KEY));
            if (desired) {
                if (Boolean.FALSE.equals(current)) retry = !write(true);
                else if (current == null) { error("HAL request state unavailable; activation deferred"); retry = true; }
                // If another producer requested true, leave it alone and do not claim ownership.
            } else if (owned) {
                retry = !write(false);
            }
        } catch (RuntimeException failure) {
            error("Audio state/update unavailable: " + failure);
            // A failed state query must not leave our boost knowingly enabled.
            if (preferences.getBoolean(VoiceBoostApplication.OWNED, false)) {
                try { write(false); }
                catch (RuntimeException restoreFailure) {
                    error("Restore unavailable; journal retained: " + restoreFailure);
                }
            }
            retry = true;
        } finally {
            if (wake.isHeld()) wake.release();
            // Only check regularly during ordinary calls, recovery, or listener failure.
            // Re-reading handles HAL restart clearing its request during an existing call.
            if (retry) handler.postDelayed(update, 5000);
            else if (activeCall) handler.postDelayed(update, 1000);
            else if (fallbackPolling && enabled) handler.postDelayed(update, 5000);
        }
    }
}
