// SPDX-License-Identifier: Apache-2.0
package com.xiaomi.voiceboost;

import android.app.Activity;
import android.graphics.Insets;
import android.os.Bundle;
import android.preference.Preference;
import android.preference.PreferenceFragment;
import android.preference.PreferenceScreen;
import android.preference.SwitchPreference;
import android.view.MenuItem;
import android.view.View;
import android.view.WindowInsets;
import android.widget.Toolbar;
import android.widget.Toast;

public final class VoiceBoostActivity extends Activity {
    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setDecorFitsSystemWindows(false);
        setContentView(R.layout.voice_boost_activity);
        View root = findViewById(R.id.voice_boost_root);
        root.setOnApplyWindowInsetsListener((view, windowInsets) -> {
            Insets safe = windowInsets.getInsets(WindowInsets.Type.systemBars()
                    | WindowInsets.Type.displayCutout());
            view.setPadding(safe.left, safe.top, safe.right, safe.bottom);
            // The root owns the system insets; descendants must not add them again.
            return WindowInsets.CONSUMED;
        });
        Toolbar toolbar = findViewById(R.id.voice_boost_toolbar);
        setActionBar(toolbar);
        setTitle(R.string.screen_title);
        if (getActionBar() != null) getActionBar().setDisplayHomeAsUpEnabled(true);
        if (state == null) getFragmentManager().beginTransaction()
                .replace(R.id.voice_boost_content, new SettingsFragment()).commit();
        root.requestApplyInsets();
    }
    @Override public boolean onOptionsItemSelected(MenuItem item) {
        if (item.getItemId() == android.R.id.home) { finish(); return true; }
        return super.onOptionsItemSelected(item);
    }

    public static final class SettingsFragment extends PreferenceFragment {
        private SwitchPreference toggle;
        @Override public void onCreate(Bundle state) {
            super.onCreate(state);
            VoiceBoostApplication app = (VoiceBoostApplication)getActivity().getApplication();
            PreferenceScreen screen = getPreferenceManager().createPreferenceScreen(getActivity());
            toggle = new SwitchPreference(getActivity());
            toggle.setPersistent(false);
            toggle.setTitle(R.string.boost_enabled);
            toggle.setSummary(app.supported()
                    ? R.string.boost_summary : R.string.unsupported);
            toggle.setEnabled(app.supported());
            toggle.setChecked(app.enabled());
            toggle.setOnPreferenceChangeListener((preference, value) -> {
                boolean saved = app.setEnabled((Boolean)value);
                if (!saved) Toast.makeText(getActivity(), R.string.save_failed, Toast.LENGTH_SHORT).show();
                return saved;
            });
            screen.addPreference(toggle);
            Preference info = new Preference(getActivity());
            info.setSummary(R.string.boost_scope);
            info.setSelectable(false);
            screen.addPreference(info);
            setPreferenceScreen(screen);
        }
        @Override public void onResume() {
            super.onResume();
            toggle.setChecked(((VoiceBoostApplication)getActivity().getApplication()).enabled());
        }
    }
}
