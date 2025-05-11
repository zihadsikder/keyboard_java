//package com.example.custom_keyboard.keyboard_java;
//
//import android.content.BroadcastReceiver;
//import android.content.Context;
//import android.content.Intent;
//import android.content.IntentFilter;
//import android.content.SharedPreferences;
//import android.graphics.PixelFormat;
//import android.graphics.Color;
//import android.graphics.drawable.Drawable;
//import android.inputmethodservice.InputMethodService;
//import android.os.Handler;
//import android.os.Looper;
//import android.util.Log;
//import android.view.Gravity;
//import android.view.KeyEvent;
//import android.view.LayoutInflater;
//import android.view.View;
//import android.view.inputmethod.EditorInfo;
//import android.view.ViewGroup;
//import android.view.WindowManager;
//import android.view.inputmethod.InputConnection;
//import android.widget.Button;
//import android.widget.LinearLayout;
//import android.widget.TextView;
//
//import androidx.recyclerview.widget.LinearLayoutManager;
//import androidx.recyclerview.widget.RecyclerView;
//
//import org.json.JSONArray;
//import org.json.JSONException;
//import org.json.JSONObject;
//
//import java.util.ArrayList;
//import java.util.List;
//
//public class CustomKeyboardService extends InputMethodService implements View.OnClickListener, TemplateAdapter.TemplateClickListener {
//    private static final String TAG = "CustomKeyboardService";
//    public static final String ACTION_THEME_CHANGED = "com.example.custom_keyboard.keyboard_java.THEME_CHANGED";
//    public static final String ACTION_TEMPLATES_CHANGED = "com.example.custom_keyboard.keyboard_java.TEMPLATES_CHANGED";
//    public static final String ACTION_TEMPLATE_SELECTED = "com.example.custom_keyboard.keyboard_java.TEMPLATE_SELECTED";
//    public static final String ACTION_SETTINGS_CHANGED = "com.example.custom_keyboard.keyboard_java.SETTINGS_CHANGED";
//    public static final String ACTION_FORCE_REFRESH = "com.example.custom_keyboard.keyboard_java.FORCE_REFRESH";
//
//    private static final int KEYBOARD_LETTERS = 0;
//    private static final int KEYBOARD_NUMBERS = 1;
//    private static final int KEYBOARD_SYMBOLS = 2;
//
//    // Views
//    private View keyboardView;
//    private View lettersView;
//    private View numbersView;
//    private View symbolsView;
//
//    // Current keyboard layout
//    private int currentKeyboardLayout = KEYBOARD_LETTERS;
//
//    private boolean isCapsLockOn = false;
//    private boolean isSymbolsShown = false;
//    // Keyboard preferences
//    private KeyboardPreferences preferences;
//
//    // Handler for UI updates
//    private final Handler handler = new Handler(Looper.getMainLooper());
//
//    private List<TemplateModel> templates = new ArrayList<>();
//    private String activeTemplateId = "";
//    private BroadcastReceiver receiver;
//
//    // Template popup related fields
//    private View templatePopupView;
//    private WindowManager windowManager;
//    private boolean isTemplatePopupShowing = false;
//    private RecyclerView templateRecyclerView;
//    private TextView noTemplatesText;
//    private TemplateAdapter templateAdapter;
//
//    private boolean autoCorrect = true;
//    private boolean quickPredictionInsert = true;
//    private boolean showNumberRow = false;
//    private boolean accentedCharacters = true;
//    private boolean longPressAccents = false;
//
//
//    @Override
//    public void onCreate() {
//        super.onCreate();
//        Log.d(TAG, "onCreate: Initializing keyboard service");
//        preferences = new KeyboardPreferences(this);
//        loadTemplates();
//        loadActiveTemplateId();
//        loadSettings();
//
//        // Initialize window manager for popup
//        windowManager = (WindowManager) getSystemService(WINDOW_SERVICE);
//
//        // Register broadcast receiver for theme and template changes
//        IntentFilter filter = new IntentFilter();
//        filter.addAction(ACTION_THEME_CHANGED);
//        filter.addAction(ACTION_TEMPLATES_CHANGED);
//        filter.addAction(ACTION_TEMPLATE_SELECTED);
//        filter.addAction(ACTION_SETTINGS_CHANGED);
//        filter.addAction(ACTION_FORCE_REFRESH);
//        filter.addAction("com.example.custom_keyboard.keyboard_java.REFRESH_THEME");
//
//        receiver = new BroadcastReceiver() {
//            @Override
//            public void onReceive(Context context, Intent intent) {
//                String action = intent.getAction();
//                Log.d(TAG, "onReceive: Received action: " + action);
//                if (action != null) {
//                    if (action.equals("com.example.custom_keyboard.keyboard_java.REFRESH_THEME")) {
//                        Log.d(TAG, "onReceive: Theme change broadcast received");
//                        refreshTheme();
//                    } else {
//                        switch (action) {
//                            case ACTION_THEME_CHANGED:
//                                // Reload theme preferences and update UI
//                                Log.d(TAG, "onReceive: Theme changed, reloading preferences");
//                                preferences = new KeyboardPreferences(CustomKeyboardService.this);
//                                if (keyboardView != null) {
//                                    applyTheme();
//                                }
//                                break;
//                            case ACTION_TEMPLATES_CHANGED:
//                                // Reload templates
//                                Log.d(TAG, "onReceive: Templates changed, reloading templates");
//                                loadTemplates();
//                                // Update template popup if it's showing
//                                if (isTemplatePopupShowing && templateAdapter != null) {
//                                    templateAdapter.updateTemplates(templates);
//                                    updateNoTemplatesVisibility();
//                                }
//                                break;
//                            case ACTION_TEMPLATE_SELECTED:
//                                // Update active template
//                                Log.d(TAG, "onReceive: Template selected");
//                                String templateId = intent.getStringExtra("templateId");
//                                if (templateId != null) {
//                                    activeTemplateId = templateId;
//                                    saveActiveTemplateId();
//                                }
//                                break;
//                            case ACTION_SETTINGS_CHANGED:
//                                // Reload settings and update UI
//                                Log.d(TAG, "onReceive: Settings changed, reloading settings");
//                                loadSettings();
//                                updateKeyboardLayout();
//                                break;
//                            case ACTION_FORCE_REFRESH:
//                                // Force refresh all data and UI
//                                Log.d(TAG, "onReceive: Force refresh requested");
//                                preferences = new KeyboardPreferences(CustomKeyboardService.this);
//                                loadTemplates();
//                                loadActiveTemplateId();
//                                loadSettings();
//                                if (keyboardView != null) {
//                                    applyTheme();
//                                    updateKeyboardLayout();
//                                }
//                                break;
//                        }
//                    }
//                }
//            }
//        };
//
//        registerReceiver(receiver, filter);
//    }
//
//    @Override
//    public void onDestroy() {
//        // Hide popup if showing
//        hideTemplatePopup();
//
//        if (receiver != null) {
//            unregisterReceiver(receiver);
//        }
//        super.onDestroy();
//    }
//
//    public LinearLayout onCreateInputView() {
//        Log.d(TAG, "onCreateInputView: Creating input view");
//
//        // Create a container for the keyboard
//        LinearLayout container = new LinearLayout(this);
//        container.setLayoutParams(new LinearLayout.LayoutParams(
//                LinearLayout.LayoutParams.MATCH_PARENT,
//                LinearLayout.LayoutParams.WRAP_CONTENT
//        ));
//        container.setOrientation(LinearLayout.VERTICAL);
//
//        // Inflate all keyboard layouts
//        try {
//            int keyboardLayoutId = getResourceId("keyboard_layout", "layout");
//            int keyboardLayoutNumbersId = getResourceId("keyboard_layout_numbers", "layout");
//            int keyboardLayoutSymbolsId = getResourceId("keyboard_layout_symbols", "layout");
//
//            if (keyboardLayoutId != 0) {
//                lettersView = LayoutInflater.from(this).inflate(keyboardLayoutId, container, false);
//            } else {
//                Log.e(TAG, "onCreateInputView: Could not find keyboard_layout resource");
//                lettersView = new LinearLayout(this);
//            }
//
//            if (keyboardLayoutNumbersId != 0) {
//                numbersView = LayoutInflater.from(this).inflate(keyboardLayoutNumbersId, container, false);
//            } else {
//                Log.e(TAG, "onCreateInputView: Could not find keyboard_layout_numbers resource");
//                numbersView = new LinearLayout(this);
//            }
//
//            if (keyboardLayoutSymbolsId != 0) {
//                symbolsView = LayoutInflater.from(this).inflate(keyboardLayoutSymbolsId, container, false);
//            } else {
//                Log.e(TAG, "onCreateInputView: Could not find keyboard_layout_symbols resource");
//                symbolsView = new LinearLayout(this);
//            }
//
//            Log.d(TAG, "onCreateInputView: Layouts inflated successfully");
//        } catch (Exception e) {
//            Log.e(TAG, "onCreateInputView: Error inflating layouts", e);
//            // Fallback to just empty layouts
//            lettersView = new LinearLayout(this);
//            numbersView = new LinearLayout(this);
//            symbolsView = new LinearLayout(this);
//        }
//
//        // Set click listeners for all layouts
//        setLettersKeyClickListeners();
//        setNumbersKeyClickListeners();
//        setSymbolsKeyClickListeners();
//
//        // Apply theme to all layouts
//        applyThemeToView(lettersView);
//        applyThemeToView(numbersView);
//        applyThemeToView(symbolsView);
//
//        // Set the current view
//        keyboardView = getCurrentKeyboardView();
//
//        // Add the current keyboard view to the container
//        container.addView(keyboardView);
//
//        return container;
//    }
//
//    private View getCurrentKeyboardView() {
//        switch (currentKeyboardLayout) {
//            case KEYBOARD_NUMBERS:
//                Log.d(TAG, "getCurrentKeyboardView: Returning numbers view");
//                return numbersView;
//            case KEYBOARD_SYMBOLS:
//                Log.d(TAG, "getCurrentKeyboardView: Returning symbols view");
//                return symbolsView;
//            case KEYBOARD_LETTERS:
//            default:
//                Log.d(TAG, "getCurrentKeyboardView: Returning letters view");
//                return lettersView;
//        }
//    }
//
//    private void switchKeyboardLayout(int layout) {
//        Log.d(TAG, "switchKeyboardLayout: Switching to layout: " + layout);
//        if (currentKeyboardLayout == layout) {
//            return;
//        }
//
//        currentKeyboardLayout = layout;
//        keyboardView = getCurrentKeyboardView();
//
//        // Create a new container and add the current keyboard view
//        LinearLayout container = new LinearLayout(this);
//        container.setLayoutParams(new LinearLayout.LayoutParams(
//                LinearLayout.LayoutParams.MATCH_PARENT,
//                LinearLayout.LayoutParams.WRAP_CONTENT
//        ));
//        container.setOrientation(LinearLayout.VERTICAL);
//
//        // Apply theme to the current view
//        applyThemeToView(keyboardView);
//
//        // Add the current keyboard view to the container
//        container.addView(keyboardView);
//
//        // Set the container as the input view
//        setInputView(container);
//    }
//
//    // Helper method to get resource ID by name and type
//    private int getResourceId(String name, String type) {
//        return getResources().getIdentifier(name, type, getPackageName());
//    }
//
//    private void refreshTheme() {
//        Log.d(TAG, "refreshTheme: Refreshing theme");
//
//        // Re-initialize keyboard preferences to ensure we have the latest settings
//        preferences = new KeyboardPreferences(this);
//
//        // Apply theme to all layouts
//        applyThemeToView(lettersView);
//        applyThemeToView(numbersView);
//        applyThemeToView(symbolsView);
//
//        // Update the current view
//        View currentView = getCurrentKeyboardView();
//        // Check if the current view already has a parent and remove it if necessary
//        if (currentView.getParent() != null) {
//            ((ViewGroup) currentView.getParent()).removeView(currentView);
//        }
//
//        // Create a new container and add the current keyboard view
//        LinearLayout container = new LinearLayout(this);
//        container.setLayoutParams(new LinearLayout.LayoutParams(
//                LinearLayout.LayoutParams.MATCH_PARENT,
//                LinearLayout.LayoutParams.WRAP_CONTENT
//        ));
//        container.setOrientation(LinearLayout.VERTICAL);
//
//        // Add the current keyboard view to the container
//        container.addView(currentView);
//
//        // Set the container as the input view
//        setInputView(container);
//
//        Log.d(TAG, "refreshTheme: Theme refreshed and applied");
//    }
//
//    private void applyTheme() {
//        Log.d(TAG, "applyTheme: Applying theme to all views");
//        applyThemeToView(lettersView);
//        applyThemeToView(numbersView);
//        applyThemeToView(symbolsView);
//    }
//
//    private void applyThemeToView(View keyboardView) {
//        if (keyboardView == null) {
//            Log.e(TAG, "applyThemeToView: View is null");
//            return;
//        }
//
//        try {
//            // Ensure the view has layout parameters
//            if (keyboardView.getLayoutParams() == null) {
//                keyboardView.setLayoutParams(new LinearLayout.LayoutParams(
//                        LinearLayout.LayoutParams.MATCH_PARENT,
//                        LinearLayout.LayoutParams.WRAP_CONTENT
//                ));
//            }
//
//            // Apply background color first
//            int backgroundColor = preferences.getBackgroundColor();
//            Log.d(TAG, "applyThemeToView: Setting background color: " + backgroundColor);
//            keyboardView.setBackgroundColor(backgroundColor);
//
//            // If we have a background image, set it
//            if (preferences.hasBackgroundImage()) {
//                try {
//                    Log.d(TAG, "applyThemeToView: Setting background image");
//                    Drawable background = preferences.getBackgroundImage();
//                    if (background != null) {
//                        // Set the background image
//                        keyboardView.setBackground(background);
//
//                        // Log the dimensions of the view for debugging
//                        keyboardView.post(() -> {
//                            Log.d(TAG, "applyThemeToView: Keyboard view dimensions: " +
//                                    keyboardView.getWidth() + "x" + keyboardView.getHeight());
//                        });
//                    }
//                } catch (Exception e) {
//                    Log.e(TAG, "applyThemeToView: Error setting background image", e);
//                }
//            }
//
//            // Apply theme to all keys in the view
//            applyThemeToKeysInView(keyboardView);
//        } catch (Exception e) {
//            Log.e(TAG, "applyThemeToView: Error applying theme", e);
//        }
//    }
//
//    // Rest of your methods remain the same...
//    private void setLettersKeyClickListeners() {
//        try {
//            // Row 1: QWERTYUIOP
//            setButtonClickListener(lettersView, getResourceId("key_q", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_w", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_e", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_r", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_t", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_y", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_u", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_i", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_o", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_p", "id"));
//
//            // Row 2: ASDFGHJKL
//            setButtonClickListener(lettersView, getResourceId("key_a", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_s", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_d", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_f", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_g", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_h", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_j", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_k", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_l", "id"));
//
//            // Row 3: ZXCVBNM + Backspace
//            setButtonClickListener(lettersView, getResourceId("key_shift", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_z", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_x", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_c", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_v", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_b", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_n", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_m", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_backspace", "id"));
//
//            // Row 4: Numbers, Space, Enter, Template
//            setButtonClickListener(lettersView, getResourceId("key_numbers", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_space", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_enter", "id"));
//
//            // Try both possible template button IDs
//            setButtonClickListener(lettersView, getResourceId("key_template", "id"));
//            setButtonClickListener(lettersView, getResourceId("key_tpl", "id"));
//
//            // Also try to find the TPL button by text
//            findAndSetTPLButtonListener(lettersView);
//
//            Log.d(TAG, "setLettersKeyClickListeners: Listeners set successfully");
//        } catch (Exception e) {
//            Log.e(TAG, "setLettersKeyClickListeners: Error setting listeners", e);
//        }
//    }
//
//    private void findAndSetTPLButtonListener(View parentView) {
//        try {
//            if (parentView instanceof ViewGroup) {
//                ViewGroup viewGroup = (ViewGroup) parentView;
//                for (int i = 0; i < viewGroup.getChildCount(); i++) {
//                    View child = viewGroup.getChildAt(i);
//                    if (child instanceof Button) {
//                        Button button = (Button) child;
//                        if ("TPL".equals(button.getText().toString())) {
//                            Log.d(TAG, "findAndSetTPLButtonListener: Found TPL button by text");
//                            button.setOnClickListener(this);
//                        }
//                    } else if (child instanceof ViewGroup) {
//                        findAndSetTPLButtonListener(child);
//                    }
//                }
//            }
//        } catch (Exception e) {
//            Log.e(TAG, "findAndSetTPLButtonListener: Error finding TPL button", e);
//        }
//    }
//
//    private void setNumbersKeyClickListeners() {
//        try {
//            // Set listeners for number keys
//            for (int i = 0; i <= 9; i++) {
//                int resId = getResources().getIdentifier("key_" + i, "id", getPackageName());
//                setButtonClickListener(numbersView, resId);
//            }
//
//            // Set listeners for symbol keys in the numbers layout
//            setButtonClickListener(numbersView, getResourceId("key_at", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_hash", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_dollar_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_percent_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_ampersand_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_minus_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_plus_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_left_paren_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_right_paren_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_exclamation_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_asterisk_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_quote_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_colon_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_semicolon_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_slash_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_question_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_comma_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_period_num", "id"));
//
//            // Add listener for the ABC key
//            Button abcButton = numbersView.findViewById(getResourceId("key_abc", "id"));
//            if (abcButton != null) {
//                abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
//            }
//
//            // Add listener for the symbols key
//            Button symbolsButton = numbersView.findViewById(getResourceId("key_symbols", "id"));
//            if (symbolsButton != null) {
//                symbolsButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_SYMBOLS));
//            }
//
//            // Add listeners for space, backspace, enter
//            setButtonClickListener(numbersView, getResourceId("key_space_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_backspace_num", "id"));
//            setButtonClickListener(numbersView, getResourceId("key_enter_num", "id"));
//
//            Log.d(TAG, "setNumbersKeyClickListeners: Listeners set successfully");
//        } catch (Exception e) {
//            Log.e(TAG, "setNumbersKeyClickListeners: Error setting listeners", e);
//        }
//    }
//
//    private void setSymbolsKeyClickListeners() {
//        try {
//            // Set listeners for symbol keys
//            setButtonClickListener(symbolsView, getResourceId("key_tilde", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_grave", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_exclamation", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_at_sym", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_hash_sym", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_dollar", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_percent", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_caret", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_ampersand", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_asterisk", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_left_paren", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_right_paren", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_underscore", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_plus", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_minus", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_equals", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_left_brace", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_right_brace", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_left_bracket", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_right_bracket", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_backslash", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_pipe", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_colon", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_semicolon", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_quote", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_double_quote", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_less_than", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_greater_than", "id"));
//
//            // Add listener for the ABC key
//            Button abcButton = symbolsView.findViewById(getResourceId("key_abc_sym", "id"));
//            if (abcButton != null) {
//                abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
//            }
//
//            // Add listener for the 123 key
//            Button numbersButton = symbolsView.findViewById(getResourceId("key_123", "id"));
//            if (numbersButton != null) {
//                numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
//            }
//
//            // Add listeners for space, backspace, enter
//            setButtonClickListener(symbolsView, getResourceId("key_space_sym", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_backspace_sym", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_enter_sym", "id"));
//
//            Log.d(TAG, "setSymbolsKeyClickListeners: Listeners set successfully");
//        } catch (Exception e) {
//            Log.e(TAG, "setSymbolsKeyClickListeners: Error setting listeners", e);
//        }
//    }
//
//    private void loadTemplates() {
//        templates.clear();
//        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
//        String templatesJson = prefs.getString("templates", "[]");
//
//        try {
//            JSONArray jsonArray = new JSONArray(templatesJson);
//            Log.d(TAG, "loadTemplates: Loading " + jsonArray.length() + " templates");
//
//            for (int i = 0; i < jsonArray.length(); i++) {
//                JSONObject json = jsonArray.getJSONObject(i);
//                TemplateModel template = new TemplateModel(
//                        json.getString("id"),
//                        json.getString("name"),
//                        json.getString("description"),
//                        json.getString("created_at")
//                );
//                templates.add(template);
//                Log.d(TAG, "loadTemplates: Loaded template: " + template.name);
//            }
//            Log.d(TAG, "loadTemplates: Loaded " + templates.size() + " templates");
//        } catch (JSONException e) {
//            Log.e(TAG, "loadTemplates: Error parsing templates JSON", e);
//        }
//    }
//
//    private void loadActiveTemplateId() {
//        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
//        activeTemplateId = prefs.getString("activeTemplate", "");
//        Log.d(TAG, "loadActiveTemplateId: Active template ID: " + activeTemplateId);
//    }
//
//    private void saveActiveTemplateId() {
//        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
//        SharedPreferences.Editor editor = prefs.edit();
//        editor.putString("activeTemplate", activeTemplateId);
//        editor.apply();
//        Log.d(TAG, "saveActiveTemplateId: Saved active template ID: " + activeTemplateId);
//    }
//
//
//    private void applyBackgroundToView(View view) {
//        if (view == null) return;
//
//        // Apply theme colors
//        if (view instanceof ViewGroup) {
//            ViewGroup viewGroup = (ViewGroup) view;
//
//            // Set background color or image
//            if (preferences.hasBackgroundImage()) {
//                Drawable background = preferences.getBackgroundImage();
//                if (background != null) {
//                    viewGroup.setBackground(background);
//                }
//            } else {
//                viewGroup.setBackgroundColor(preferences.getBackgroundColor());
//            }
//
//            // Apply theme to all child views
//            for (int i = 0; i < viewGroup.getChildCount(); i++) {
//                View child = viewGroup.getChildAt(i);
//                if (child instanceof Button) {
//                    boolean isSpecial = isSpecialKey((Button) child);
//                    applyThemeToButton((Button) child, isSpecial);
//                } else if (child instanceof ViewGroup) {
//                    applyThemeToKeysInView(child);
//                }
//            }
//        }
//    }
//
//    private void applyThemeToKeysInView(View keyboardView) {
//        // Apply to all buttons in the view
//        if (keyboardView instanceof ViewGroup) {
//            ViewGroup viewGroup = (ViewGroup) keyboardView;
//            for (int i = 0; i < viewGroup.getChildCount(); i++) {
//                View child = viewGroup.getChildAt(i);
//                if (child instanceof Button) {
//                    boolean isSpecial = isSpecialKey((Button) child);
//                    applyThemeToButton((Button) child, isSpecial);
//                } else if (child instanceof ViewGroup) {
//                    applyThemeToKeysInView(child);
//                }
//            }
//        }
//    }
//
//    private boolean isSpecialKey(Button button) {
//        // Determine if this is a special key based on its ID or text
//        try {
//            String id = getResources().getResourceEntryName(button.getId());
//            return id.contains("shift") || id.contains("backspace") ||
//                    id.contains("numbers") || id.contains("symbols") ||
//                    id.contains("abc") || id.contains("enter") ||
//                    id.contains("123") || id.contains("template");
//        } catch (Exception e) {
//            return false;
//        }
//    }
//
//    private void applyThemeToButton(Button button, boolean isSpecial) {
//        try {
//            if (isSpecial) {
//                button.setBackgroundColor(preferences.getSpecialKeyColor());
//                button.setTextColor(preferences.getSpecialKeyTextColor());
//            } else {
//                button.setBackgroundColor(preferences.getKeyColor());
//                button.setTextColor(preferences.getTextColor());
//            }
//        } catch (Exception e) {
//            Log.e(TAG, "applyThemeToButton: Error applying theme to button", e);
//        }
//    }
//
//    private void setButtonClickListener(View parentView, int buttonId) {
//        try {
//            Button button = parentView.findViewById(buttonId);
//            if (button != null) {
//                button.setOnClickListener(this);
//            }
//        } catch (Exception e) {
//            Log.e(TAG, "setButtonClickListener: Error setting listener for button ID: " + buttonId, e);
//        }
//    }
//    @Override
//    public void onClick(View view) {
//        InputConnection inputConnection = getCurrentInputConnection();
//        if (inputConnection == null) return;
//
//        int id = view.getId();
//        String resourceName = "";
//        try {
//            resourceName = getResources().getResourceEntryName(id);
//            Log.d(TAG, "onClick: Button clicked with resource name: " + resourceName);
//        } catch (Exception e) {
//            Log.e(TAG, "onClick: Could not get resource name for id: " + id, e);
//        }
//
//        // Update usage statistics
//        updateKeyPressStats();
//
//        // Handle special keys
//        if (resourceName.contains("key_backspace")) {
//            inputConnection.deleteSurroundingText(1, 0);
//            return;
//        } else if (resourceName.contains("key_enter")) {
//            inputConnection.sendKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER));
//            return;
//        } else if (resourceName.contains("key_space")) {
//            inputConnection.commitText(" ", 1);
//            return;
//        } else if (resourceName.equals("key_shift")) {
//            isCapsLockOn = !isCapsLockOn;
//            updateKeyboardCase();
//            return;
//        } else if (resourceName.equals("key_numbers")) {
//            Log.d(TAG, "onClick: Switching to numbers layout");
//            switchKeyboardLayout(KEYBOARD_NUMBERS);
//            return;
//        } else if (resourceName.equals("key_symbols")) {
//            Log.d(TAG, "onClick: Switching to symbols layout");
//            switchKeyboardLayout(KEYBOARD_SYMBOLS);
//            return;
//        } else if (resourceName.contains("key_abc")) {
//            Log.d(TAG, "onClick: Switching to letters layout");
//            switchKeyboardLayout(KEYBOARD_LETTERS);
//            return;
//        } else if (resourceName.equals("key_123")) {
//            Log.d(TAG, "onClick: Switching to numbers layout");
//            switchKeyboardLayout(KEYBOARD_NUMBERS);
//            return;
//        } else if (resourceName.equals("key_template") || resourceName.equals("key_tpl")) {
//            // Show template popup instead of directly inserting
//            Log.d(TAG, "onClick: Template button clicked, showing template popup");
//            showTemplatePopup();
//            return;
//        }
//        // Handle regular keys
//        Button button = (Button) view;
//        String text = button.getText().toString();
//
//        // Check if this is the TPL button by text
//        if (text.equals("TPL")) {
//            Log.d(TAG, "onClick: TPL button clicked by text, showing template popup");
//            showTemplatePopup();
//            return;
//        }
//
//        // Apply case based on caps lock state (only for letter keys)
//        if (currentKeyboardLayout == KEYBOARD_LETTERS && !isCapsLockOn) {
//            text = text.toLowerCase();
//        }
//
//        inputConnection.commitText(text, 1);
//    }
//   // Add this method to the CustomKeyboardService class to replace the showTemplatePopup method
//    private void showTemplatePopup() {
//        Log.d(TAG, "showTemplatePopup: Attempting to show template popup");
//
//        if (isTemplatePopupShowing) {
//            Log.d(TAG, "showTemplatePopup: Popup already showing, hiding it");
//            hideTemplatePopup();
//            return;
//        }
//
//        try {
//            // Reload templates to ensure we have the latest
//            loadTemplates();
//            Log.d(TAG, "showTemplatePopup: Loaded " + templates.size() + " templates");
//
//            // Inflate the template popup layout
//            LayoutInflater inflater = LayoutInflater.from(this);
//            int templatePopupLayoutId = getResourceId("template_popup_layout", "layout");
//
//            if (templatePopupLayoutId == 0) {
//                Log.e(TAG, "showTemplatePopup: Could not find template_popup_layout resource");
//                return;
//            }
//
//            templatePopupView = inflater.inflate(templatePopupLayoutId, null);
//            Log.d(TAG, "showTemplatePopup: Inflated template popup layout");
//
//            // Find views
//            int templateListViewId = getResourceId("template_list_view", "id");
//            int noTemplatesTextId = getResourceId("no_templates_text", "id");
//
//            if (templateListViewId == 0 || noTemplatesTextId == 0) {
//                Log.e(TAG, "showTemplatePopup: Could not find required view IDs");
//                return;
//            }
//
//            ListView templateListView = templatePopupView.findViewById(templateListViewId);
//            TextView noTemplatesText = templatePopupView.findViewById(noTemplatesTextId);
//
//            if (templateListView == null || noTemplatesText == null) {
//                Log.e(TAG, "showTemplatePopup: Could not find required views");
//                return;
//            }
//
//            // Set up ListView with a simple adapter
//            templateListView.setAdapter(new TemplateListAdapter(this, templates));
//            templateListView.setOnItemClickListener((parent, view, position, id) -> {
//                TemplateModel template = templates.get(position);
//                onTemplateClick(template);
//            });
//
//            // Update visibility of "no templates" message
//            noTemplatesText.setVisibility(templates.isEmpty() ? View.VISIBLE : View.GONE);
//            templateListView.setVisibility(templates.isEmpty() ? View.GONE : View.VISIBLE);
//
//            // Create layout parameters for the popup window
//            WindowManager.LayoutParams params = new WindowManager.LayoutParams(
//                    WindowManager.LayoutParams.MATCH_PARENT,
//                    WindowManager.LayoutParams.WRAP_CONTENT,
//                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
//                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
//                    PixelFormat.TRANSLUCENT);
//
//            // Position the popup just above the keyboard
//            params.gravity = Gravity.BOTTOM;
//            params.y = 300; // Adjust this value to position properly
//
//            // Add the view to the window
//            windowManager.addView(templatePopupView, params);
//            isTemplatePopupShowing = true;
//            Log.d(TAG, "showTemplatePopup: Added popup to window manager");
//
//            // Add click listener to close button if it exists
//            View closeButton = templatePopupView.findViewById(getResourceId("btn_close", "id"));
//            if (closeButton != null) {
//                closeButton.setOnClickListener(v -> hideTemplatePopup());
//                Log.d(TAG, "showTemplatePopup: Set click listener for close button");
//            }
//
//            Log.d(TAG, "showTemplatePopup: Template popup shown with " + templates.size() + " templates");
//        } catch (Exception e) {
//            Log.e(TAG, "showTemplatePopup: Error showing template popup", e);
//        }
//    }
//
//    private void hideTemplatePopup() {
//        if (templatePopupView != null && isTemplatePopupShowing) {
//            try {
//                windowManager.removeView(templatePopupView);
//                isTemplatePopupShowing = false;
//                Log.d(TAG, "hideTemplatePopup: Template popup hidden");
//            } catch (Exception e) {
//                Log.e(TAG, "hideTemplatePopup: Error hiding template popup", e);
//            }
//        }
//    }
//
//    private void updateNoTemplatesVisibility() {
//        if (noTemplatesText != null) {
//            boolean isEmpty = templates.isEmpty();
//            Log.d(TAG, "updateNoTemplatesVisibility: Templates empty? " + isEmpty);
//            noTemplatesText.setVisibility(isEmpty ? View.VISIBLE : View.GONE);
//
//            if (templateRecyclerView != null) {
//                templateRecyclerView.setVisibility(isEmpty ? View.GONE : View.VISIBLE);
//            }
//        }
//    }
//
//    @Override
//    public void onTemplateClick(TemplateModel template) {
//        // Get input connection
//        InputConnection inputConnection = getCurrentInputConnection();
//        if (inputConnection != null) {
//            // Insert the template text
//            inputConnection.commitText(template.description, 1);
//
//            // Update template usage stats
//            SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//            SharedPreferences.Editor editor = prefs.edit();
//            long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
//            editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
//            editor.apply();
//
//            // Hide the popup
//            hideTemplatePopup();
//        }
//    }
//
//    private void updateKeyPressStats() {
//        SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//        SharedPreferences.Editor editor = prefs.edit();
//
//        // Increment total key presses
//        long totalKeyPresses = prefs.getLong("totalKeyPresses", 0);
//        editor.putLong("totalKeyPresses", totalKeyPresses + 1);
//
//        // Update last used timestamp
//        editor.putLong("lastUsed", System.currentTimeMillis());
//
//        editor.apply();
//    }
//
//    private void insertActiveTemplate(InputConnection inputConnection) {
//        if (activeTemplateId.isEmpty()) {
//            return;
//        }
//
//        // Find the active template
//        for (TemplateModel template : templates) {
//            if (template.id.equals(activeTemplateId)) {
//                inputConnection.commitText(template.description, 1);
//
//                // Update template usage stats
//                SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//                SharedPreferences.Editor editor = prefs.edit();
//                long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
//                editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
//                editor.apply();
//
//                break;
//            }
//        }
//    }
//
//
//    private void updateKeyboardCase() {
//        // Update all letter keys based on caps lock state
//        updateKeyCase(lettersView, getResourceId("key_q", "id"), "Q");
//        updateKeyCase(lettersView, getResourceId("key_w", "id"), "W");
//        updateKeyCase(lettersView, getResourceId("key_e", "id"), "E");
//        updateKeyCase(lettersView, getResourceId("key_r", "id"), "R");
//        updateKeyCase(lettersView, getResourceId("key_t", "id"), "T");
//        updateKeyCase(lettersView, getResourceId("key_y", "id"), "Y");
//        updateKeyCase(lettersView, getResourceId("key_u", "id"), "U");
//        updateKeyCase(lettersView, getResourceId("key_i", "id"), "I");
//        updateKeyCase(lettersView, getResourceId("key_o", "id"), "O");
//        updateKeyCase(lettersView, getResourceId("key_p", "id"), "P");
//        updateKeyCase(lettersView, getResourceId("key_a", "id"), "A");
//        updateKeyCase(lettersView, getResourceId("key_s", "id"), "S");
//        updateKeyCase(lettersView, getResourceId("key_d", "id"), "D");
//        updateKeyCase(lettersView, getResourceId("key_f", "id"), "F");
//        updateKeyCase(lettersView, getResourceId("key_g", "id"), "G");
//        updateKeyCase(lettersView, getResourceId("key_h", "id"), "H");
//        updateKeyCase(lettersView, getResourceId("key_j", "id"), "J");
//        updateKeyCase(lettersView, getResourceId("key_k", "id"), "K");
//        updateKeyCase(lettersView, getResourceId("key_l", "id"), "L");
//        updateKeyCase(lettersView, getResourceId("key_z", "id"), "Z");
//        updateKeyCase(lettersView, getResourceId("key_x", "id"), "X");
//        updateKeyCase(lettersView, getResourceId("key_c", "id"), "C");
//        updateKeyCase(lettersView, getResourceId("key_v", "id"), "V");
//        updateKeyCase(lettersView, getResourceId("key_b", "id"), "B");
//        updateKeyCase(lettersView, getResourceId("key_n", "id"), "N");
//        updateKeyCase(lettersView, getResourceId("key_m", "id"), "M");
//    }
//
//    private void updateKeyCase(View parentView, int keyId, String upperCaseText) {
//        try {
//            Button button = parentView.findViewById(keyId);
//            if (button != null) {
//                button.setText(isCapsLockOn ? upperCaseText : upperCaseText.toLowerCase());
//            }
//        } catch (Exception e) {
//            Log.e(TAG, "updateKeyCase: Error updating key case for ID: " + keyId, e);
//        }
//    }
//
//    private void loadSettings() {
//        SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//        String settingsJson = prefs.getString("keyboardSettings", null);
//
//        if (settingsJson != null) {
//            try {
//                JSONObject json = new JSONObject(settingsJson);
//                autoCorrect = json.optBoolean("autoCorrect", true);
//                quickPredictionInsert = json.optBoolean("quickPredictionInsert", true);
//                showNumberRow = json.optBoolean("showNumberRow", false);
//                accentedCharacters = json.optBoolean("accentedCharacters", true);
//                longPressAccents = json.optBoolean("longPressAccents", false);
//                Log.d(TAG, "loadSettings: Settings loaded - showNumberRow: " + showNumberRow);
//            } catch (JSONException e) {
//                Log.e(TAG, "loadSettings: Error parsing settings JSON", e);
//            }
//        }
//    }
//
//    private void updateKeyboardLayout() {
//        // For the number row, we'll check if the view exists in the layout
//        try {
//            // This is a safer approach than directly accessing a specific ID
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
//}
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
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.inputmethod.InputConnection;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;

import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import android.widget.ListView;

public class CustomKeyboardService extends InputMethodService implements View.OnClickListener, TemplateAdapter.TemplateClickListener {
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
    private final Handler handler = new Handler(Looper.getMainLooper());

    private List<TemplateModel> templates = new ArrayList<>();
    private String activeTemplateId = "";
    private BroadcastReceiver receiver;

    // Template popup related fields
    private View templatePopupView;
    private WindowManager windowManager;
    private boolean isTemplatePopupShowing = false;
    private RecyclerView templateRecyclerView;
    private TextView noTemplatesText;
    private TemplateAdapter templateAdapter;

    private boolean autoCorrect = true;
    private boolean quickPredictionInsert = true;
    private boolean showNumberRow = false;
    private boolean accentedCharacters = true;
    private boolean longPressAccents = false;

    @Override
    public void onCreate() {
        super.onCreate();
        Log.d(TAG, "onCreate: Initializing keyboard service");
        preferences = new KeyboardPreferences(this);
        loadTemplates();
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
        filter.addAction("com.example.custom_keyboard.keyboard_java.REFRESH_THEME");

        receiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                String action = intent.getAction();
                Log.d(TAG, "onReceive: Received action: " + action);
                if (action != null) {
                    if (action.equals("com.example.custom_keyboard.keyboard_java.REFRESH_THEME")) {
                        Log.d(TAG, "onReceive: Theme change broadcast received");
                        refreshTheme();
                    } else {
                        switch (action) {
                            case ACTION_THEME_CHANGED:
                                // Reload theme preferences and update UI
                                Log.d(TAG, "onReceive: Theme changed, reloading preferences");
                                preferences = new KeyboardPreferences(CustomKeyboardService.this);
                                if (keyboardView != null) {
                                    applyTheme();
                                }
                                break;
                            case ACTION_TEMPLATES_CHANGED:
                                // Reload templates
                                Log.d(TAG, "onReceive: Templates changed, reloading templates");
                                loadTemplates();
                                // Update template popup if it's showing
                                if (isTemplatePopupShowing && templateAdapter != null) {
                                    templateAdapter.updateTemplates(templates);
                                    updateNoTemplatesVisibility();
                                }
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
                                // Reload settings and update UI
                                Log.d(TAG, "onReceive: Settings changed, reloading settings");
                                loadSettings();
                                updateKeyboardLayout();
                                break;
                            case ACTION_FORCE_REFRESH:
                                // Force refresh all data and UI
                                Log.d(TAG, "onReceive: Force refresh requested");
                                preferences = new KeyboardPreferences(CustomKeyboardService.this);
                                loadTemplates();
                                loadActiveTemplateId();
                                loadSettings();
                                if (keyboardView != null) {
                                    applyTheme();
                                    updateKeyboardLayout();
                                }
                                break;
                        }
                    }
                }
            }
        };

        registerReceiver(receiver, filter);
    }

    @Override
    public void onDestroy() {
        // Hide popup if showing
        hideTemplatePopup();

        if (receiver != null) {
            unregisterReceiver(receiver);
        }
        super.onDestroy();
    }

    @Override
    public View onCreateInputView() {
        Log.d(TAG, "onCreateInputView: Creating input view");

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

    private void switchKeyboardLayout(int layout) {
        Log.d(TAG, "switchKeyboardLayout: Switching to layout: " + layout);
        if (currentKeyboardLayout == layout) {
            return;
        }

        currentKeyboardLayout = layout;
        keyboardView = getCurrentKeyboardView();

        // Create a new container and add the current keyboard view
        LinearLayout container = new LinearLayout(this);
        container.setLayoutParams(new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
        ));
        container.setOrientation(LinearLayout.VERTICAL);

        // Apply theme to the current view
        applyThemeToView(keyboardView);

        // Add the current keyboard view to the container
        container.addView(keyboardView);

        // Set the container as the input view
        setInputView(container);
    }

    // Helper method to get resource ID by name and type
    private int getResourceId(String name, String type) {
        return getResources().getIdentifier(name, type, getPackageName());
    }

    private void refreshTheme() {
        Log.d(TAG, "refreshTheme: Refreshing theme");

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
    }

    private void applyTheme() {
        Log.d(TAG, "applyTheme: Applying theme to all views");
        applyThemeToView(lettersView);
        applyThemeToView(numbersView);
        applyThemeToView(symbolsView);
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

    // Rest of your methods remain the same...

    private void setLettersKeyClickListeners() {
        try {
            // Row 1: QWERTYUIOP
            setButtonClickListener(lettersView, getResourceId("key_q", "id"));
            setButtonClickListener(lettersView, getResourceId("key_w", "id"));
            setButtonClickListener(lettersView, getResourceId("key_e", "id"));
            setButtonClickListener(lettersView, getResourceId("key_r", "id"));
            setButtonClickListener(lettersView, getResourceId("key_t", "id"));
            setButtonClickListener(lettersView, getResourceId("key_y", "id"));
            setButtonClickListener(lettersView, getResourceId("key_u", "id"));
            setButtonClickListener(lettersView, getResourceId("key_i", "id"));
            setButtonClickListener(lettersView, getResourceId("key_o", "id"));
            setButtonClickListener(lettersView, getResourceId("key_p", "id"));

            // Row 2: ASDFGHJKL
            setButtonClickListener(lettersView, getResourceId("key_a", "id"));
            setButtonClickListener(lettersView, getResourceId("key_s", "id"));
            setButtonClickListener(lettersView, getResourceId("key_d", "id"));
            setButtonClickListener(lettersView, getResourceId("key_f", "id"));
            setButtonClickListener(lettersView, getResourceId("key_g", "id"));
            setButtonClickListener(lettersView, getResourceId("key_h", "id"));
            setButtonClickListener(lettersView, getResourceId("key_j", "id"));
            setButtonClickListener(lettersView, getResourceId("key_k", "id"));
            setButtonClickListener(lettersView, getResourceId("key_l", "id"));

            // Row 3: ZXCVBNM + Backspace
            setButtonClickListener(lettersView, getResourceId("key_shift", "id"));
            setButtonClickListener(lettersView, getResourceId("key_z", "id"));
            setButtonClickListener(lettersView, getResourceId("key_x", "id"));
            setButtonClickListener(lettersView, getResourceId("key_c", "id"));
            setButtonClickListener(lettersView, getResourceId("key_v", "id"));
            setButtonClickListener(lettersView, getResourceId("key_b", "id"));
            setButtonClickListener(lettersView, getResourceId("key_n", "id"));
            setButtonClickListener(lettersView, getResourceId("key_m", "id"));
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
        templates.clear();
        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
        String templatesJson = prefs.getString("templates", "[]");

        try {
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
                templates.add(template);
                Log.d(TAG, "loadTemplates: Loaded template: " + template.name);
            }
            Log.d(TAG, "loadTemplates: Loaded " + templates.size() + " templates");
        } catch (JSONException e) {
            Log.e(TAG, "loadTemplates: Error parsing templates JSON", e);
        }
    }

    private void loadActiveTemplateId() {
        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
        activeTemplateId = prefs.getString("activeTemplate", "");
        Log.d(TAG, "loadActiveTemplateId: Active template ID: " + activeTemplateId);
    }

    private void saveActiveTemplateId() {
        SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
        SharedPreferences.Editor editor = prefs.edit();
        editor.putString("activeTemplate", activeTemplateId);
        editor.apply();
        Log.d(TAG, "saveActiveTemplateId: Saved active template ID: " + activeTemplateId);
    }

    private void applyBackgroundToView(View view) {
        if (view == null) return;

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
                    id.contains("123") || id.contains("template");
        } catch (Exception e) {
            return false;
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

    private void setButtonClickListener(View parentView, int buttonId) {
        try {
            Button button = parentView.findViewById(buttonId);
            if (button != null) {
                button.setOnClickListener(this);
            }
        } catch (Exception e) {
            Log.e(TAG, "setButtonClickListener: Error setting listener for button ID: " + buttonId, e);
        }
    }

    @Override
    public void onClick(View view) {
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
            inputConnection.commitText(" ", 1);
            return;
        } else if (resourceName.equals("key_shift")) {
            isCapsLockOn = !isCapsLockOn;
            updateKeyboardCase();
            return;
        } else if (resourceName.equals("key_numbers")) {
            Log.d(TAG, "onClick: Switching to numbers layout");
            switchKeyboardLayout(KEYBOARD_NUMBERS);
            return;
        } else if (resourceName.equals("key_symbols")) {
            Log.d(TAG, "onClick: Switching to symbols layout");
            switchKeyboardLayout(KEYBOARD_SYMBOLS);
            return;
        } else if (resourceName.contains("key_abc")) {
            Log.d(TAG, "onClick: Switching to letters layout");
            switchKeyboardLayout(KEYBOARD_LETTERS);
            return;
        } else if (resourceName.equals("key_123")) {
            Log.d(TAG, "onClick: Switching to numbers layout");
            switchKeyboardLayout(KEYBOARD_NUMBERS);
            return;
        } else if (resourceName.equals("key_template") || resourceName.equals("key_tpl")) {
            // Show template popup instead of directly inserting
            Log.d(TAG, "onClick: Template button clicked, showing template popup");
            showTemplatePopup();
            insertActiveTemplate(inputConnection);
            return;
        }

        // Handle regular keys
        Button button = (Button) view;
        String text = button.getText().toString();

        // Check if this is the TPL button by text
        if (text.equals("TPL")) {
            Log.d(TAG, "onClick: TPL button clicked by text, showing template popup");
            showTemplatePopup();
            return;
        }

        // Apply case based on caps lock state (only for letter keys)
        if (currentKeyboardLayout == KEYBOARD_LETTERS && !isCapsLockOn) {
            text = text.toLowerCase();
        }

        inputConnection.commitText(text, 1);
    }

// Add this method to the CustomKeyboardService class to replace the showTemplatePopup method

    private void showTemplatePopup() {
        Log.d(TAG, "showTemplatePopup: Attempting to show template popup");

        if (isTemplatePopupShowing) {
            Log.d(TAG, "showTemplatePopup: Popup already showing, hiding it");
            hideTemplatePopup();
            return;
        }

        try {
            // Reload templates to ensure we have the latest
            loadTemplates();
            Log.d(TAG, "showTemplatePopup: Loaded " + templates.size() + " templates");

            // Inflate the template popup layout
            LayoutInflater inflater = LayoutInflater.from(this);
            int templatePopupLayoutId = getResourceId("template_popup_layout", "layout");

            if (templatePopupLayoutId == 0) {
                Log.e(TAG, "showTemplatePopup: Could not find template_popup_layout resource");
                return;
            }

            templatePopupView = inflater.inflate(templatePopupLayoutId, null);
            Log.d(TAG, "showTemplatePopup: Inflated template popup layout");

            // Find views
            int templateListViewId = getResourceId("template_list_view", "id");
            int noTemplatesTextId = getResourceId("no_templates_text", "id");

            if (templateListViewId == 0 || noTemplatesTextId == 0) {
                Log.e(TAG, "showTemplatePopup: Could not find required view IDs");
                return;
            }

            ListView templateListView = templatePopupView.findViewById(templateListViewId);
            TextView noTemplatesText = templatePopupView.findViewById(noTemplatesTextId);

            if (templateListView == null || noTemplatesText == null) {
                Log.e(TAG, "showTemplatePopup: Could not find required views");
                return;
            }

            // Set up ListView with a simple adapter
            templateListView.setAdapter(new TemplateListAdapter(this, templates));
            templateListView.setOnItemClickListener((parent, view, position, id) -> {
                TemplateModel template = templates.get(position);
                onTemplateClick(template);
            });

            // Update visibility of "no templates" message
            noTemplatesText.setVisibility(templates.isEmpty() ? View.VISIBLE : View.GONE);
            templateListView.setVisibility(templates.isEmpty() ? View.GONE : View.VISIBLE);

            // Create layout parameters for the popup window
            WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                    WindowManager.LayoutParams.MATCH_PARENT,
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
                    PixelFormat.TRANSLUCENT);

            // Position the popup just above the keyboard
            params.gravity = Gravity.BOTTOM;
            params.y = 300; // Adjust this value to position properly

            // Add the view to the window
            windowManager.addView(templatePopupView, params);
            isTemplatePopupShowing = true;
            Log.d(TAG, "showTemplatePopup: Added popup to window manager");

            // Add click listener to close button if it exists
            View closeButton = templatePopupView.findViewById(getResourceId("btn_close", "id"));
            if (closeButton != null) {
                closeButton.setOnClickListener(v -> hideTemplatePopup());
                Log.d(TAG, "showTemplatePopup: Set click listener for close button");
            }

            Log.d(TAG, "showTemplatePopup: Template popup shown with " + templates.size() + " templates");
        } catch (Exception e) {
            Log.e(TAG, "showTemplatePopup: Error showing template popup", e);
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
            }
        }
    }

    private void updateNoTemplatesVisibility() {
        if (noTemplatesText != null) {
            boolean isEmpty = templates.isEmpty();
            Log.d(TAG, "updateNoTemplatesVisibility: Templates empty? " + isEmpty);
            noTemplatesText.setVisibility(isEmpty ? View.VISIBLE : View.GONE);

            if (templateRecyclerView != null) {
                templateRecyclerView.setVisibility(isEmpty ? View.GONE : View.VISIBLE);
            }
        }
    }

    @Override
    public void onTemplateClick(TemplateModel template) {
        // Get input connection
        InputConnection inputConnection = getCurrentInputConnection();
        if (inputConnection != null) {
            // Insert the template text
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
    }

    private void updateKeyboardCase() {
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
    }

    private void updateKeyCase(View parentView, int keyId, String upperCaseText) {
        try {
            Button button = parentView.findViewById(keyId);
            if (button != null) {
                button.setText(isCapsLockOn ? upperCaseText : upperCaseText.toLowerCase());
            }
        } catch (Exception e) {
            Log.e(TAG, "updateKeyCase: Error updating key case for ID: " + keyId, e);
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
                Log.d(TAG, "loadSettings: Settings loaded - showNumberRow: " + showNumberRow);
            } catch (JSONException e) {
                Log.e(TAG, "loadSettings: Error parsing settings JSON", e);
            }
        }
    }

    private void updateKeyboardLayout() {
        // For the number row, we'll check if the view exists in the layout
        try {
            // This is a safer approach than directly accessing a specific ID
            if (lettersView != null) {
                ViewGroup parent = (ViewGroup) lettersView;
                // Find the number row by its position or tag
                // This is just a placeholder - implement according to your layout
                if (parent.getChildCount() > 0) {
                    View numberRowContainer = parent.getChildAt(0); // Assuming first row is number row
                    if (numberRowContainer != null) {
                        Log.d(TAG, "updateKeyboardLayout: Setting number row visibility: " + (showNumberRow ? "VISIBLE" : "GONE"));
                        numberRowContainer.setVisibility(showNumberRow ? View.VISIBLE : View.GONE);
                    }
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "updateKeyboardLayout: Error updating keyboard layout", e);
        }
    }
}
