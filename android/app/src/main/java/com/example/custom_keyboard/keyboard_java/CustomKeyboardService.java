package com.example.custom_keyboard.keyboard_java;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.inputmethodservice.InputMethodService;
import android.inputmethodservice.Keyboard;
import android.inputmethodservice.KeyboardView;
import android.os.Handler;
import android.os.Looper;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputConnection;
import android.widget.Button;
import android.widget.LinearLayout;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

public class CustomKeyboardService extends InputMethodService implements View.OnClickListener {
    public static final String ACTION_THEME_CHANGED = "com.example.custom_keyboard.keyboard_java.THEME_CHANGED";
    public static final String ACTION_TEMPLATES_CHANGED = "com.example.custom_keyboard.keyboard_java.TEMPLATES_CHANGED";
    public static final String ACTION_TEMPLATE_SELECTED = "com.example.custom_keyboard.keyboard_java.TEMPLATE_SELECTED";

    private View keyboardView;
    private boolean isCapsLockOn = false;
    private boolean isSymbolsShown = false;
    private KeyboardPreferences preferences;
    private List<TemplateModel> templates = new ArrayList<>();
    private String activeTemplateId = "";
    private BroadcastReceiver receiver;

    @Override
    public void onCreate() {
        super.onCreate();
        preferences = new KeyboardPreferences(this);
        loadTemplates();
        loadActiveTemplateId();

        // Register broadcast receiver for theme and template changes
        IntentFilter filter = new IntentFilter();
        filter.addAction(ACTION_THEME_CHANGED);
        filter.addAction(ACTION_TEMPLATES_CHANGED);
        filter.addAction(ACTION_TEMPLATE_SELECTED);

        receiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                String action = intent.getAction();
                if (action != null) {
                    switch (action) {
                        case ACTION_THEME_CHANGED:
                            // Reload theme preferences and update UI
                            preferences = new KeyboardPreferences(CustomKeyboardService.this);
                            if (keyboardView != null) {
                                applyTheme();
                            }
                            break;
                        case ACTION_TEMPLATES_CHANGED:
                            // Reload templates
                            loadTemplates();
                            break;
                        case ACTION_TEMPLATE_SELECTED:
                            // Update active template
                            activeTemplateId = intent.getStringExtra("templateId");
                            break;
                    }
                }
            }
        };

        registerReceiver(receiver, filter);
    }

    @Override
    public void onDestroy() {
        if (receiver != null) {
            unregisterReceiver(receiver);
        }
        super.onDestroy();
    }

    @Override
    public View onCreateInputView() {
        // Inflate the keyboard layout
        keyboardView = LayoutInflater.from(this).inflate(R.layout.keyboard_layout, null);

        // Set click listeners for all keys
        setKeyClickListeners();

        // Apply theme from preferences
        applyTheme();

        return keyboardView;
    }

    private void loadTemplates() {
        templates.clear();
        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
        String templatesJson = prefs.getString("templates", "[]");

        try {
            JSONArray jsonArray = new JSONArray(templatesJson);
            for (int i = 0; i < jsonArray.length(); i++) {
                JSONObject json = jsonArray.getJSONObject(i);
                TemplateModel template = new TemplateModel(
                        json.getString("id"),
                        json.getString("name"),
                        json.getString("description"),
                        json.getString("created_at")
                );
                templates.add(template);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }

    private void loadActiveTemplateId() {
        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
        activeTemplateId = prefs.getString("activeTemplate", "");
    }

    private void applyTheme() {
        // Get the parent layout
        LinearLayout keyboardLayout = (LinearLayout) keyboardView;
        keyboardLayout.setBackgroundColor(preferences.getBackgroundColor());

        // Apply theme to all keys
        applyThemeToKeys();
    }

    private void applyThemeToKeys() {
        // Apply to regular keys
        applyThemeToKey(R.id.key_q, false);
        applyThemeToKey(R.id.key_w, false);
        applyThemeToKey(R.id.key_e, false);
        applyThemeToKey(R.id.key_r, false);
        applyThemeToKey(R.id.key_t, false);
        applyThemeToKey(R.id.key_y, false);
        applyThemeToKey(R.id.key_u, false);
        applyThemeToKey(R.id.key_i, false);
        applyThemeToKey(R.id.key_o, false);
        applyThemeToKey(R.id.key_p, false);
        applyThemeToKey(R.id.key_a, false);
        applyThemeToKey(R.id.key_s, false);
        applyThemeToKey(R.id.key_d, false);
        applyThemeToKey(R.id.key_f, false);
        applyThemeToKey(R.id.key_g, false);
        applyThemeToKey(R.id.key_h, false);
        applyThemeToKey(R.id.key_j, false);
        applyThemeToKey(R.id.key_k, false);
        applyThemeToKey(R.id.key_l, false);
        applyThemeToKey(R.id.key_z, false);
        applyThemeToKey(R.id.key_x, false);
        applyThemeToKey(R.id.key_c, false);
        applyThemeToKey(R.id.key_v, false);
        applyThemeToKey(R.id.key_b, false);
        applyThemeToKey(R.id.key_n, false);
        applyThemeToKey(R.id.key_m, false);

        // Apply to special keys
        applyThemeToKey(R.id.key_shift, true);
        applyThemeToKey(R.id.key_backspace, true);
        applyThemeToKey(R.id.key_numbers, true);
        applyThemeToKey(R.id.key_space, true);
        applyThemeToKey(R.id.key_enter, true);

        // Apply to template key if it exists
        applyThemeToKey(R.id.key_template, true);
    }

    private void applyThemeToKey(int keyId, boolean isSpecial) {
        Button button = keyboardView.findViewById(keyId);
        if (button != null) {
            if (isSpecial) {
                button.setBackgroundColor(preferences.getSpecialKeyColor());
                button.setTextColor(preferences.getSpecialKeyTextColor());
            } else {
                button.setBackgroundColor(preferences.getKeyColor());
                button.setTextColor(preferences.getTextColor());
            }
        }
    }

    private void setKeyClickListeners() {
        // Row 1: QWERTYUIOP
        setButtonClickListener(R.id.key_q);
        setButtonClickListener(R.id.key_w);
        setButtonClickListener(R.id.key_e);
        setButtonClickListener(R.id.key_r);
        setButtonClickListener(R.id.key_t);
        setButtonClickListener(R.id.key_y);
        setButtonClickListener(R.id.key_u);
        setButtonClickListener(R.id.key_i);
        setButtonClickListener(R.id.key_o);
        setButtonClickListener(R.id.key_p);

        // Row 2: ASDFGHJKL
        setButtonClickListener(R.id.key_a);
        setButtonClickListener(R.id.key_s);
        setButtonClickListener(R.id.key_d);
        setButtonClickListener(R.id.key_f);
        setButtonClickListener(R.id.key_g);
        setButtonClickListener(R.id.key_h);
        setButtonClickListener(R.id.key_j);
        setButtonClickListener(R.id.key_k);
        setButtonClickListener(R.id.key_l);

        // Row 3: ZXCVBNM + Backspace
        setButtonClickListener(R.id.key_shift);
        setButtonClickListener(R.id.key_z);
        setButtonClickListener(R.id.key_x);
        setButtonClickListener(R.id.key_c);
        setButtonClickListener(R.id.key_v);
        setButtonClickListener(R.id.key_b);
        setButtonClickListener(R.id.key_n);
        setButtonClickListener(R.id.key_m);
        setButtonClickListener(R.id.key_backspace);

        // Row 4: Numbers, Space, Enter, Template
        setButtonClickListener(R.id.key_numbers);
        setButtonClickListener(R.id.key_space);
        setButtonClickListener(R.id.key_enter);
        setButtonClickListener(R.id.key_template);
    }

    private void setButtonClickListener(int buttonId) {
        Button button = keyboardView.findViewById(buttonId);
        if (button != null) {
            button.setOnClickListener(this);
        }
    }

    @Override
    public void onClick(View view) {
        InputConnection inputConnection = getCurrentInputConnection();
        if (inputConnection == null) return;

        int id = view.getId();

        // Update usage statistics
        updateKeyPressStats();

        // Handle special keys
        if (id == R.id.key_backspace) {
            inputConnection.deleteSurroundingText(1, 0);
            return;
        } else if (id == R.id.key_enter) {
            inputConnection.sendKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER));
            return;
        } else if (id == R.id.key_space) {
            inputConnection.commitText(" ", 1);
            return;
        } else if (id == R.id.key_shift) {
            isCapsLockOn = !isCapsLockOn;
            updateKeyboardCase();
            return;
        } else if (id == R.id.key_numbers) {
            isSymbolsShown = !isSymbolsShown;
            switchKeyboardLayout();
            return;
        } else if (id == R.id.key_template) {
            insertActiveTemplate(inputConnection);
            return;
        }

        // Handle regular keys
        Button button = (Button) view;
        String text = button.getText().toString();

        // Apply case based on caps lock state
        if (!isCapsLockOn) {
            text = text.toLowerCase();
        }

        inputConnection.commitText(text, 1);
    }

    // Delete this incomplete method
//    private void updateKeyPressStats() {
//        SharedPreferences prefs = getSharedPreferences("  1);
//    }

    // Keep this complete method
    private void updateKeyPressStats() {
        SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
        SharedPreferences.Editor editor = prefs.edit();

        // Increment total key presses
        long totalKeyPresses = prefs.getLong("totalKeyPresses", 0);
        editor.putLong("totalKeyPresses", totalKeyPresses + 1);

        // Update last used timestamp
        editor.putLong("lastUsed", System.currentTimeMillis());

        editor.apply();
    }
    private void insertActiveTemplate(InputConnection inputConnection) {
        if (activeTemplateId.isEmpty()) {
            return;
        }

        // Find the active template
        for (TemplateModel template : templates) {
            if (template.id.equals(activeTemplateId)) {
                inputConnection.commitText(template.name, 1);

                // Update template usage stats
                SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
                SharedPreferences.Editor editor = prefs.edit();
                long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
                editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
                editor.apply();

                break;
            }
        }
    }

    private void updateKeyboardCase() {
        // Update all letter keys based on caps lock state
        updateKeyCase(R.id.key_q, "Q");
        updateKeyCase(R.id.key_w, "W");
        updateKeyCase(R.id.key_e, "E");
        updateKeyCase(R.id.key_r, "R");
        updateKeyCase(R.id.key_t, "T");
        updateKeyCase(R.id.key_y, "Y");
        updateKeyCase(R.id.key_u, "U");
        updateKeyCase(R.id.key_i, "I");
        updateKeyCase(R.id.key_o, "O");
        updateKeyCase(R.id.key_p, "P");
        updateKeyCase(R.id.key_a, "A");
        updateKeyCase(R.id.key_s, "S");
        updateKeyCase(R.id.key_d, "D");
        updateKeyCase(R.id.key_f, "F");
        updateKeyCase(R.id.key_g, "G");
        updateKeyCase(R.id.key_h, "H");
        updateKeyCase(R.id.key_j, "J");
        updateKeyCase(R.id.key_k, "K");
        updateKeyCase(R.id.key_l, "L");
        updateKeyCase(R.id.key_z, "Z");
        updateKeyCase(R.id.key_x, "X");
        updateKeyCase(R.id.key_c, "C");
        updateKeyCase(R.id.key_v, "V");
        updateKeyCase(R.id.key_b, "B");
        updateKeyCase(R.id.key_n, "N");
        updateKeyCase(R.id.key_m, "M");
    }

    private void updateKeyCase(int keyId, String upperCaseText) {
        Button button = keyboardView.findViewById(keyId);
        if (button != null) {
            button.setText(isCapsLockOn ? upperCaseText : upperCaseText.toLowerCase());
        }
    }

    private void switchKeyboardLayout() {
        // This method would switch between letter and number/symbol layouts
        // For simplicity, we're not implementing the full layout switch in this example
        // In a real implementation, you would inflate a different layout or change the key labels

        // For demonstration, we'll just show a toast
        Handler handler = new Handler(Looper.getMainLooper());
        handler.post(() -> {
            if (isSymbolsShown) {
                // Would switch to symbols layout
            } else {
                // Would switch back to letters layout
            }
        });
    }

    // Inner class to represent a template model in Java
    private static class TemplateModel {
        String id;
        String name;
        String description;
        String createdAt;

        TemplateModel(String id, String name, String description, String createdAt) {
            this.id = id;
            this.name = name;
            this.description = description;
            this.createdAt = createdAt;
        }
    }
}
