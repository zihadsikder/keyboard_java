package com.example.custom_keyboard.keyboard_java;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.graphics.drawable.Drawable;
import android.inputmethodservice.InputMethodService;
import android.os.Handler;
import android.os.Looper;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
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
    public static final String ACTION_SETTINGS_CHANGED = "com.example.custom_keyboard.keyboard_java.SETTINGS_CHANGED";
    private static final int KEYBOARD_LETTERS = 0;
    private static final int KEYBOARD_NUMBERS = 1;
    private static final int KEYBOARD_SYMBOLS = 2;

    private int currentKeyboardLayout = KEYBOARD_LETTERS;
    private View lettersView;
    private View numbersView;
    private View symbolsView;
    private View keyboardView;
    private boolean isCapsLockOn = false;
    private boolean isSymbolsShown = false;
    private KeyboardPreferences preferences;
    private List<TemplateModel> templates = new ArrayList<>();
    private String activeTemplateId = "";
    private BroadcastReceiver receiver;

    private boolean autoCorrect = true;
    private boolean quickPredictionInsert = true;
    private boolean showNumberRow = false;
    private boolean accentedCharacters = true;
    private boolean longPressAccents = false;

    @Override
    public void onCreate() {
        super.onCreate();
        preferences = new KeyboardPreferences(this);
        loadTemplates();
        loadActiveTemplateId();
        loadSettings();

        // Register broadcast receiver for theme and template changes
        IntentFilter filter = new IntentFilter();
        filter.addAction(ACTION_THEME_CHANGED);
        filter.addAction(ACTION_TEMPLATES_CHANGED);
        filter.addAction(ACTION_TEMPLATE_SELECTED);
        filter.addAction(ACTION_SETTINGS_CHANGED);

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
                        case ACTION_SETTINGS_CHANGED:
                            // Reload settings and update UI
                            loadSettings();
                            updateKeyboardLayout();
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
        // Inflate all keyboard layouts
        lettersView = LayoutInflater.from(this).inflate(R.layout.keyboard_layout, null);
        numbersView = LayoutInflater.from(this).inflate(R.layout.keyboard_layout_numbers, null);
        symbolsView = LayoutInflater.from(this).inflate(R.layout.keyboard_layout_symbols, null);

        // Set click listeners for all layouts
        setLettersKeyClickListeners();
        setNumbersKeyClickListeners();
        setSymbolsKeyClickListeners();

        // Apply theme to all layouts
        applyThemeToView(lettersView);
        applyThemeToView(numbersView);
        applyThemeToView(symbolsView);

        // Set the current view
        keyboardView = getCurrentKeyboardView();

        return keyboardView;
    }

    private View getCurrentKeyboardView() {
        switch (currentKeyboardLayout) {
            case KEYBOARD_NUMBERS:
                return numbersView;
            case KEYBOARD_SYMBOLS:
                return symbolsView;
            case KEYBOARD_LETTERS:
            default:
                return lettersView;
        }
    }

    private void switchKeyboardLayout(int layout) {
        if (currentKeyboardLayout == layout) {
            return;
        }

        currentKeyboardLayout = layout;
        keyboardView = getCurrentKeyboardView();
        setInputView(keyboardView);
    }

    // Add these methods to set click listeners for each layout
    private void setLettersKeyClickListeners() {
        // Row 1: QWERTYUIOP
        setButtonClickListener(lettersView, R.id.key_q);
        setButtonClickListener(lettersView, R.id.key_w);
        setButtonClickListener(lettersView, R.id.key_e);
        setButtonClickListener(lettersView, R.id.key_r);
        setButtonClickListener(lettersView, R.id.key_t);
        setButtonClickListener(lettersView, R.id.key_y);
        setButtonClickListener(lettersView, R.id.key_u);
        setButtonClickListener(lettersView, R.id.key_i);
        setButtonClickListener(lettersView, R.id.key_o);
        setButtonClickListener(lettersView, R.id.key_p);

        // Row 2: ASDFGHJKL
        setButtonClickListener(lettersView, R.id.key_a);
        setButtonClickListener(lettersView, R.id.key_s);
        setButtonClickListener(lettersView, R.id.key_d);
        setButtonClickListener(lettersView, R.id.key_f);
        setButtonClickListener(lettersView, R.id.key_g);
        setButtonClickListener(lettersView, R.id.key_h);
        setButtonClickListener(lettersView, R.id.key_j);
        setButtonClickListener(lettersView, R.id.key_k);
        setButtonClickListener(lettersView, R.id.key_l);

        // Row 3: ZXCVBNM + Backspace
        setButtonClickListener(lettersView, R.id.key_shift);
        setButtonClickListener(lettersView, R.id.key_z);
        setButtonClickListener(lettersView, R.id.key_x);
        setButtonClickListener(lettersView, R.id.key_c);
        setButtonClickListener(lettersView, R.id.key_v);
        setButtonClickListener(lettersView, R.id.key_b);
        setButtonClickListener(lettersView, R.id.key_n);
        setButtonClickListener(lettersView, R.id.key_m);
        setButtonClickListener(lettersView, R.id.key_backspace);

        // Row 4: Numbers, Space, Enter, Template
        setButtonClickListener(lettersView, R.id.key_numbers);
        setButtonClickListener(lettersView, R.id.key_space);
        setButtonClickListener(lettersView, R.id.key_enter);
        setButtonClickListener(lettersView, R.id.key_template);
    }

    private void setNumbersKeyClickListeners() {
        // Set listeners for number keys
        for (int i = 0; i <= 9; i++) {
            int resId = getResources().getIdentifier("key_" + i, "id", getPackageName());
            setButtonClickListener(numbersView, resId);
        }

        // Set listeners for symbol keys in the numbers layout
        setButtonClickListener(numbersView, R.id.key_at);
        setButtonClickListener(numbersView, R.id.key_hash);
        // ... add all other symbol keys

        // Add listener for the ABC key
        Button abcButton = numbersView.findViewById(R.id.key_abc);
        if (abcButton != null) {
            abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
        }

        // Add listener for the symbols key
        Button symbolsButton = numbersView.findViewById(R.id.key_symbols);
        if (symbolsButton != null) {
            symbolsButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_SYMBOLS));
        }

        // Add listeners for space, backspace, enter
        setButtonClickListener(numbersView, R.id.key_space_num);
        setButtonClickListener(numbersView, R.id.key_backspace_num);
        setButtonClickListener(numbersView, R.id.key_enter_num);
    }

    private void setSymbolsKeyClickListeners() {
        // Set listeners for symbol keys
        setButtonClickListener(symbolsView, R.id.key_tilde);
        setButtonClickListener(symbolsView, R.id.key_grave);
        // ... add all other symbol keys

        // Add listener for the ABC key
        Button abcButton = symbolsView.findViewById(R.id.key_abc_sym);
        if (abcButton != null) {
            abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
        }

        // Add listener for the 123 key
        Button numbersButton = symbolsView.findViewById(R.id.key_123);
        if (numbersButton != null) {
            numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
        }

        // Add listeners for space, backspace, enter
        setButtonClickListener(symbolsView, R.id.key_space_sym);
        setButtonClickListener(symbolsView, R.id.key_backspace_sym);
        setButtonClickListener(symbolsView, R.id.key_enter_sym);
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
        applyThemeToView(lettersView);
        applyThemeToView(numbersView);
        applyThemeToView(symbolsView);
    }

    private void applyThemeToView(View keyboardView) {
        if (keyboardView == null) return;

        // Get the parent layout
        LinearLayout keyboardLayout = (LinearLayout) keyboardView;
        keyboardLayout.setBackgroundColor(preferences.getBackgroundColor());

        // If we have a background image, set it
        if (preferences.hasBackgroundImage()) {
            try {
                Drawable background = preferences.getBackgroundImage();
                if (background != null) {
                    keyboardLayout.setBackground(background);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        // Apply theme to all keys in the view
        applyThemeToKeysInView(keyboardView);
    }

    private void applyThemeToKeysInView(View keyboardView) {
        // Apply to all buttons in the view
        if (keyboardView instanceof ViewGroup) {
            ViewGroup viewGroup = (ViewGroup) keyboardView;
            for (int i = 0; i < viewGroup.getChildCount(); i++) {
                View child = viewGroup.getChildAt(i);
                if (child instanceof Button) {
                    boolean isSpecial = isSpecialKey((Button) child);
                    applyThemeToButton((Button) child, isSpecial);
                } else if (child instanceof ViewGroup) {
                    applyThemeToKeysInView(child);
                }
            }
        }
    }

    private boolean isSpecialKey(Button button) {
        // Determine if this is a special key based on its ID or text
        try {
            String id = getResources().getResourceEntryName(button.getId());
            return id.contains("shift") || id.contains("backspace") ||
                    id.contains("numbers") || id.contains("symbols") ||
                    id.contains("abc") || id.contains("enter") ||
                    id.contains("123");
        } catch (Exception e) {
            return false;
        }
    }

    private void applyThemeToButton(Button button, boolean isSpecial) {
        if (isSpecial) {
            button.setBackgroundColor(preferences.getSpecialKeyColor());
            button.setTextColor(preferences.getSpecialKeyTextColor());
        } else {
            button.setBackgroundColor(preferences.getKeyColor());
            button.setTextColor(preferences.getTextColor());
        }
    }

    private void setButtonClickListener(View parentView, int buttonId) {
        Button button = parentView.findViewById(buttonId);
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
        if (id == R.id.key_backspace || id == R.id.key_backspace_num || id == R.id.key_backspace_sym) {
            inputConnection.deleteSurroundingText(1, 0);
            return;
        } else if (id == R.id.key_enter || id == R.id.key_enter_num || id == R.id.key_enter_sym) {
            inputConnection.sendKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER));
            return;
        } else if (id == R.id.key_space || id == R.id.key_space_num || id == R.id.key_space_sym) {
            inputConnection.commitText(" ", 1);
            return;
        } else if (id == R.id.key_shift) {
            isCapsLockOn = !isCapsLockOn;
            updateKeyboardCase();
            return;
        } else if (id == R.id.key_numbers) {
            switchKeyboardLayout(KEYBOARD_NUMBERS);
            return;
        } else if (id == R.id.key_symbols) {
            switchKeyboardLayout(KEYBOARD_SYMBOLS);
            return;
        } else if (id == R.id.key_abc || id == R.id.key_abc_sym) {
            switchKeyboardLayout(KEYBOARD_LETTERS);
            return;
        } else if (id == R.id.key_123) {
            switchKeyboardLayout(KEYBOARD_NUMBERS);
            return;
        } else if (id == R.id.key_template) {
            insertActiveTemplate(inputConnection);
            return;
        }

        // Handle regular keys
        Button button = (Button) view;
        String text = button.getText().toString();

        // Apply case based on caps lock state (only for letter keys)
        if (currentKeyboardLayout == KEYBOARD_LETTERS && !isCapsLockOn) {
            text = text.toLowerCase();
        }

        inputConnection.commitText(text, 1);
    }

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
        updateKeyCase(lettersView, R.id.key_q, "Q");
        updateKeyCase(lettersView, R.id.key_w, "W");
        updateKeyCase(lettersView, R.id.key_e, "E");
        updateKeyCase(lettersView, R.id.key_r, "R");
        updateKeyCase(lettersView, R.id.key_t, "T");
        updateKeyCase(lettersView, R.id.key_y, "Y");
        updateKeyCase(lettersView, R.id.key_u, "U");
        updateKeyCase(lettersView, R.id.key_i, "I");
        updateKeyCase(lettersView, R.id.key_o, "O");
        updateKeyCase(lettersView, R.id.key_p, "P");
        updateKeyCase(lettersView, R.id.key_a, "A");
        updateKeyCase(lettersView, R.id.key_s, "S");
        updateKeyCase(lettersView, R.id.key_d, "D");
        updateKeyCase(lettersView, R.id.key_f, "F");
        updateKeyCase(lettersView, R.id.key_g, "G");
        updateKeyCase(lettersView, R.id.key_h, "H");
        updateKeyCase(lettersView, R.id.key_j, "J");
        updateKeyCase(lettersView, R.id.key_k, "K");
        updateKeyCase(lettersView, R.id.key_l, "L");
        updateKeyCase(lettersView, R.id.key_z, "Z");
        updateKeyCase(lettersView, R.id.key_x, "X");
        updateKeyCase(lettersView, R.id.key_c, "C");
        updateKeyCase(lettersView, R.id.key_v, "V");
        updateKeyCase(lettersView, R.id.key_b, "B");
        updateKeyCase(lettersView, R.id.key_n, "N");
        updateKeyCase(lettersView, R.id.key_m, "M");
    }

    private void updateKeyCase(View parentView, int keyId, String upperCaseText) {
        Button button = parentView.findViewById(keyId);
        if (button != null) {
            button.setText(isCapsLockOn ? upperCaseText : upperCaseText.toLowerCase());
        }
    }

    private void loadSettings() {
        SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
        String settingsJson = prefs.getString("keyboardSettings", null);

        if (settingsJson != null) {
            try {
                JSONObject json = new JSONObject(settingsJson);
                autoCorrect = json.optBoolean("autoCorrect", true);
                quickPredictionInsert = json.optBoolean("quickPredictionInsert", true);
                showNumberRow = json.optBoolean("showNumberRow", false);
                accentedCharacters = json.optBoolean("accentedCharacters", true);
                longPressAccents = json.optBoolean("longPressAccents", false);
            } catch (JSONException e) {
                e.printStackTrace();
            }
        }
    }

    private void updateKeyboardLayout() {
        // For the number row, we'll check if the view exists in the layout
        // Instead of looking for a specific ID that might not exist
        try {
            // This is a safer approach than directly accessing a specific ID
            // You would need to implement this based on your actual layout structure
            if (lettersView != null) {
                ViewGroup parent = (ViewGroup) lettersView;
                // Find the number row by its position or tag
                // This is just a placeholder - implement according to your layout
                View numberRowContainer = parent.getChildAt(0); // Assuming first row is number row
                if (numberRowContainer != null) {
                    numberRowContainer.setVisibility(showNumberRow ? View.VISIBLE : View.GONE);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Apply other settings as needed
        // This will depend on your specific keyboard implementation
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
