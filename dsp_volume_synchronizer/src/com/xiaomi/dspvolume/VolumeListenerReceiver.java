package com.xiaomi.dspvolume;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.media.AudioManager;

public class VolumeListenerReceiver extends BroadcastReceiver {
    private final Runnable mOnMusicVolumeChanged;

    VolumeListenerReceiver(Runnable onMusicVolumeChanged) {
        mOnMusicVolumeChanged = onMusicVolumeChanged;
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        if (intent.getIntExtra(AudioManager.EXTRA_VOLUME_STREAM_TYPE, -1)
                == AudioManager.STREAM_MUSIC) {
            mOnMusicVolumeChanged.run();
        }
    }
}
