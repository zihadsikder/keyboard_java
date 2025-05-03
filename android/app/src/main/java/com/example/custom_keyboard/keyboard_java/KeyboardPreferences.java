package com.example.custom_keyboard.keyboard_java;

import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.util.Base64;

import java.io.ByteArrayOutputStream;

public class KeyboardPreferences {
    private static final String PREFS_NAME = "KeyboardPrefs";
    private static final String KEY_BACKGROUND_COLOR = "backgroundColor";
    private static final String KEY_KEY_COLOR = "keyColor";
    private static final String KEY_TEXT_COLOR = "textColor";
    private static final String KEY_SPECIAL_KEY_COLOR = "specialKeyColor";
    private static final String KEY_SPECIAL_KEY_TEXT_COLOR = "specialKeyTextColor";
    private static final String KEY_BACKGROUND_IMAGE = "backgroundImage";
    private static final String KEY_USE_BACKGROUND_IMAGE = "useBackgroundImage";

    // Default colors
    private static final int DEFAULT_BACKGROUND_COLOR = Color.parseColor("#EEEEEE");
    private static final int DEFAULT_KEY_COLOR = Color.parseColor("#FFFFFF");
    private static final int DEFAULT_TEXT_COLOR = Color.parseColor("#000000");
    private static final int DEFAULT_SPECIAL_KEY_COLOR = Color.parseColor("#DDDDDD");
    private static final int DEFAULT_SPECIAL_KEY_TEXT_COLOR = Color.parseColor("#000000");

    private final SharedPreferences preferences;
    private final Context context;

    public KeyboardPreferences(CustomKeyboardService context) {
        this.context = context;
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

    public void saveBackgroundImage(Bitmap bitmap) {
        if (bitmap == null) {
            setUseBackgroundImage(false);
            return;
        }

        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        bitmap.compress(Bitmap.CompressFormat.JPEG, 70, baos);
        String encodedImage = Base64.encodeToString(baos.toByteArray(), Base64.DEFAULT);

        SharedPreferences.Editor editor = preferences.edit();
        editor.putString(KEY_BACKGROUND_IMAGE, encodedImage);
        editor.apply();

        setUseBackgroundImage(true);
    }

    public void setUseBackgroundImage(boolean useBackgroundImage) {
        SharedPreferences.Editor editor = preferences.edit();
        editor.putBoolean(KEY_USE_BACKGROUND_IMAGE, useBackgroundImage);
        editor.apply();
    }

    public boolean hasBackgroundImage() {
        return preferences.getBoolean(KEY_USE_BACKGROUND_IMAGE, false) &&
                preferences.contains(KEY_BACKGROUND_IMAGE);
    }

    public Drawable getBackgroundImage() {
        if (!hasBackgroundImage()) {
            return null;
        }

        String encodedImage = preferences.getString(KEY_BACKGROUND_IMAGE, null);
        if (encodedImage == null) {
            return null;
        }

        try {
            byte[] decodedString = Base64.decode(encodedImage, Base64.DEFAULT);
            Bitmap bitmap = BitmapFactory.decodeByteArray(decodedString, 0, decodedString.length);
            return new BitmapDrawable(context.getResources(), bitmap);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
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
