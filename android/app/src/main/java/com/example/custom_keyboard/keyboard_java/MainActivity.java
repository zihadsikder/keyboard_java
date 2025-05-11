package com.example.custom_keyboard.keyboard_java;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.util.Base64;
import android.util.Log;
import android.view.inputmethod.InputMethodInfo;
import android.view.inputmethod.InputMethodManager;
import android.widget.Toast;

import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.annotation.NonNull;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.Result;

public class MainActivity extends FlutterActivity {
    private static final String TAG = "MainActivity";
    private static final String CHANNEL = "com.example.custom_keyboard/keyboard";
    private static final String EVENT_CHANNEL = "com.example.custom_keyboard/keyboard_events";
    private static final String KEYBOARD_SERVICE_CLASS = "com.example.custom_keyboard.keyboard_java.CustomKeyboardService";
    private static final String PREFS_NAME = "KeyboardPrefs";
    private static final String THEME_PREFS = "ThemePrefs";
    private static final String TEMPLATE_PREFS = "TemplatePrefs";
    private static final String ACTIVE_THEME_KEY = "activeTheme";
    private static final String ACTIVE_TEMPLATE_KEY = "activeTemplate";
    private static final String SETTINGS_KEY = "keyboardSettings";
    private KeyboardPreferences keyboardPreferences;
    private EventChannel.EventSink keyboardEventSink;
    private ActivityResultLauncher<Intent> imagePickerLauncher;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        // Initialize keyboard preferences
        keyboardPreferences = new KeyboardPreferences(this);

        // Request SYSTEM_ALERT_WINDOW permission if not granted
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
            Intent intent = new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:" + getPackageName()));
            startActivityForResult(intent, 1234);
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == 1234) {
            // Check if permission was granted
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
                // Permission was denied
                Toast.makeText(this, "Overlay permission is required for template dialog", Toast.LENGTH_LONG).show();
            }
        }
    }

    private void setKeyboardBackgroundImage(Object arguments) {
        if (arguments instanceof Map) {
            Map<String, Object> data = (Map<String, Object>) arguments;
            String base64Image = (String) data.get("imageData");

            if (base64Image != null && !base64Image.isEmpty()) {
                try {
                    byte[] decodedString = Base64.decode(base64Image, Base64.DEFAULT);
                    Bitmap bitmap = BitmapFactory.decodeByteArray(decodedString, 0, decodedString.length);

                    // Create a KeyboardPreferences instance
                    KeyboardPreferences prefs = new KeyboardPreferences(this);
                    prefs.saveBackgroundImage(bitmap);

                    // Broadcast to the keyboard service that theme has changed
                    Intent intent = new Intent(CustomKeyboardService.ACTION_THEME_CHANGED);
                    sendBroadcast(intent);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private void clearKeyboardBackgroundImage() {
        KeyboardPreferences prefs = new KeyboardPreferences(this);
        prefs.setUseBackgroundImage(false);

        // Broadcast to the keyboard service that theme has changed
        Intent intent = new Intent(CustomKeyboardService.ACTION_THEME_CHANGED);
        sendBroadcast(intent);
    }

//    private void updateKeyboardSettings(Object arguments) {
//        if (arguments instanceof Map) {
//            Map<String, Object> settingsData = (Map<String, Object>) arguments;
//
//            try {
//                // Convert to JSON for storage
//                JSONObject settingsJson = new JSONObject();
//                settingsJson.put("autoCorrect", settingsData.get("autoCorrect"));
//                settingsJson.put("quickPredictionInsert", settingsData.get("quickPredictionInsert"));
//                settingsJson.put("showNumberRow", settingsData.get("showNumberRow"));
//                settingsJson.put("accentedCharacters", settingsData.get("accentedCharacters"));
//                settingsJson.put("longPressAccents", settingsData.get("longPressAccents"));
//
//                // Save to SharedPreferences
//                SharedPreferences prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
//                SharedPreferences.Editor editor = prefs.edit();
//                editor.putString(SETTINGS_KEY, settingsJson.toString());
//                editor.apply();
//
//                // Broadcast to the keyboard service that settings have changed
//                Intent intent = new Intent(CustomKeyboardService.ACTION_SETTINGS_CHANGED);
//                sendBroadcast(intent);
//            } catch (JSONException e) {
//                e.printStackTrace();
//            }
//        }
//    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        // Method channel for keyboard operations
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler(
                        (call, result) -> {
                            switch (call.method) {
                                case "openKeyboardSettings":
                                    openKeyboardSettings();
                                    result.success(null);
                                    break;
                                case "openOverlaySettings":
                                    openOverlaySettings();
                                    result.success(null);
                                    break;
                                case "saveTheme":
                                    saveTheme(call, result);
                                    break;
                                case "setActiveTheme":
                                    setActiveTheme(call, result);
                                    break;
                                case "getActiveTheme":
                                    getActiveTheme(result);
                                    break;
                                case "isKeyboardEnabled":
                                    result.success(isKeyboardEnabled());
                                    break;
                                case "forceKeyboardRefresh":
                                    forceKeyboardRefresh(result);
                                    break;
                                case "openInputMethodSettings":
                                    openInputMethodSettings();
                                    result.success(null);
                                    break;
                                case "updateKeyboardTheme":
                                    updateKeyboardTheme(call.arguments());
                                    result.success(null);
                                    break;
                                case "setKeyboardBackgroundImage":
                                    setKeyboardBackgroundImage(call.arguments());
                                    result.success(null);
                                    break;
                                case "clearKeyboardBackgroundImage":
                                    clearKeyboardBackgroundImage();
                                    result.success(null);
                                    break;
                                case "updateKeyboardTemplates":
                                    updateKeyboardTemplates(call.arguments(), result);
                                    break;
                                case "setActiveTemplate":
                                    setActiveTemplate(call, result);
                                    break;
                                case "getKeyboardStats":
                                    result.success(getKeyboardStats());
                                    break;
                                case "updateKeyboardSettings":
                                    updateKeyboardSettings(call, result);
                                    break;
                                case "sendTemplateBroadcast":
                                    sendTemplateBroadcast(call, result);
                                    break;
                                case "hasBackgroundImage":
                                    result.success(hasBackgroundImage());
                                    break;
                                default:
                                    result.notImplemented();
                                    break;
                            }
                        }
                );

        // Event channel for keyboard status events
        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), EVENT_CHANNEL)
                .setStreamHandler(
                        new EventChannel.StreamHandler() {
                            @Override
                            public void onListen(Object arguments, EventChannel.EventSink events) {
                                keyboardEventSink = events;
                            }

                            @Override
                            public void onCancel(Object arguments) {
                                keyboardEventSink = null;
                            }
                        }
                );
    }

    private void updateKeyboardSettings(MethodCall call, Result result) {
        try {
            Map<String, Object> settings = call.arguments();

            // Create a JSON object to store the settings
            JSONObject settingsJson = new JSONObject();

            // Add all boolean settings
            if (settings.containsKey("autoCorrect")) {
                settingsJson.put("autoCorrect", settings.get("autoCorrect"));
            }
            if (settings.containsKey("quickPredictionInsert")) {
                settingsJson.put("quickPredictionInsert", settings.get("quickPredictionInsert"));
            }
            if (settings.containsKey("showNumberRow")) {
                settingsJson.put("showNumberRow", settings.get("showNumberRow"));
            }
            if (settings.containsKey("accentedCharacters")) {
                settingsJson.put("accentedCharacters", settings.get("accentedCharacters"));
            }
            if (settings.containsKey("longPressAccents")) {
                settingsJson.put("longPressAccents", settings.get("longPressAccents"));
            }

            // Save to SharedPreferences
            SharedPreferences prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
            SharedPreferences.Editor editor = prefs.edit();
            editor.putString(SETTINGS_KEY, settingsJson.toString());
            editor.apply();

            // Broadcast to the keyboard service that settings have changed
            Intent intent = new Intent(CustomKeyboardService.ACTION_SETTINGS_CHANGED);
            sendBroadcast(intent);

            // Force keyboard refresh
            forceKeyboardReload();

            result.success(true);
        } catch (Exception e) {
            Log.e(TAG, "updateKeyboardSettings: Error updating settings", e);
            result.error("ERROR", e.getMessage(), null);
        }
    }

    private void forceKeyboardRefresh(Result result) {
        try {
            forceKeyboardReload();
            result.success(true);
        } catch (Exception e) {
            Log.e(TAG, "forceKeyboardRefresh: Error forcing keyboard refresh", e);
            result.error("ERROR", e.getMessage(), null);
        }
    }

    private void forceKeyboardReload() {
        // This method will force the keyboard service to reload its theme
        // by sending a broadcast intent
        try {
            // Send a broadcast to notify the keyboard service to refresh
            Intent intent = new Intent("com.example.custom_keyboard.REFRESH_THEME");
            sendBroadcast(intent);

            Log.d(TAG, "forceKeyboardReload: Keyboard reload triggered");
        } catch (Exception e) {
            Log.e(TAG, "forceKeyboardReload: Error forcing keyboard reload", e);
        }
    }

    private boolean isKeyboardEnabled() {
        InputMethodManager imm = (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
        for (InputMethodInfo method : imm.getEnabledInputMethodList()) {
            String id = method.getId();
            if (id.contains(getPackageName())) {
                return true;
            }
        }
        return false;
    }

    private void openKeyboardSettings() {
        Intent intent = new Intent(Settings.ACTION_INPUT_METHOD_SETTINGS);
        startActivity(intent);
    }

    private void openOverlaySettings() {
        Intent intent = new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:" + getPackageName()));
        startActivity(intent);
    }

    private void openInputMethodSettings() {
        Intent intent = new Intent(Settings.ACTION_INPUT_METHOD_SETTINGS);
        intent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        startActivity(intent);
    }

    private void updateKeyboardTheme(Object arguments) {
        if (arguments instanceof Map) {
            Map<String, Object> themeData = (Map<String, Object>) arguments;

            try {
                // Convert to JSON for storage
                JSONObject themeJson = new JSONObject();
                themeJson.put("id", themeData.get("id"));
                themeJson.put("name", themeData.get("name"));
                themeJson.put("backgroundColor", themeData.get("backgroundColor"));
                themeJson.put("keyColor", themeData.get("keyColor"));
                themeJson.put("textColor", themeData.get("textColor"));
                themeJson.put("specialKeyColor", themeData.get("specialKeyColor"));
                themeJson.put("specialKeyTextColor", themeData.get("specialKeyTextColor"));

                // Save to SharedPreferences
                SharedPreferences prefs = getSharedPreferences(THEME_PREFS, Context.MODE_PRIVATE);
                SharedPreferences.Editor editor = prefs.edit();
                editor.putString((String) themeData.get("id"), themeJson.toString());
                editor.putString(ACTIVE_THEME_KEY, (String) themeData.get("id"));
                editor.apply();

                // Broadcast to the keyboard service that theme has changed
                Intent intent = new Intent(CustomKeyboardService.ACTION_THEME_CHANGED);
                sendBroadcast(intent);
            } catch (JSONException e) {
                e.printStackTrace();
            }
        }
    }
    private void updateKeyboardTemplates(Object arguments, Result result) {
        if (arguments instanceof Map) {
            Map<String, Object> data = (Map<String, Object>) arguments;
            List<Map<String, Object>> templates = (List<Map<String, Object>>) data.get("templates");

            try {
                // Convert to JSON array for storage
                JSONArray templatesJson = new JSONArray();
                for (Map<String, Object> template : templates) {
                    JSONObject templateJson = new JSONObject();
                    templateJson.put("id", template.get("id"));
                    templateJson.put("name", template.get("name"));
                    templateJson.put("description", template.get("description"));
                    templateJson.put("created_at", template.get("created_at"));
                    templatesJson.put(templateJson);
                }

                // Save to SharedPreferences
                SharedPreferences prefs = getSharedPreferences(TEMPLATE_PREFS, Context.MODE_PRIVATE);
                SharedPreferences.Editor editor = prefs.edit();
                editor.putString("templates", templatesJson.toString());
                editor.apply();

                // Broadcast to the keyboard service that templates have changed
                Intent intent = new Intent(CustomKeyboardService.ACTION_TEMPLATES_CHANGED);
                sendBroadcast(intent);

                // Force keyboard refresh
                forceKeyboardReload();

                result.success(true);
            } catch (JSONException e) {
                e.printStackTrace();
                result.error("JSON_ERROR", "Error processing templates", e.getMessage());
            }
        } else {
            result.error("INVALID_ARGUMENTS", "Invalid arguments for updateKeyboardTemplates", null);
        }
    }

    private void setActiveTemplate(MethodCall call, Result result) {
        try {
            Map<String, Object> args = call.arguments();
            if (args == null || !args.containsKey("templateId")) {
                result.error("INVALID_ARGUMENT", "Template ID is missing", null);
                return;
            }

            String templateId = (String) args.get("templateId");
            Log.d(TAG, "setActiveTemplate: Setting active template ID: " + templateId);

            // Save to shared preferences
            SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
            SharedPreferences.Editor editor = prefs.edit();
            editor.putString("activeTemplate", templateId);
            editor.apply();

            // Send broadcast to notify keyboard service
            Intent intent = new Intent("com.example.custom_keyboard.keyboard_java.TEMPLATE_SELECTED");
            intent.putExtra("templateId", templateId);
            sendBroadcast(intent);

            // Force keyboard refresh
            forceKeyboardReload();

            result.success(true);
        } catch (Exception e) {
            Log.e(TAG, "setActiveTemplate: Error setting active template", e);
            result.error("ERROR", e.getMessage(), null);
        }
    }

    private Map<String, Object> getKeyboardStats() {
        Map<String, Object> stats = new HashMap<>();
        SharedPreferences prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);

        // Get usage statistics
        stats.put("totalKeyPresses", prefs.getLong("totalKeyPresses", 0));
        stats.put("totalTemplatesUsed", prefs.getLong("totalTemplatesUsed", 0));
        stats.put("lastUsed", prefs.getLong("lastUsed", 0));

        return stats;
    }

    private boolean hasBackgroundImage() {
        KeyboardPreferences prefs = new KeyboardPreferences(this);
        return prefs.hasBackgroundImage();
    }


    private void saveTheme(MethodCall call, Result result) {
        try {
            Map<String, Object> themeData = call.arguments();

            String themeName = (String) themeData.get("name");
            int backgroundColor = Color.parseColor((String) themeData.get("backgroundColor"));
            int keyColor = Color.parseColor((String) themeData.get("keyColor"));
            int textColor = Color.parseColor((String) themeData.get("textColor"));
            int specialKeyColor = Color.parseColor((String) themeData.get("specialKeyColor"));
            int specialKeyTextColor = Color.parseColor((String) themeData.get("specialKeyTextColor"));

            keyboardPreferences.saveTheme(themeName, backgroundColor, keyColor, textColor,
                    specialKeyColor, specialKeyTextColor);

            // Also set as active theme
            keyboardPreferences.setActiveTheme(themeName);

            // Force the keyboard service to reload
            forceKeyboardReload();

            result.success(true);
        } catch (Exception e) {
            Log.e(TAG, "saveTheme: Error saving theme", e);
            result.error("ERROR", e.getMessage(), null);
        }
    }

    private void setActiveTheme(MethodCall call, Result result) {
        try {
            String themeName = (String) call.arguments();

            keyboardPreferences.setActiveTheme(themeName);

            // Force the keyboard service to reload
            forceKeyboardReload();

            result.success(true);
        } catch (Exception e) {
            Log.e(TAG, "setActiveTheme: Error setting active theme", e);
            result.error("ERROR", e.getMessage(), null);
        }
    }

    private void getActiveTheme(Result result) {
        try {
            String activeTheme = keyboardPreferences.getActiveTheme();
            result.success(activeTheme);
        } catch (Exception e) {
            Log.e(TAG, "getActiveTheme: Error getting active theme", e);
            result.error("ERROR", e.getMessage(), null);
        }
    }

    private void sendTemplateBroadcast(MethodCall call, Result result) {
        try {
            Map<String, Object> args = call.arguments();
            if (args == null || !args.containsKey("templateId")) {
                result.error("INVALID_ARGUMENT", "Template ID is missing", null);
                return;
            }

            String templateId = (String) args.get("templateId");
            Log.d(TAG, "sendTemplateBroadcast: Sending broadcast for template ID: " + templateId);

            // Send broadcast to notify keyboard service
            Intent intent = new Intent("com.example.custom_keyboard.keyboard_java.TEMPLATE_SELECTED");
            intent.putExtra("templateId", templateId);
            sendBroadcast(intent);

            result.success(true);
        } catch (Exception e) {
            Log.e(TAG, "sendTemplateBroadcast: Error sending template broadcast", e);
            result.error("ERROR", e.getMessage(), null);
        }
    }
}
