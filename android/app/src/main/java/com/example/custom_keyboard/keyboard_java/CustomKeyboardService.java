package com.example.custom_keyboard.keyboard_java;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.graphics.PixelFormat;
import android.graphics.Color;
import android.graphics.drawable.Drawable;
import android.inputmethodservice.InputMethodService;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.MotionEvent;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.inputmethod.InputConnection;
import android.widget.AdapterView;
import android.widget.Button;
import android.widget.GridView;
import android.widget.LinearLayout;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;

public class CustomKeyboardService extends InputMethodService implements View.OnClickListener {
    private static final String TAG = "CustomKeyboardService";
    public static final String ACTION_THEME_CHANGED = "com.example.custom_keyboard.keyboard_java.THEME_CHANGED";
    public static final String ACTION_TEMPLATES_CHANGED = "com.example.custom_keyboard.keyboard_java.TEMPLATES_CHANGED";
    public static final String ACTION_TEMPLATE_SELECTED = "com.example.custom_keyboard.keyboard_java.TEMPLATE_SELECTED";
    public static final String ACTION_SETTINGS_CHANGED = "com.example.custom_keyboard.keyboard_java.SETTINGS_CHANGED";
    public static final String ACTION_FORCE_REFRESH = "com.example.custom_keyboard.keyboard_java.FORCE_REFRESH";

    private static final int KEYBOARD_LETTERS = 0;
    private static final int KEYBOARD_NUMBERS = 1;
    private static final int KEYBOARD_SYMBOLS = 2;

    // Views
    private View keyboardView;
    private View lettersView;
    private View numbersView;
    private View symbolsView;

    // Current keyboard layout
    private int currentKeyboardLayout = KEYBOARD_LETTERS;

    private boolean isCapsLockOn = false;
    private boolean isSymbolsShown = false;
    // Keyboard preferences
    private KeyboardPreferences preferences;

    // Handler for UI updates
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final Executor backgroundExecutor = Executors.newSingleThreadExecutor();

    private List<TemplateModel> templates = new ArrayList<>();
    private String activeTemplateId = "";
    private BroadcastReceiver receiver;

    // Template popup related fields
    private View templatePopupView;
    private WindowManager windowManager;
    private boolean isTemplatePopupShowing = false;
    private GridView templateGridView;
    private TextView noTemplatesText;
    private TemplateGridAdapter templateGridAdapter;

    private boolean autoCorrect = true;
    private boolean quickPredictionInsert = true;
    private boolean showNumberRow = false;
    private boolean accentedCharacters = true;
    private boolean longPressAccents = false;

    @Override
    public void onCreate() {
        super.onCreate();
        Log.d(TAG, "onCreate: Initializing keyboard service");

        try {
            preferences = new KeyboardPreferences(this);

            // Pre-load templates in background
            backgroundExecutor.execute(this::loadTemplates);
            loadActiveTemplateId();
            loadSettings();

            // Initialize window manager for popup
            windowManager = (WindowManager) getSystemService(WINDOW_SERVICE);

            // Register broadcast receiver for theme and template changes
            IntentFilter filter = new IntentFilter();
            filter.addAction(ACTION_THEME_CHANGED);
            filter.addAction(ACTION_TEMPLATES_CHANGED);
            filter.addAction(ACTION_TEMPLATE_SELECTED);
            filter.addAction(ACTION_SETTINGS_CHANGED);
            filter.addAction(ACTION_FORCE_REFRESH);
            filter.addAction("com.example.custom_keyboard.REFRESH_THEME");

            receiver = new BroadcastReceiver() {
                @Override
                public void onReceive(Context context, Intent intent) {
                    String action = intent.getAction();
                    Log.d(TAG, "onReceive: Received action: " + action);
                    if (action != null) {
                        if (action.equals("com.example.custom_keyboard.REFRESH_THEME")) {
                            Log.d(TAG, "onReceive: Theme change broadcast received");
                            mainHandler.post(() -> refreshTheme());
                        } else {
                            switch (action) {
                                case ACTION_THEME_CHANGED:
                                    // Reload theme preferences and update UI
                                    Log.d(TAG, "onReceive: Theme changed, reloading preferences");
                                    mainHandler.post(() -> {
                                        preferences = new KeyboardPreferences(CustomKeyboardService.this);
                                        if (keyboardView != null) {
                                            applyTheme();
                                        }
                                    });
                                    break;
                                case ACTION_TEMPLATES_CHANGED:
                                    // Reload templates
                                    Log.d(TAG, "onReceive: Templates changed, reloading templates");
                                    backgroundExecutor.execute(() -> {
                                        loadTemplates();
                                        // Update template popup if it's showing
                                        if (isTemplatePopupShowing) {
                                            mainHandler.post(() -> updateTemplatePopup());
                                        }
                                    });
                                    break;
                                case ACTION_TEMPLATE_SELECTED:
                                    // Update active template
                                    Log.d(TAG, "onReceive: Template selected");
                                    String templateId = intent.getStringExtra("templateId");
                                    if (templateId != null) {
                                        activeTemplateId = templateId;
                                        saveActiveTemplateId();
                                    }
                                    break;
                                case ACTION_SETTINGS_CHANGED:
                                    Log.d(TAG, "onReceive: Settings changed, reloading settings");
                                    mainHandler.post(() -> {
                                        loadSettings();
                                        updateKeyboardLayout(); // Ensure this is called
                                    });
                                    break;
                                case ACTION_FORCE_REFRESH:
                                    // Force refresh all data and UI
                                    Log.d(TAG, "onReceive: Force refresh requested");
                                    mainHandler.post(() -> {
                                        preferences = new KeyboardPreferences(CustomKeyboardService.this);
                                        backgroundExecutor.execute(() -> loadTemplates());
                                        loadActiveTemplateId();
                                        loadSettings();
                                        if (keyboardView != null) {
                                            applyTheme();
                                            updateKeyboardLayout();
                                        }
                                    });
                                    break;
                            }
                        }
                    }
                }
            };

            registerReceiver(receiver, filter);
            Log.d(TAG, "onCreate: Keyboard service initialized successfully");
        } catch (Exception e) {
            Log.e(TAG, "onCreate: Error initializing keyboard service", e);
        }
    }

    @Override
    public void onDestroy() {
        try {
            // Hide popup if showing
            if (isTemplatePopupShowing) {
                hideTemplatePopup();
            }

            if (receiver != null) {
                try {
                    unregisterReceiver(receiver);
                } catch (Exception e) {
                    Log.e(TAG, "onDestroy: Error unregistering receiver", e);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "onDestroy: Error during cleanup", e);
        }
        super.onDestroy();
    }

    @Override
    public View onCreateInputView() {
        Log.d(TAG, "onCreateInputView: Creating input view");

        try {
            // Create a container for the keyboard
            LinearLayout container = new LinearLayout(this);
            container.setLayoutParams(new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
            ));
            container.setOrientation(LinearLayout.VERTICAL);

            // Inflate all keyboard layouts
            try {
                int keyboardLayoutId = getResourceId("keyboard_layout", "layout");
                int keyboardLayoutNumbersId = getResourceId("keyboard_layout_numbers", "layout");
                int keyboardLayoutSymbolsId = getResourceId("keyboard_layout_symbols", "layout");

                if (keyboardLayoutId != 0) {
                    lettersView = LayoutInflater.from(this).inflate(keyboardLayoutId, container, false);
                } else {
                    Log.e(TAG, "onCreateInputView: Could not find keyboard_layout resource");
                    lettersView = new LinearLayout(this);
                }

                if (keyboardLayoutNumbersId != 0) {
                    numbersView = LayoutInflater.from(this).inflate(keyboardLayoutNumbersId, container, false);
                } else {
                    Log.e(TAG, "onCreateInputView: Could not find keyboard_layout_numbers resource");
                    numbersView = new LinearLayout(this);
                }

                if (keyboardLayoutSymbolsId != 0) {
                    symbolsView = LayoutInflater.from(this).inflate(keyboardLayoutSymbolsId, container, false);
                } else {
                    Log.e(TAG, "onCreateInputView: Could not find keyboard_layout_symbols resource");
                    symbolsView = new LinearLayout(this);
                }

                Log.d(TAG, "onCreateInputView: Layouts inflated successfully");
            } catch (Exception e) {
                Log.e(TAG, "onCreateInputView: Error inflating layouts", e);
                // Fallback to just empty layouts
                lettersView = new LinearLayout(this);
                numbersView = new LinearLayout(this);
                symbolsView = new LinearLayout(this);
            }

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

            // Add the current keyboard view to the container
            container.addView(keyboardView);

            return container;
        } catch (Exception e) {
            Log.e(TAG, "onCreateInputView: Error creating input view", e);
            // Return an empty view as fallback
            LinearLayout fallbackView = new LinearLayout(this);
            fallbackView.setLayoutParams(new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
            ));
            return fallbackView;
        }
    }

    private View getCurrentKeyboardView() {
        switch (currentKeyboardLayout) {
            case KEYBOARD_NUMBERS:
                Log.d(TAG, "getCurrentKeyboardView: Returning numbers view");
                return numbersView;
            case KEYBOARD_SYMBOLS:
                Log.d(TAG, "getCurrentKeyboardView: Returning symbols view");
                return symbolsView;
            case KEYBOARD_LETTERS:
            default:
                Log.d(TAG, "getCurrentKeyboardView: Returning letters view");
                return lettersView;
        }
    }
    private void resetLayoutState() {
        isCapsLockOn = false;  // reset caps lock state
        isSymbolsShown = false; // reset symbol state
        // reset any other relevant flags
    }

    private void switchKeyboardLayout(int layout) {
        Log.d(TAG, "switchKeyboardLayout: Switching to layout: " + layout);

        // Reset all layout-related flags
        resetLayoutState();

        if (currentKeyboardLayout == layout) {
            return;
        }

        currentKeyboardLayout = layout;

        // Check if the keyboardView already has a parent and remove it
        if (keyboardView != null && keyboardView.getParent() != null) {
            ((ViewGroup) keyboardView.getParent()).removeView(keyboardView);
        }

        // Get the new keyboard view
        keyboardView = getCurrentKeyboardView();

        // Create a new container for the keyboard view
        LinearLayout container = new LinearLayout(this);
        container.setLayoutParams(new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
        ));
        container.setOrientation(LinearLayout.VERTICAL);

        // Re-apply theme and listeners
        applyThemeToView(keyboardView);

        // Add the keyboard view to the new container
        container.addView(keyboardView);

        // Set the input view to the container
        setInputView(container);
    }

    // Helper method to get resource ID by name and type
    private int getResourceId(String name, String type) {
        try {
            return getResources().getIdentifier(name, type, getPackageName());
        } catch (Exception e) {
            Log.e(TAG, "getResourceId: Error getting resource ID for " + name, e);
            return 0;
        }
    }

    private void refreshTheme() {
        Log.d(TAG, "refreshTheme: Refreshing theme");

        try {
            // Re-initialize keyboard preferences to ensure we have the latest settings
            preferences = new KeyboardPreferences(this);

            // Apply theme to all layouts
            applyThemeToView(lettersView);
            applyThemeToView(numbersView);
            applyThemeToView(symbolsView);

            // Update the current view
            View currentView = getCurrentKeyboardView();

            // Create a new container and add the current keyboard view
            LinearLayout container = new LinearLayout(this);
            container.setLayoutParams(new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
            ));
            container.setOrientation(LinearLayout.VERTICAL);

            // Add the current keyboard view to the container
            container.addView(currentView);

            // Set the container as the input view
            setInputView(container);

            Log.d(TAG, "refreshTheme: Theme refreshed and applied");
        } catch (Exception e) {
            Log.e(TAG, "refreshTheme: Error refreshing theme", e);
        }
    }

    private void applyTheme() {
        Log.d(TAG, "applyTheme: Applying theme to all views");
        try {
            applyThemeToView(lettersView);
            applyThemeToView(numbersView);
            applyThemeToView(symbolsView);
        } catch (Exception e) {
            Log.e(TAG, "applyTheme: Error applying theme", e);
        }
    }

    private void applyThemeToView(View keyboardView) {
        if (keyboardView == null) {
            Log.e(TAG, "applyThemeToView: View is null");
            return;
        }

        try {
            // Ensure the view has layout parameters
            if (keyboardView.getLayoutParams() == null) {
                keyboardView.setLayoutParams(new LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                ));
            }

            // Apply background color first
            int backgroundColor = preferences.getBackgroundColor();
            Log.d(TAG, "applyThemeToView: Setting background color: " + backgroundColor);
            keyboardView.setBackgroundColor(backgroundColor);

            // If we have a background image, set it
            if (preferences.hasBackgroundImage()) {
                try {
                    Log.d(TAG, "applyThemeToView: Setting background image");
                    Drawable background = preferences.getBackgroundImage();
                    if (background != null) {
                        // Set the background image
                        keyboardView.setBackground(background);

                        // Log the dimensions of the view for debugging
                        keyboardView.post(() -> {
                            Log.d(TAG, "applyThemeToView: Keyboard view dimensions: " +
                                    keyboardView.getWidth() + "x" + keyboardView.getHeight());
                        });
                    }
                } catch (Exception e) {
                    Log.e(TAG, "applyThemeToView: Error setting background image", e);
                }
            }

            // Apply theme to all keys in the view
            applyThemeToKeysInView(keyboardView);
        } catch (Exception e) {
            Log.e(TAG, "applyThemeToView: Error applying theme", e);
        }
    }

    private void setLettersKeyClickListeners() {
        try {
            // Row 1: QWERTYUIOP
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_q", "id"), "q", "qQ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_w", "id"), "w", "wW");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_e", "id"), "e", "eéèêëEÉÈÊË");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_r", "id"), "r", "rR");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_t", "id"), "t", "tT");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_y", "id"), "y", "yY");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_u", "id"), "u", "uúùûüUÚÙÛÜ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_i", "id"), "i", "iíìîïIÍÌÎÏ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_o", "id"), "o", "oóòôöOÓÒÔÖ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_p", "id"), "p", "pP");

            // Row 2: ASDFGHJKL
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_a", "id"), "a", "aáàâäAÁÀÂÄ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_s", "id"), "s", "sS");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_d", "id"), "d", "dD");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_f", "id"), "f", "fF");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_g", "id"), "g", "gG");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_h", "id"), "h", "hH");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_j", "id"), "j", "jJ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_k", "id"), "k", "kK");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_l", "id"), "l", "lL");

            // Row 3: ZXCVBNM + Backspace
            setButtonClickListener(lettersView, getResourceId("key_shift", "id"));
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_z", "id"), "z", "zZ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_x", "id"), "x", "xX");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_c", "id"), "c", "cçCÇ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_v", "id"), "v", "vV");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_b", "id"), "b", "bB");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_n", "id"), "n", "nñNÑ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_m", "id"), "m", "mM");
            setButtonClickListener(lettersView, getResourceId("key_backspace", "id"));

            // Row 4: Numbers, Space, Enter, Template
            setButtonClickListener(lettersView, getResourceId("key_numbers", "id"));
            setButtonClickListener(lettersView, getResourceId("key_space", "id"));
            setButtonClickListener(lettersView, getResourceId("key_enter", "id"));

            // Try both possible template button IDs
            setButtonClickListener(lettersView, getResourceId("key_template", "id"));
            setButtonClickListener(lettersView, getResourceId("key_tpl", "id"));

            // Also try to find the TPL button by text
            findAndSetTPLButtonListener(lettersView);

            Log.d(TAG, "setLettersKeyClickListeners: Listeners set successfully");
        } catch (Exception e) {
            Log.e(TAG, "setLettersKeyClickListeners: Error setting listeners", e);
        }
    }

    // New method to set click and long-press listeners
    private void setButtonClickListenerWithLongPress(View parentView, int buttonId, String baseChar, String accentedChars) {
        try {
            if (buttonId == 0) return; // Skip invalid IDs

            Button button = parentView.findViewById(buttonId);
            if (button != null) {
                // Normal tap
                button.setOnClickListener(this);

                // Long press for accented characters
                if (longPressAccents) {
                    button.setOnLongClickListener(v -> {
                        showAccentedCharactersPopup(baseChar, accentedChars);
                        return true;
                    });
                }

                // Determine resource name for the button
                String resourceName = getResources().getResourceEntryName(buttonId);
                Log.d(TAG, "setButtonClickListenerWithLongPress: Resource name for button ID " + buttonId + " is " + resourceName);

                // Check if it's the backspace button and add long press functionality
                if (resourceName != null && resourceName.contains("key_backspace")) {
                    setBackspaceLongPressListener(button);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "setButtonClickListenerWithLongPress: Error setting listener for button ID: " + buttonId, e);
        }
    }

    // Method to show a popup with accented characters
    private void showAccentedCharactersPopup(String baseChar, String accentedChars) {
        if (!isAccentedCharactersEnabled()) return;

        try {
            // Create window parameters
            int windowType;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                windowType = WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY;
            } else {
                windowType = WindowManager.LayoutParams.TYPE_PHONE;
            }

            final WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    windowType,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
                    PixelFormat.TRANSLUCENT);

            params.gravity = Gravity.CENTER;

            // Create a simple linear layout for the popup
            LinearLayout popupLayout = new LinearLayout(this);
            popupLayout.setOrientation(LinearLayout.HORIZONTAL);
            popupLayout.setBackgroundColor(Color.WHITE);
            popupLayout.setPadding(10, 10, 10, 10);

            // Add buttons for each accented character
            for (char c : accentedChars.toCharArray()) {
                Button charButton = new Button(this);
                charButton.setText(String.valueOf(c));
                charButton.setOnClickListener(v -> {
                    InputConnection inputConnection = getCurrentInputConnection();
                    if (inputConnection != null) {
                        inputConnection.commitText(String.valueOf(c), 1);
                    }
                    // Hide the popup after selection
                    windowManager.removeView(popupLayout);
                });
                popupLayout.addView(charButton);
            }

            // Add the popup to the window
            windowManager.addView(popupLayout, params);

            // Auto-dismiss after 5 seconds
            new Handler(Looper.getMainLooper()).postDelayed(() -> {
                try {
                    windowManager.removeView(popupLayout);
                } catch (Exception e) {
                    Log.e(TAG, "showAccentedCharactersPopup: Error removing popup", e);
                }
            }, 5000);

        } catch (Exception e) {
            Log.e(TAG, "showAccentedCharactersPopup: Error showing accented characters", e);
        }
    }

    // Helper method to check if accented characters are enabled
    private boolean isAccentedCharactersEnabled() {
        return accentedCharacters && longPressAccents;
    }

    private void findAndSetTPLButtonListener(View parentView) {
        try {
            if (parentView instanceof ViewGroup) {
                ViewGroup viewGroup = (ViewGroup) parentView;
                for (int i = 0; i < viewGroup.getChildCount(); i++) {
                    View child = viewGroup.getChildAt(i);
                    if (child instanceof Button) {
                        Button button = (Button) child;
                        if ("TPL".equals(button.getText().toString())) {
                            Log.d(TAG, "findAndSetTPLButtonListener: Found TPL button by text");
                            button.setOnClickListener(this);
                        }
                    } else if (child instanceof ViewGroup) {
                        findAndSetTPLButtonListener(child);
                    }
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "findAndSetTPLButtonListener: Error finding TPL button", e);
        }
    }

    private void setNumbersKeyClickListeners() {
        try {
            // Set listeners for number keys
            for (int i = 0; i <= 9; i++) {
                int resId = getResources().getIdentifier("key_" + i, "id", getPackageName());
                setButtonClickListener(numbersView, resId);
            }

            // Set listeners for symbol keys in the numbers layout
            setButtonClickListener(numbersView, getResourceId("key_at", "id"));
            setButtonClickListener(numbersView, getResourceId("key_hash", "id"));
            setButtonClickListener(numbersView, getResourceId("key_dollar_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_percent_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_ampersand_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_minus_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_plus_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_left_paren_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_right_paren_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_exclamation_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_asterisk_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_quote_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_colon_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_semicolon_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_slash_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_question_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_comma_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_period_num", "id"));

            // Add listener for the ABC key
            Button abcButton = numbersView.findViewById(getResourceId("key_abc", "id"));
            if (abcButton != null) {
                abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
            }

            // Add listener for the symbols key
            Button symbolsButton = numbersView.findViewById(getResourceId("key_symbols", "id"));
            if (symbolsButton != null) {
                symbolsButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_SYMBOLS));
            }

            // Add listeners for space, backspace, enter
            setButtonClickListener(numbersView, getResourceId("key_space_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_backspace_num", "id"));
            setButtonClickListener(numbersView, getResourceId("key_enter_num", "id"));

            Log.d(TAG, "setNumbersKeyClickListeners: Listeners set successfully");
        } catch (Exception e) {
            Log.e(TAG, "setNumbersKeyClickListeners: Error setting listeners", e);
        }
    }

    private void setSymbolsKeyClickListeners() {
        try {
            // Set listeners for symbol keys
            setButtonClickListener(symbolsView, getResourceId("key_tilde", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_grave", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_exclamation", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_at_sym", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_hash_sym", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_dollar", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_percent", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_caret", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_ampersand", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_asterisk", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_left_paren", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_right_paren", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_underscore", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_plus", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_minus", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_equals", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_left_brace", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_right_brace", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_left_bracket", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_right_bracket", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_backslash", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_pipe", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_colon", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_semicolon", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_quote", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_double_quote", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_less_than", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_greater_than", "id"));

            // Add listener for the ABC key
            Button abcButton = symbolsView.findViewById(getResourceId("key_abc_sym", "id"));
            if (abcButton != null) {
                abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
            }

            // Add listener for the 123 key
            Button numbersButton = symbolsView.findViewById(getResourceId("key_123", "id"));
            if (numbersButton != null) {
                numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
            }

            // Add listeners for space, backspace, enter
            setButtonClickListener(symbolsView, getResourceId("key_space_sym", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_backspace_sym", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_enter_sym", "id"));

            Log.d(TAG, "setSymbolsKeyClickListeners: Listeners set successfully");
        } catch (Exception e) {
            Log.e(TAG, "setSymbolsKeyClickListeners: Error setting listeners", e);
        }
    }

    private void loadTemplates() {
        try {
            List<TemplateModel> loadedTemplates = new ArrayList<>();
            SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
            String templatesJson = prefs.getString("templates", "[]");

            JSONArray jsonArray = new JSONArray(templatesJson);
            Log.d(TAG, "loadTemplates: Loading " + jsonArray.length() + " templates");

            for (int i = 0; i < jsonArray.length(); i++) {
                JSONObject json = jsonArray.getJSONObject(i);
                TemplateModel template = new TemplateModel(
                        json.getString("id"),
                        json.getString("name"),
                        json.getString("description"),
                        json.getString("created_at")
                );
                loadedTemplates.add(template);
                Log.d(TAG, "loadTemplates: Loaded template: " + template.name);
            }

            // Update templates on main thread to avoid concurrency issues
            mainHandler.post(() -> {
                templates.clear();
                templates.addAll(loadedTemplates);
                Log.d(TAG, "loadTemplates: Updated templates list with " + templates.size() + " templates");
            });
        } catch (JSONException e) {
            Log.e(TAG, "loadTemplates: Error parsing templates JSON", e);
        } catch (Exception e) {
            Log.e(TAG, "loadTemplates: Unexpected error loading templates", e);
        }
    }

    private void loadActiveTemplateId() {
        try {
            SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
            activeTemplateId = prefs.getString("activeTemplate", "");
            Log.d(TAG, "loadActiveTemplateId: Active template ID: " + activeTemplateId);
        } catch (Exception e) {
            Log.e(TAG, "loadActiveTemplateId: Error loading active template ID", e);
            activeTemplateId = "";
        }
    }

    private void saveActiveTemplateId() {
        try {
            SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
            SharedPreferences.Editor editor = prefs.edit();
            editor.putString("activeTemplate", activeTemplateId);
            editor.apply();
            Log.d(TAG, "saveActiveTemplateId: Saved active template ID: " + activeTemplateId);
        } catch (Exception e) {
            Log.e(TAG, "saveActiveTemplateId: Error saving active template ID", e);
        }
    }

    private void applyBackgroundToView(View view) {
        if (view == null) return;

        try {
            // Apply theme colors
            if (view instanceof ViewGroup) {
                ViewGroup viewGroup = (ViewGroup) view;

                // Set background color or image
                if (preferences.hasBackgroundImage()) {
                    Drawable background = preferences.getBackgroundImage();
                    if (background != null) {
                        viewGroup.setBackground(background);
                    }
                } else {
                    viewGroup.setBackgroundColor(preferences.getBackgroundColor());
                }

                // Apply theme to all child views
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
        } catch (Exception e) {
            Log.e(TAG, "applyBackgroundToView: Error applying background", e);
        }
    }

    private void applyThemeToKeysInView(View keyboardView) {
        // Apply to all buttons in the view
        try {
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
        } catch (Exception e) {
            Log.e(TAG, "applyThemeToKeysInView: Error applying theme to keys", e);
        }
    }

    private boolean isSpecialKey(Button button) {
        // Determine if this is a special key based on its ID or text
        try {
            String id = getResources().getResourceEntryName(button.getId());
            return id.contains("shift") || id.contains("backspace") ||
                    id.contains("numbers") || id.contains("symbols") ||
                    id.contains("abc") || id.contains("enter") ||
                    id.contains("123") || id.contains("template");
        } catch (Exception e) {
            // Check by text for TPL button
            try {
                String text = button.getText().toString();
                return "TPL".equals(text);
            } catch (Exception ex) {
                return false;
            }
        }
    }

    private void applyThemeToButton(Button button, boolean isSpecial) {
        try {
            if (isSpecial) {
                button.setBackgroundColor(preferences.getSpecialKeyColor());
                button.setTextColor(preferences.getSpecialKeyTextColor());
            } else {
                button.setBackgroundColor(preferences.getKeyColor());
                button.setTextColor(preferences.getTextColor());
            }
        } catch (Exception e) {
            Log.e(TAG, "applyThemeToButton: Error applying theme to button", e);
        }
    }
    // This method handles setting click listeners for buttons, including backspace key
    private void setButtonClickListener(View parentView, int buttonId) {
        try {
            if (buttonId == 0) return; // Skip invalid IDs

            Button button = parentView.findViewById(buttonId);
            if (button != null) {
                // For normal tap behavior
                button.setOnClickListener(this);

                // Determine resource name for the button
                String resourceName = getResources().getResourceEntryName(buttonId);
                Log.d(TAG, "setButtonClickListener: Resource name for button ID " + buttonId + " is " + resourceName);

                // Check if it's the backspace button and add long press functionality
                if (resourceName != null && resourceName.contains("key_backspace")) {
                    setBackspaceLongPressListener(button);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "setButtonClickListener: Error setting listener for button ID: " + buttonId, e);
        }
    }

    // This method handles long press behavior for the backspace key
    private void setBackspaceLongPressListener(Button backspaceButton) {
        final Handler handler = new Handler();
        final Runnable backspaceRunnable = new Runnable() {
            @Override
            public void run() {
                InputConnection inputConnection = getCurrentInputConnection();
                if (inputConnection != null) {
                    inputConnection.deleteSurroundingText(1, 0); // Delete one character
                    handler.postDelayed(this, 50); // Repeat every 50ms
                }
            }
        };

        backspaceButton.setOnLongClickListener(v -> {
            // Start the long press action
            handler.post(backspaceRunnable);
            return true; // Indicate long press is consumed
        });

        // Add touch listener to stop the handler when the button is released
        backspaceButton.setOnTouchListener((v, event) -> {
            if (event.getAction() == MotionEvent.ACTION_UP || event.getAction() == MotionEvent.ACTION_CANCEL) {
                handler.removeCallbacks(backspaceRunnable); // Stop the repeating action
                Log.d(TAG, "Backspace long press released, stopping continuous deletion");
            }
            return false; // Allow other touch events to propagate
        });
    }

    private String getMiddlePrediction(String currentWord) {
        // Dummy prediction logic - replace with your actual prediction algorithm
        // For demonstration, we'll return a common word based on the prefix
        if (currentWord.isEmpty()) return "the";
        if (currentWord.startsWith("h")) return "hello";
        if (currentWord.startsWith("t")) return "this";
        return "the"; // Default prediction
    }

    // Add a simple auto-correct method (replace with your actual auto-correction logic)
    private String autoCorrectWord(String word) {
        // Dummy auto-correction logic - replace with your actual algorithm
        if (word.equalsIgnoreCase("teh")) return "the";
        if (word.equalsIgnoreCase("adn")) return "and";
        return word; // Return the original word if no correction is needed
    }

    @Override
    public void onClick(View view) {
        try {
            InputConnection inputConnection = getCurrentInputConnection();
            if (inputConnection == null) return;

            int id = view.getId();
            String resourceName = "";
            try {
                resourceName = getResources().getResourceEntryName(id);
                Log.d(TAG, "onClick: Button clicked with resource name: " + resourceName);
            } catch (Exception e) {
                Log.e(TAG, "onClick: Could not get resource name for id: " + id, e);
            }

            // Update usage statistics
            updateKeyPressStats();

            // Handle special keys
            if (resourceName.contains("key_backspace")) {
                inputConnection.deleteSurroundingText(1, 0);
                return;
            } else if (resourceName.contains("key_enter")) {
                inputConnection.sendKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER));
                return;
            } else if (resourceName.contains("key_space")) {
                CharSequence textBeforeCursor = inputConnection.getTextBeforeCursor(100, 0);
                String currentWord = "";
                if (textBeforeCursor != null) {
                    String[] words = textBeforeCursor.toString().split("\\s+");
                    if (words.length > 0) {
                        currentWord = words[words.length - 1];
                    }
                }

                // Apply auto-correction if enabled
                if (autoCorrect && !currentWord.isEmpty()) {
                    String correctedWord = autoCorrectWord(currentWord);
                    if (!correctedWord.equals(currentWord)) {
                        inputConnection.deleteSurroundingText(currentWord.length(), 0);
                        inputConnection.commitText(correctedWord + " ", 1); // Add space after corrected word
                        return;
                    }
                }

                // Apply quick prediction if enabled
                if (quickPredictionInsert && !currentWord.isEmpty()) {
                    String predictedWord = getMiddlePrediction(currentWord);
                    inputConnection.deleteSurroundingText(currentWord.length(), 0);
                    inputConnection.commitText(predictedWord + " ", 1); // Add space after predicted word
                } else {
                    inputConnection.commitText(" ", 1); // Add single space if no prediction/correction
                }
                return;
            } else if (resourceName.equals("key_shift")) {
                isCapsLockOn = !isCapsLockOn;
                updateKeyboardCase();
                return;
            } else if (resourceName.equals("key_numbers") || resourceName.equals("key_123")) {
                Log.d(TAG, "onClick: Switching to numbers layout");
                switchKeyboardLayout(KEYBOARD_NUMBERS);
                return;
            } else if (resourceName.equals("key_symbols")) {
                Log.d(TAG, "onClick: Switching to symbols layout");
                switchKeyboardLayout(KEYBOARD_SYMBOLS);
                return;
            } else if (resourceName.equals("key_abc")) {
                Log.d(TAG, "onClick: Switching to ABC (letters) layout");
                switchKeyboardLayout(KEYBOARD_LETTERS);
                return;
            } else if (resourceName.equals("key_template") || resourceName.equals("key_tpl")) {
                Log.d(TAG, "onClick: Template button clicked, showing template popup");
                showTemplatePopup();
                return;
            }

            // Handle regular keys
            Button button = (Button) view;
            String text = button.getText().toString();

            // Check if this is the TPL button by text
            if ("TPL".equals(text)) {
                Log.d(TAG, "onClick: TPL button clicked by text, showing template popup");
                showTemplatePopup();
                return;
            }

            // Apply case based on caps lock state (only for letter keys)
            if (currentKeyboardLayout == KEYBOARD_LETTERS) {
                text = isCapsLockOn ? text.toUpperCase() : text.toLowerCase();
            }

            inputConnection.commitText(text, 1);
        } catch (Exception e) {
            Log.e(TAG, "onClick: Error handling click event", e);
        }
    }

    // Updated showTemplatePopup method with improved error handling and threading
    private void showTemplatePopup() {
        Log.d(TAG, "showTemplatePopup: Attempting to show template popup");

        if (isTemplatePopupShowing) {
            Log.d(TAG, "showTemplatePopup: Popup already showing, hiding it");
            hideTemplatePopup();
            return;
        }

        try {
            // Create window parameters first
            int windowType;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                windowType = WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY;
            } else {
                windowType = WindowManager.LayoutParams.TYPE_PHONE;
            }

            final WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                    WindowManager.LayoutParams.MATCH_PARENT,
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    windowType,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
                    PixelFormat.TRANSLUCENT);

            // Position the popup just above the keyboard
            params.gravity = Gravity.BOTTOM;
            params.y = 0; // Position at the bottom

            // Inflate the template popup layout on the main thread
            LayoutInflater inflater = LayoutInflater.from(this);
            int templatePopupLayoutId = getResourceId("template_popup_layout", "layout");

            if (templatePopupLayoutId == 0) {
                Log.e(TAG, "showTemplatePopup: Could not find template_popup_layout resource");
                return;
            }

            templatePopupView = inflater.inflate(templatePopupLayoutId, null);
            Log.d(TAG, "showTemplatePopup: Inflated template popup layout");

            // Find views
            int templateGridViewId = getResourceId("template_grid_view", "id");
            int noTemplatesTextId = getResourceId("no_templates_text", "id");
            int btnCloseId = getResourceId("btn_close", "id");

            if (templateGridViewId == 0 || noTemplatesTextId == 0) {
                Log.e(TAG, "showTemplatePopup: Could not find required view IDs");
                return;
            }

            templateGridView = templatePopupView.findViewById(templateGridViewId);
            noTemplatesText = templatePopupView.findViewById(noTemplatesTextId);
            View closeButton = templatePopupView.findViewById(btnCloseId);

            if (templateGridView == null || noTemplatesText == null) {
                Log.e(TAG, "showTemplatePopup: Could not find required views");
                return;
            }

            // Add click listener to close button if it exists
            if (closeButton != null) {
                closeButton.setOnClickListener(v -> hideTemplatePopup());
                Log.d(TAG, "showTemplatePopup: Set click listener for close button");
            }

            // Create a copy of templates to avoid concurrency issues
            final List<TemplateModel> templatesCopy = new ArrayList<>(templates);

            // Set up GridView with adapter
            templateGridAdapter = new TemplateGridAdapter(this, templatesCopy);
            templateGridView.setAdapter(templateGridAdapter);

            // Set item click listener
            templateGridView.setOnItemClickListener(new AdapterView.OnItemClickListener() {
                @Override
                public void onItemClick(AdapterView<?> parent, View view, int position, long id) {
                    if (position < templatesCopy.size()) {
                        TemplateModel template = templatesCopy.get(position);
                        insertTemplate(template);
                    }
                }
            });

            // Update visibility of "no templates" message
            noTemplatesText.setVisibility(templatesCopy.isEmpty() ? View.VISIBLE : View.GONE);
            templateGridView.setVisibility(templatesCopy.isEmpty() ? View.GONE : View.VISIBLE);

            // Add the view to the window
            windowManager.addView(templatePopupView, params);
            isTemplatePopupShowing = true;
            Log.d(TAG, "showTemplatePopup: Added popup to window manager");

            Log.d(TAG, "showTemplatePopup: Template popup shown with " + templatesCopy.size() + " templates");
        } catch (Exception e) {
            Log.e(TAG, "showTemplatePopup: Error showing template popup", e);
            // Clean up if there was an error
            if (templatePopupView != null && isTemplatePopupShowing) {
                try {
                    windowManager.removeView(templatePopupView);
                } catch (Exception ex) {
                    Log.e(TAG, "showTemplatePopup: Error cleaning up after failure", ex);
                }
                isTemplatePopupShowing = false;
            }
        }
    }

    private void updateTemplatePopup() {
        if (!isTemplatePopupShowing || templateGridAdapter == null || templateGridView == null) {
            return;
        }

        try {
            // Create a copy of templates to avoid concurrency issues
            final List<TemplateModel> templatesCopy = new ArrayList<>(templates);

            // Create a new adapter with updated templates
            templateGridAdapter = new TemplateGridAdapter(this, templatesCopy);

            // Update the adapter
            templateGridView.setAdapter(templateGridAdapter);

            // Update visibility of "no templates" message
            if (noTemplatesText != null) {
                noTemplatesText.setVisibility(templatesCopy.isEmpty() ? View.VISIBLE : View.GONE);
                templateGridView.setVisibility(templatesCopy.isEmpty() ? View.GONE : View.VISIBLE);
            }
        } catch (Exception e) {
            Log.e(TAG, "updateTemplatePopup: Error updating template popup", e);
        }
    }

    private void hideTemplatePopup() {
        if (templatePopupView != null && isTemplatePopupShowing) {
            try {
                windowManager.removeView(templatePopupView);
                isTemplatePopupShowing = false;
                Log.d(TAG, "hideTemplatePopup: Template popup hidden");
            } catch (Exception e) {
                Log.e(TAG, "hideTemplatePopup: Error hiding template popup", e);
                // Force reset the flag even if there was an error
                isTemplatePopupShowing = false;
            }
        }
    }

    // Updated insertTemplate method to insert the description (content) instead of the name
    private void insertTemplate(TemplateModel template) {
        try {
            // Get input connection
            InputConnection inputConnection = getCurrentInputConnection();
            if (inputConnection != null) {
                // Insert the template description (actual content) instead of name
                inputConnection.commitText(template.description, 1);

                // Update template usage stats
                SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
                SharedPreferences.Editor editor = prefs.edit();
                long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
                editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
                editor.apply();

                // Hide the popup
                hideTemplatePopup();
            }
        } catch (Exception e) {
            Log.e(TAG, "insertTemplate: Error inserting template", e);
        }
    }

    private void updateKeyPressStats() {
        try {
            SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
            SharedPreferences.Editor editor = prefs.edit();

            // Increment total key presses
            long totalKeyPresses = prefs.getLong("totalKeyPresses", 0);
            editor.putLong("totalKeyPresses", totalKeyPresses + 1);

            // Update last used timestamp
            editor.putLong("lastUsed", System.currentTimeMillis());

            editor.apply();
        } catch (Exception e) {
            Log.e(TAG, "updateKeyPressStats: Error updating key press stats", e);
        }
    }

    private void insertActiveTemplate(InputConnection inputConnection) {
        if (activeTemplateId.isEmpty() || inputConnection == null) {
            return;
        }

        try {
            // Find the active template
            for (TemplateModel template : templates) {
                if (template.id.equals(activeTemplateId)) {
                    // Insert the template description (content) instead of name
                    inputConnection.commitText(template.description, 1);

                    // Update template usage stats
                    SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
                    SharedPreferences.Editor editor = prefs.edit();
                    long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
                    editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
                    editor.apply();

                    break;
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "insertActiveTemplate: Error inserting active template", e);
        }
    }

    private void updateKeyboardCase() {
        try {
            // Update all letter keys based on caps lock state
            updateKeyCase(lettersView, getResourceId("key_q", "id"), "Q");
            updateKeyCase(lettersView, getResourceId("key_w", "id"), "W");
            updateKeyCase(lettersView, getResourceId("key_e", "id"), "E");
            updateKeyCase(lettersView, getResourceId("key_r", "id"), "R");
            updateKeyCase(lettersView, getResourceId("key_t", "id"), "T");
            updateKeyCase(lettersView, getResourceId("key_y", "id"), "Y");
            updateKeyCase(lettersView, getResourceId("key_u", "id"), "U");
            updateKeyCase(lettersView, getResourceId("key_i", "id"), "I");
            updateKeyCase(lettersView, getResourceId("key_o", "id"), "O");
            updateKeyCase(lettersView, getResourceId("key_p", "id"), "P");
            updateKeyCase(lettersView, getResourceId("key_a", "id"), "A");
            updateKeyCase(lettersView, getResourceId("key_s", "id"), "S");
            updateKeyCase(lettersView, getResourceId("key_d", "id"), "D");
            updateKeyCase(lettersView, getResourceId("key_f", "id"), "F");
            updateKeyCase(lettersView, getResourceId("key_g", "id"), "G");
            updateKeyCase(lettersView, getResourceId("key_h", "id"), "H");
            updateKeyCase(lettersView, getResourceId("key_j", "id"), "J");
            updateKeyCase(lettersView, getResourceId("key_k", "id"), "K");
            updateKeyCase(lettersView, getResourceId("key_l", "id"), "L");
            updateKeyCase(lettersView, getResourceId("key_z", "id"), "Z");
            updateKeyCase(lettersView, getResourceId("key_x", "id"), "X");
            updateKeyCase(lettersView, getResourceId("key_c", "id"), "C");
            updateKeyCase(lettersView, getResourceId("key_v", "id"), "V");
            updateKeyCase(lettersView, getResourceId("key_b", "id"), "B");
            updateKeyCase(lettersView, getResourceId("key_n", "id"), "N");
            updateKeyCase(lettersView, getResourceId("key_m", "id"), "M");
        } catch (Exception e) {
            Log.e(TAG, "updateKeyboardCase: Error updating keyboard case", e);
        }
    }

    private void updateKeyCase(View parentView, int keyId, String upperCaseText) {
        try {
            if (keyId == 0) return; // Skip invalid IDs

            Button button = parentView.findViewById(keyId);
            if (button != null) {
                button.setText(isCapsLockOn ? upperCaseText : upperCaseText.toLowerCase());
            }
        } catch (Exception e) {
            Log.e(TAG, "updateKeyCase: Error updating key case for ID: " + keyId, e);
        }
    }

    private void loadSettings() {
        try {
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
                    Log.d(TAG, "loadSettings: Settings loaded - showNumberRow: " + showNumberRow);
                } catch (JSONException e) {
                    Log.e(TAG, "loadSettings: Error parsing settings JSON", e);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "loadSettings: Error loading settings", e);
        }
    }
    private void updateKeyboardLayout() {
        try {
            if (lettersView != null) {
                // Find the number row by its ID
                LinearLayout numberRow = lettersView.findViewById(getResourceId("number_row", "id"));
                if (numberRow != null) {
                    Log.d(TAG, "updateKeyboardLayout: Setting number row visibility: " + (showNumberRow ? "VISIBLE" : "GONE"));
                    numberRow.setVisibility(showNumberRow ? View.VISIBLE : View.GONE);
                } else {
                    Log.e(TAG, "updateKeyboardLayout: Number row not found in layout");
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "updateKeyboardLayout: Error updating keyboard layout", e);
        }
    }
//    private void updateKeyboardLayout() {
//        try {
//            // For the number row, we'll check if the view exists in the layout
//            if (lettersView != null) {
//                ViewGroup parent = (ViewGroup) lettersView;
//                // Find the number row by its position or tag
//                // This is just a placeholder - implement according to your layout
//                if (parent.getChildCount() > 0) {
//                    View numberRowContainer = parent.getChildAt(0); // Assuming first row is number row
//                    if (numberRowContainer != null) {
//                        Log.d(TAG, "updateKeyboardLayout: Setting number row visibility: " + (showNumberRow ? "VISIBLE" : "GONE"));
//                        numberRowContainer.setVisibility(showNumberRow ? View.VISIBLE : View.GONE);
//                    }
//                }
//            }
//        } catch (Exception e) {
//            Log.e(TAG, "updateKeyboardLayout: Error updating keyboard layout", e);
//        }
//    }
}