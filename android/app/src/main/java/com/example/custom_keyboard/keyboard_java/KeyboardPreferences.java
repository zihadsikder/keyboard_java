//package com.example.custom_keyboard.keyboard_java;
//
//import android.content.Context;
//import android.content.SharedPreferences;
//import android.graphics.Bitmap;
//import android.graphics.BitmapFactory;
//import android.graphics.Canvas;
//import android.graphics.Color;
//import android.graphics.Matrix;
//import android.graphics.Paint;
//import android.graphics.Rect;
//import android.graphics.drawable.BitmapDrawable;
//import android.graphics.drawable.Drawable;
//import android.util.Base64;
//import android.util.DisplayMetrics;
//import android.util.Log;
//import android.view.WindowManager;
//import java.io.ByteArrayOutputStream;
//
//public class KeyboardPreferences {
//    private static final String TAG = "KeyboardPreferences";
//    private static final String PREFS_NAME = "KeyboardPrefs";
//    private static final String KEY_BACKGROUND_COLOR = "backgroundColor";
//    private static final String KEY_KEY_COLOR = "keyColor";
//    private static final String KEY_TEXT_COLOR = "textColor";
//    private static final String KEY_SPECIAL_KEY_COLOR = "specialKeyColor";
//    private static final String KEY_SPECIAL_KEY_TEXT_COLOR = "specialKeyTextColor";
//    private static final String KEY_BACKGROUND_IMAGE = "backgroundImage";
//    private static final String KEY_USE_BACKGROUND_IMAGE = "useBackgroundImage";
//    private static final String KEY_ACTIVE_THEME = "activeTheme";
//
//    // Default colors
//    private static final int DEFAULT_BACKGROUND_COLOR = Color.parseColor("#EEEEEE");
//    private static final int DEFAULT_KEY_COLOR = Color.parseColor("#FFFFFF");
//    private static final int DEFAULT_TEXT_COLOR = Color.parseColor("#000000");
//    private static final int DEFAULT_SPECIAL_KEY_COLOR = Color.parseColor("#DDDDDD");
//    private static final int DEFAULT_SPECIAL_KEY_TEXT_COLOR = Color.parseColor("#000000");
//
//    // Keyboard height ratio (percentage of screen height)
//    private static final float KEYBOARD_HEIGHT_RATIO = 0.25f; // 25% of screen height
//
//    private final SharedPreferences preferences;
//    private final Context context;
//
//    public KeyboardPreferences(CustomKeyboardService context) {
//        this.context = context;
//        preferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
//        Log.d(TAG, "KeyboardPreferences: Initialized with context: " + context);
//    }
//
//    public void saveTheme(String themeName, int backgroundColor, int keyColor, int textColor,
//                          int specialKeyColor, int specialKeyTextColor) {
//        Log.d(TAG, "saveTheme: Saving theme: " + themeName);
//
//        // Save theme colors to theme-specific keys
//        String themePrefix = "theme_" + themeName + "_";
//        SharedPreferences.Editor editor = preferences.edit();
//        editor.putInt(themePrefix + KEY_BACKGROUND_COLOR, backgroundColor);
//        editor.putInt(themePrefix + KEY_KEY_COLOR, keyColor);
//        editor.putInt(themePrefix + KEY_TEXT_COLOR, textColor);
//        editor.putInt(themePrefix + KEY_SPECIAL_KEY_COLOR, specialKeyColor);
//        editor.putInt(themePrefix + KEY_SPECIAL_KEY_TEXT_COLOR, specialKeyTextColor);
//
//        // Also save as active theme
//        editor.putString(KEY_ACTIVE_THEME, themeName);
//
//        // Save active colors for immediate use
//        editor.putInt(KEY_BACKGROUND_COLOR, backgroundColor);
//        editor.putInt(KEY_KEY_COLOR, keyColor);
//        editor.putInt(KEY_TEXT_COLOR, textColor);
//        editor.putInt(KEY_SPECIAL_KEY_COLOR, specialKeyColor);
//        editor.putInt(KEY_SPECIAL_KEY_TEXT_COLOR, specialKeyTextColor);
//
//        editor.apply();
//
//        Log.d(TAG, "saveTheme: Theme saved successfully: " + themeName);
//    }
//
//    public void saveBackgroundImage(Bitmap bitmap) {
//        if (bitmap == null) {
//            setUseBackgroundImage(false);
//            return;
//        }
//
//        // Get screen dimensions
//        WindowManager windowManager = (WindowManager) context.getSystemService(Context.WINDOW_SERVICE);
//        DisplayMetrics metrics = new DisplayMetrics();
//        windowManager.getDefaultDisplay().getMetrics(metrics);
//        int screenWidth = metrics.widthPixels;
//
//        // Calculate keyboard height (approximately 25% of screen height)
//        int keyboardHeight = (int)(metrics.heightPixels * KEYBOARD_HEIGHT_RATIO);
//
//        Log.d(TAG, "saveBackgroundImage: Screen dimensions: " + screenWidth + "x" + metrics.heightPixels);
//        Log.d(TAG, "saveBackgroundImage: Keyboard dimensions: " + screenWidth + "x" + keyboardHeight);
//
//        // Crop and scale the bitmap to fit the keyboard dimensions exactly
//        Bitmap processedBitmap = cropAndScaleBitmapToKeyboard(bitmap, screenWidth, keyboardHeight);
//
//        // Compress and save the processed bitmap
//        ByteArrayOutputStream baos = new ByteArrayOutputStream();
//        processedBitmap.compress(Bitmap.CompressFormat.JPEG, 85, baos);
//        String encodedImage = Base64.encodeToString(baos.toByteArray(), Base64.DEFAULT);
//
//        SharedPreferences.Editor editor = preferences.edit();
//        editor.putString(KEY_BACKGROUND_IMAGE, encodedImage);
//        editor.apply();
//
//        setUseBackgroundImage(true);
//
//        // Clean up
//        if (processedBitmap != bitmap) {
//            processedBitmap.recycle();
//        }
//
//        Log.d(TAG, "saveBackgroundImage: Background image saved");
//    }
//
//    private Bitmap cropAndScaleBitmapToKeyboard(Bitmap originalBitmap, int targetWidth, int targetHeight) {
//        Log.d(TAG, "cropAndScaleBitmapToKeyboard: Original bitmap size: " +
//                originalBitmap.getWidth() + "x" + originalBitmap.getHeight());
//        Log.d(TAG, "cropAndScaleBitmapToKeyboard: Target size: " + targetWidth + "x" + targetHeight);
//
//        // Create a new bitmap with the exact keyboard dimensions
//        Bitmap result = Bitmap.createBitmap(targetWidth, targetHeight, Bitmap.Config.ARGB_8888);
//        Canvas canvas = new Canvas(result);
//
//        // Calculate scaling factors
//        float scaleWidth = (float) targetWidth / originalBitmap.getWidth();
//        float scaleHeight = (float) targetHeight / originalBitmap.getHeight();
//
//        // Use the larger scale to ensure the image covers the entire keyboard area
//        // This will crop parts of the image that don't fit
//        float scale = Math.max(scaleWidth, scaleHeight);
//
//        // Calculate new dimensions after scaling
//        int scaledWidth = (int) (originalBitmap.getWidth() * scale);
//        int scaledHeight = (int) (originalBitmap.getHeight() * scale);
//
//        // Create a matrix for the scaling operation
//        Matrix matrix = new Matrix();
//        matrix.postScale(scale, scale);
//
//        // Create a scaled bitmap
//        Bitmap scaledBitmap = Bitmap.createBitmap(
//                originalBitmap,
//                0, 0,
//                originalBitmap.getWidth(),
//                originalBitmap.getHeight(),
//                matrix,
//                true
//        );
//
//        // Calculate position to center the image (this will determine which parts get cropped)
//        int left = (scaledWidth - targetWidth) / 2;
//        int top = 0; // Start from the top of the image, not the center
//
//        // Ensure we don't go out of bounds
//        left = Math.max(0, Math.min(left, scaledWidth - targetWidth));
//        top = Math.max(0, Math.min(top, scaledHeight - targetHeight));
//
//        // Create a source rectangle for the region we want to draw
//        Rect srcRect = new Rect(
//                left,
//                top,
//                left + targetWidth,
//                top + targetHeight
//        );
//
//        // Create a destination rectangle for where to draw on the canvas
//        Rect dstRect = new Rect(0, 0, targetWidth, targetHeight);
//
//        // Draw the cropped portion of the scaled bitmap onto the result canvas
//        canvas.drawBitmap(scaledBitmap, srcRect, dstRect, null);
//
//        // Clean up the scaled bitmap if it's different from the original
//        if (scaledBitmap != originalBitmap) {
//            scaledBitmap.recycle();
//        }
//
//        Log.d(TAG, "cropAndScaleBitmapToKeyboard: Final result size: " + result.getWidth() + "x" + result.getHeight());
//
//        return result;
//    }
//
//    public void setUseBackgroundImage(boolean useBackgroundImage) {
//        SharedPreferences.Editor editor = preferences.edit();
//        editor.putBoolean(KEY_USE_BACKGROUND_IMAGE, useBackgroundImage);
//        editor.apply();
//
//        Log.d(TAG, "setUseBackgroundImage: Set to: " + useBackgroundImage);
//    }
//
//    public boolean hasBackgroundImage() {
//        return preferences.getBoolean(KEY_USE_BACKGROUND_IMAGE, false) &&
//                preferences.contains(KEY_BACKGROUND_IMAGE);
//    }
//
//    public void setActiveTheme(String themeName) {
//        Log.d(TAG, "setActiveTheme: Setting active theme: " + themeName);
//
//        // Check if theme exists
//        String themePrefix = "theme_" + themeName + "_";
//        if (!preferences.contains(themePrefix + KEY_BACKGROUND_COLOR)) {
//            Log.e(TAG, "setActiveTheme: Theme does not exist: " + themeName);
//            return;
//        }
//
//        // Load theme colors
//        int backgroundColor = preferences.getInt(themePrefix + KEY_BACKGROUND_COLOR, DEFAULT_BACKGROUND_COLOR);
//        int keyColor = preferences.getInt(themePrefix + KEY_KEY_COLOR, DEFAULT_KEY_COLOR);
//        int textColor = preferences.getInt(themePrefix + KEY_TEXT_COLOR, DEFAULT_TEXT_COLOR);
//        int specialKeyColor = preferences.getInt(themePrefix + KEY_SPECIAL_KEY_COLOR, DEFAULT_SPECIAL_KEY_COLOR);
//        int specialKeyTextColor = preferences.getInt(themePrefix + KEY_SPECIAL_KEY_TEXT_COLOR, DEFAULT_SPECIAL_KEY_TEXT_COLOR);
//
//        // Save as active theme
//        SharedPreferences.Editor editor = preferences.edit();
//        editor.putString(KEY_ACTIVE_THEME, themeName);
//
//        // Save active colors for immediate use
//        editor.putInt(KEY_BACKGROUND_COLOR, backgroundColor);
//        editor.putInt(KEY_KEY_COLOR, keyColor);
//        editor.putInt(KEY_TEXT_COLOR, textColor);
//        editor.putInt(KEY_SPECIAL_KEY_COLOR, specialKeyColor);
//        editor.putInt(KEY_SPECIAL_KEY_TEXT_COLOR, specialKeyTextColor);
//
//        editor.apply();
//
//        Log.d(TAG, "setActiveTheme: Active theme set to: " + themeName);
//    }
//
//    public String getActiveTheme() {
//        return preferences.getString(KEY_ACTIVE_THEME, "Default");
//    }
//
//    public Drawable getBackgroundImage() {
//        if (!hasBackgroundImage()) {
//            return null;
//        }
//
//        String encodedImage = preferences.getString(KEY_BACKGROUND_IMAGE, null);
//        if (encodedImage == null) {
//            return null;
//        }
//
//        try {
//            byte[] decodedString = Base64.decode(encodedImage, Base64.DEFAULT);
//            Bitmap bitmap = BitmapFactory.decodeByteArray(decodedString, 0, decodedString.length);
//            if (bitmap == null) {
//                Log.e(TAG, "getBackgroundImage: Failed to decode bitmap");
//                return null;
//            }
//
//            Log.d(TAG, "getBackgroundImage: Decoded bitmap size: " + bitmap.getWidth() + "x" + bitmap.getHeight());
//            return new BitmapDrawable(context.getResources(), bitmap);
//        } catch (Exception e) {
//            Log.e(TAG, "getBackgroundImage: Error getting background image", e);
//            return null;
//        }
//    }
//
//    public int getBackgroundColor() {
//        int color = preferences.getInt(KEY_BACKGROUND_COLOR, DEFAULT_BACKGROUND_COLOR);
//        Log.d(TAG, "getBackgroundColor: " + String.format("#%06X", (0xFFFFFF & color)));
//        return color;
//    }
//
//    public int getKeyColor() {
//        int color = preferences.getInt(KEY_KEY_COLOR, DEFAULT_KEY_COLOR);
//        Log.d(TAG, "getKeyColor: " + String.format("#%06X", (0xFFFFFF & color)));
//        return color;
//    }
//
//    public int getTextColor() {
//        int color = preferences.getInt(KEY_TEXT_COLOR, DEFAULT_TEXT_COLOR);
//        Log.d(TAG, "getTextColor: " + String.format("#%06X", (0xFFFFFF & color)));
//        return color;
//    }
//
//    public int getSpecialKeyColor() {
//        int color = preferences.getInt(KEY_SPECIAL_KEY_COLOR, DEFAULT_SPECIAL_KEY_COLOR);
//        Log.d(TAG, "getSpecialKeyColor: " + String.format("#%06X", (0xFFFFFF & color)));
//        return color;
//    }
//
//    public int getSpecialKeyTextColor() {
//        int color = preferences.getInt(KEY_SPECIAL_KEY_TEXT_COLOR, DEFAULT_SPECIAL_KEY_TEXT_COLOR);
//        Log.d(TAG, "getSpecialKeyTextColor: " + String.format("#%06X", (0xFFFFFF & color)));
//        return color;
//    }
//}
package com.example.custom_keyboard.keyboard_java;

import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.util.Base64;
import android.util.DisplayMetrics;
import android.util.Log;
import android.view.WindowManager;
import java.io.ByteArrayOutputStream;

public class KeyboardPreferences {
    private static final String TAG = "KeyboardPreferences";
    private static final String PREFS_NAME = "KeyboardPrefs";
    private static final String KEY_BACKGROUND_COLOR = "backgroundColor";
    private static final String KEY_KEY_COLOR = "keyColor";
    private static final String KEY_TEXT_COLOR = "textColor";
    private static final String KEY_SPECIAL_KEY_COLOR = "specialKeyColor";
    private static final String KEY_SPECIAL_KEY_TEXT_COLOR = "specialKeyTextColor";
    private static final String KEY_BACKGROUND_IMAGE = "backgroundImage";
    private static final String KEY_USE_BACKGROUND_IMAGE = "useBackgroundImage";
    private static final String KEY_ACTIVE_THEME = "activeTheme";

    // Default colors
    private static final int DEFAULT_BACKGROUND_COLOR = Color.parseColor("#EEEEEE");
    private static final int DEFAULT_KEY_COLOR = Color.parseColor("#FFFFFF");
    private static final int DEFAULT_TEXT_COLOR = Color.parseColor("#000000");
    private static final int DEFAULT_SPECIAL_KEY_COLOR = Color.parseColor("#DDDDDD");
    private static final int DEFAULT_SPECIAL_KEY_TEXT_COLOR = Color.parseColor("#000000");

    // Keyboard height ratio (percentage of screen height)
    private static final float KEYBOARD_HEIGHT_RATIO = 0.25f; // 25% of screen height

    private final SharedPreferences preferences;
    private final Context context;

    public KeyboardPreferences(Context context) {
        this.context = context;
        preferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
        Log.d(TAG, "KeyboardPreferences: Initialized with context: " + context);
    }

    public void saveTheme(String themeName, int backgroundColor, int keyColor, int textColor,
                          int specialKeyColor, int specialKeyTextColor) {
        Log.d(TAG, "saveTheme: Saving theme: " + themeName);

        // Save theme colors to theme-specific keys
        String themePrefix = "theme_" + themeName + "_";
        SharedPreferences.Editor editor = preferences.edit();
        editor.putInt(themePrefix + KEY_BACKGROUND_COLOR, backgroundColor);
        editor.putInt(themePrefix + KEY_KEY_COLOR, keyColor);
        editor.putInt(themePrefix + KEY_TEXT_COLOR, textColor);
        editor.putInt(themePrefix + KEY_SPECIAL_KEY_COLOR, specialKeyColor);
        editor.putInt(themePrefix + KEY_SPECIAL_KEY_TEXT_COLOR, specialKeyTextColor);

        // Also save as active theme
        editor.putString(KEY_ACTIVE_THEME, themeName);

        // Save active colors for immediate use
        editor.putInt(KEY_BACKGROUND_COLOR, backgroundColor);
        editor.putInt(KEY_KEY_COLOR, keyColor);
        editor.putInt(KEY_TEXT_COLOR, textColor);
        editor.putInt(KEY_SPECIAL_KEY_COLOR, specialKeyColor);
        editor.putInt(KEY_SPECIAL_KEY_TEXT_COLOR, specialKeyTextColor);

        editor.apply();

        Log.d(TAG, "saveTheme: Theme saved successfully: " + themeName);
    }

    public void saveBackgroundImage(Bitmap bitmap) {
        if (bitmap == null) {
            setUseBackgroundImage(false);
            return;
        }

        // Get screen dimensions
        WindowManager windowManager = (WindowManager) context.getSystemService(Context.WINDOW_SERVICE);
        DisplayMetrics metrics = new DisplayMetrics();
        windowManager.getDefaultDisplay().getMetrics(metrics);
        int screenWidth = metrics.widthPixels;

        // Calculate keyboard height (approximately 25% of screen height)
        int keyboardHeight = (int)(metrics.heightPixels * KEYBOARD_HEIGHT_RATIO);

        Log.d(TAG, "saveBackgroundImage: Screen dimensions: " + screenWidth + "x" + metrics.heightPixels);
        Log.d(TAG, "saveBackgroundImage: Keyboard dimensions: " + screenWidth + "x" + keyboardHeight);

        // Crop and scale the bitmap to fit the keyboard dimensions exactly
        Bitmap processedBitmap = cropAndScaleBitmapToKeyboard(bitmap, screenWidth, keyboardHeight);

        // Compress and save the processed bitmap
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        processedBitmap.compress(Bitmap.CompressFormat.JPEG, 85, baos);
        String encodedImage = Base64.encodeToString(baos.toByteArray(), Base64.DEFAULT);

        SharedPreferences.Editor editor = preferences.edit();
        editor.putString(KEY_BACKGROUND_IMAGE, encodedImage);
        editor.apply();

        setUseBackgroundImage(true);

        // Clean up
        if (processedBitmap != bitmap) {
            processedBitmap.recycle();
        }

        Log.d(TAG, "saveBackgroundImage: Background image saved");
    }

    private Bitmap cropAndScaleBitmapToKeyboard(Bitmap originalBitmap, int targetWidth, int targetHeight) {
        Log.d(TAG, "cropAndScaleBitmapToKeyboard: Original bitmap size: " +
                originalBitmap.getWidth() + "x" + originalBitmap.getHeight());
        Log.d(TAG, "cropAndScaleBitmapToKeyboard: Target size: " + targetWidth + "x" + targetHeight);

        // Create a new bitmap with the exact keyboard dimensions
        Bitmap result = Bitmap.createBitmap(targetWidth, targetHeight, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(result);

        // Calculate scaling factors
        float scaleWidth = (float) targetWidth / originalBitmap.getWidth();
        float scaleHeight = (float) targetHeight / originalBitmap.getHeight();

        // Use the larger scale to ensure the image covers the entire keyboard area
        // This will crop parts of the image that don't fit
        float scale = Math.max(scaleWidth, scaleHeight);

        // Calculate new dimensions after scaling
        int scaledWidth = (int) (originalBitmap.getWidth() * scale);
        int scaledHeight = (int) (originalBitmap.getHeight() * scale);

        // Create a matrix for the scaling operation
        Matrix matrix = new Matrix();
        matrix.postScale(scale, scale);

        // Create a scaled bitmap
        Bitmap scaledBitmap = Bitmap.createBitmap(
                originalBitmap,
                0, 0,
                originalBitmap.getWidth(),
                originalBitmap.getHeight(),
                matrix,
                true
        );

        // Calculate position to center the image (this will determine which parts get cropped)
        int left = (scaledWidth - targetWidth) / 2;
        int top = 0; // Start from the top of the image, not the center

        // Ensure we don't go out of bounds
        left = Math.max(0, Math.min(left, scaledWidth - targetWidth));
        top = Math.max(0, Math.min(top, scaledHeight - targetHeight));

        // Create a source rectangle for the region we want to draw
        Rect srcRect = new Rect(
                left,
                top,
                left + targetWidth,
                top + targetHeight
        );

        // Create a destination rectangle for where to draw on the canvas
        Rect dstRect = new Rect(0, 0, targetWidth, targetHeight);

        // Draw the cropped portion of the scaled bitmap onto the result canvas
        canvas.drawBitmap(scaledBitmap, srcRect, dstRect, null);

        // Clean up the scaled bitmap if it's different from the original
        if (scaledBitmap != originalBitmap) {
            scaledBitmap.recycle();
        }

        Log.d(TAG, "cropAndScaleBitmapToKeyboard: Final result size: " + result.getWidth() + "x" + result.getHeight());

        return result;
    }

    public void setUseBackgroundImage(boolean useBackgroundImage) {
        SharedPreferences.Editor editor = preferences.edit();
        editor.putBoolean(KEY_USE_BACKGROUND_IMAGE, useBackgroundImage);
        editor.apply();

        Log.d(TAG, "setUseBackgroundImage: Set to: " + useBackgroundImage);
    }

    public boolean hasBackgroundImage() {
        return preferences.getBoolean(KEY_USE_BACKGROUND_IMAGE, false) &&
                preferences.contains(KEY_BACKGROUND_IMAGE);
    }

    public void setActiveTheme(String themeName) {
        Log.d(TAG, "setActiveTheme: Setting active theme: " + themeName);

        // Check if theme exists
        String themePrefix = "theme_" + themeName + "_";
        if (!preferences.contains(themePrefix + KEY_BACKGROUND_COLOR)) {
            Log.e(TAG, "setActiveTheme: Theme does not exist: " + themeName);
            return;
        }

        // Load theme colors
        int backgroundColor = preferences.getInt(themePrefix + KEY_BACKGROUND_COLOR, DEFAULT_BACKGROUND_COLOR);
        int keyColor = preferences.getInt(themePrefix + KEY_KEY_COLOR, DEFAULT_KEY_COLOR);
        int textColor = preferences.getInt(themePrefix + KEY_TEXT_COLOR, DEFAULT_TEXT_COLOR);
        int specialKeyColor = preferences.getInt(themePrefix + KEY_SPECIAL_KEY_COLOR, DEFAULT_SPECIAL_KEY_COLOR);
        int specialKeyTextColor = preferences.getInt(themePrefix + KEY_SPECIAL_KEY_TEXT_COLOR, DEFAULT_SPECIAL_KEY_TEXT_COLOR);

        // Save as active theme
        SharedPreferences.Editor editor = preferences.edit();
        editor.putString(KEY_ACTIVE_THEME, themeName);

        // Save active colors for immediate use
        editor.putInt(KEY_BACKGROUND_COLOR, backgroundColor);
        editor.putInt(KEY_KEY_COLOR, keyColor);
        editor.putInt(KEY_TEXT_COLOR, textColor);
        editor.putInt(KEY_SPECIAL_KEY_COLOR, specialKeyColor);
        editor.putInt(KEY_SPECIAL_KEY_TEXT_COLOR, specialKeyTextColor);

        editor.apply();

        Log.d(TAG, "setActiveTheme: Active theme set to: " + themeName);
    }

    public String getActiveTheme() {
        return preferences.getString(KEY_ACTIVE_THEME, "Default");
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
            if (bitmap == null) {
                Log.e(TAG, "getBackgroundImage: Failed to decode bitmap");
                return null;
            }

            Log.d(TAG, "getBackgroundImage: Decoded bitmap size: " + bitmap.getWidth() + "x" + bitmap.getHeight());
            return new BitmapDrawable(context.getResources(), bitmap);
        } catch (Exception e) {
            Log.e(TAG, "getBackgroundImage: Error getting background image", e);
            return null;
        }
    }

    public int getBackgroundColor() {
        int color = preferences.getInt(KEY_BACKGROUND_COLOR, DEFAULT_BACKGROUND_COLOR);
        Log.d(TAG, "getBackgroundColor: " + String.format("#%06X", (0xFFFFFF & color)));
        return color;
    }

    public int getKeyColor() {
        int color = preferences.getInt(KEY_KEY_COLOR, DEFAULT_KEY_COLOR);
        Log.d(TAG, "getKeyColor: " + String.format("#%06X", (0xFFFFFF & color)));
        return color;
    }

    public int getTextColor() {
        int color = preferences.getInt(KEY_TEXT_COLOR, DEFAULT_TEXT_COLOR);
        Log.d(TAG, "getTextColor: " + String.format("#%06X", (0xFFFFFF & color)));
        return color;
    }

    public int getSpecialKeyColor() {
        int color = preferences.getInt(KEY_SPECIAL_KEY_COLOR, DEFAULT_SPECIAL_KEY_COLOR);
        Log.d(TAG, "getSpecialKeyColor: " + String.format("#%06X", (0xFFFFFF & color)));
        return color;
    }

    public int getSpecialKeyTextColor() {
        int color = preferences.getInt(KEY_SPECIAL_KEY_TEXT_COLOR, DEFAULT_SPECIAL_KEY_TEXT_COLOR);
        Log.d(TAG, "getSpecialKeyTextColor: " + String.format("#%06X", (0xFFFFFF & color)));
        return color;
    }
}