package com.xiaomi.dspvolume;

import android.app.Service;
import android.content.Intent;
import android.content.IntentFilter;
import android.media.AudioManager;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.IBinder;
import android.util.Log;

import androidx.annotation.Nullable;

public class VolumeListenerService extends Service {
    private static final String TAG = "DSPVolume";

    // The MiSound DSP module expects the 15 step MIUI media volume index, while
    // the ROM may use more steps (ro.config.media_vol_steps).
    private static final int DSP_MAX_VOLUME = 15;

    private AudioManager mAudioManager;
    private HandlerThread mThread;
    private Handler mHandler;
    private VolumeListenerReceiver mReceiver;
    private int mLastSent = -1;

    // Always reads the current volume, so a burst of changes ends up as one update.
    private final Runnable mSync = () -> {
        int volume = toDspVolume(
                mAudioManager.getStreamVolume(AudioManager.STREAM_MUSIC),
                mAudioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC));
        if (volume == mLastSent) {
            return;
        }
        mLastSent = volume;
        Log.i(TAG, "volume_change=" + volume);
        mAudioManager.setParameters("volume_change=" + volume + ";flags=8");
    };

    static int toDspVolume(int index, int max) {
        if (index <= 0 || max <= 0) {
            return 0;
        }
        int volume = Math.round((float) index * DSP_MAX_VOLUME / max);
        return Math.max(1, Math.min(DSP_MAX_VOLUME, volume));
    }

    @Override
    public void onCreate() {
        super.onCreate();
        mAudioManager = getSystemService(AudioManager.class);
        mThread = new HandlerThread(TAG);
        mThread.start();
        mHandler = new Handler(mThread.getLooper());
        mReceiver = new VolumeListenerReceiver(this::scheduleSync);
        registerReceiver(mReceiver, new IntentFilter(AudioManager.VOLUME_CHANGED_ACTION));
    }

    private void scheduleSync() {
        mHandler.removeCallbacks(mSync);
        mHandler.post(mSync);
    }

    @Nullable
    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        scheduleSync();
        return START_STICKY;
    }

    @Override
    public void onDestroy() {
        unregisterReceiver(mReceiver);
        mThread.quitSafely();
        super.onDestroy();
    }
}
