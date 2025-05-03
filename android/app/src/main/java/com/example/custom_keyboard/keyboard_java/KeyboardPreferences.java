package com.example.custom_keyboard.keyboard_java;

import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Color;

public class KeyboardPreferences {
    private static final String PREFS_NAME = "KeyboardPrefs";
    private static final String KEY_BACKGROUND_COLOR = "backgroundColor";
    private static final String KEY_KEY_COLOR = "keyColor";
    private static final String KEY_TEXT_COLOR = "textColor";
    private static final String KEY_SPECIAL_KEY_COLOR = "specialKeyColor";
    private static final String KEY_SPECIAL_KEY_TEXT_COLOR = "specialKeyTextColor";

    // Default colors
    private static final int DEFAULT_BACKGROUND_COLOR = Color.parseColor("#EEEEEE");
    private static final int DEFAULT_KEY_COLOR = Color.parseColor("#FFFFFF");
    private static final int DEFAULT_TEXT_COLOR = Color.parseColor("#000000");
    private static final int DEFAULT_SPECIAL_KEY_COLOR = Color.parseColor("#DDDDDD");
    private static final int DEFAULT_SPECIAL_KEY_TEXT_COLOR = Color.parseColor("#000000");

    private final SharedPreferences preferences;

    public KeyboardPreferences(Context context) {
        preferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
    }

    public void saveTheme(int backgroundColor, int keyColor, int textColor,
                          int specialKeyColor, int specialKeyTextColor) {
        SharedPreferences.Editor editor = preferences.edit();
        editor.putInt(KEY_BACKGROUND_COLOR, backgroundColor);
        editor.putInt(KEY_KEY_COLOR, keyColor);
        editor.putInt(KEY_TEXT_COLOR, textColor);
        editor.putInt(KEY_SPECIAL_KEY_COLOR, specialKeyColor);
        editor.putInt(KEY_SPECIAL_KEY_TEXT_COLOR, specialKeyTextColor);
        editor.apply();
    }

    public int getBackgroundColor() {
        return preferences.getInt(KEY_BACKGROUND_COLOR, DEFAULT_BACKGROUND_COLOR);
    }

    public int getKeyColor() {
        return preferences.getInt(KEY_KEY_COLOR, DEFAULT_KEY_COLOR);
    }

    public int getTextColor() {
        return preferences.getInt(KEY_TEXT_COLOR, DEFAULT_TEXT_COLOR);
    }

    public int getSpecialKeyColor() {
        return preferences.getInt(KEY_SPECIAL_KEY_COLOR, DEFAULT_SPECIAL_KEY_COLOR);
    }

    public int getSpecialKeyTextColor() {
        return preferences.getInt(KEY_SPECIAL_KEY_TEXT_COLOR, DEFAULT_SPECIAL_KEY_TEXT_COLOR);
    }
}
