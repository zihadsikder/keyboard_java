///showing auto word correction row


//package com.example.custom_keyboard.keyboard_java;
//
//import java.io.BufferedReader;
//import android.content.BroadcastReceiver;
//import android.content.Context;
//import android.content.Intent;
//import android.content.IntentFilter;
//import android.graphics.PixelFormat;
//import android.graphics.Color;
//import android.graphics.drawable.Drawable;
//import android.inputmethodservice.InputMethodService;
//import android.os.Build;
//import android.os.Handler;
//import android.os.Looper;
//import android.util.Log;
//import android.view.MotionEvent;
//import android.view.Gravity;
//import android.view.KeyEvent;
//import android.view.LayoutInflater;
//import android.view.View;
//import android.view.inputmethod.EditorInfo;
//import android.view.ViewGroup;
//import android.view.WindowManager;
//import android.view.inputmethod.InputConnection;
//import android.widget.Button;
//import android.widget.GridView;
//import android.widget.LinearLayout;
//import android.widget.TextView;
//import java.io.BufferedReader;
//import java.io.IOException;
//import java.io.InputStream;
//import java.io.InputStreamReader;
//import java.util.HashMap;
//import java.util.HashSet;
//import java.util.Map;
//import java.util.Set;
//import java.util.ArrayList;
//import java.util.List;
//import java.util.concurrent.Executor;
//import java.util.concurrent.Executors;
//import android.widget.AdapterView;
//import android.provider.Settings;
//import android.content.SharedPreferences;
//import org.json.JSONArray;
//import org.json.JSONException;
//import org.json.JSONObject;
//import android.util.DisplayMetrics;
//import android.view.ViewTreeObserver;
//
//public class CustomKeyboardService extends InputMethodService implements View.OnClickListener {
//    private static final String TAG = "CustomKeyboardService";
//    public static final String ACTION_THEME_CHANGED = "com.example.custom_keyboard.keyboard_java.THEME_CHANGED";
//    public static final String ACTION_TEMPLATES_CHANGED = "com.example.custom_keyboard.keyboard_java.TEMPLATES_CHANGED";
//    public static final String ACTION_TEMPLATE_SELECTED = "com.example.custom_keyboard.keyboard_java.TEMPLATE_SELECTED";
//    public static final String ACTION_SETTINGS_CHANGED = "com.example.custom_keyboard.keyboard_java.SETTINGS_CHANGED";
//    public static final String ACTION_FORCE_REFRESH = "com.example.custom_keyboard.keyboard_java.FORCE_REFRESH";
//    private static final int KEYBOARD_LETTERS = 0;
//    private static final int KEYBOARD_NUMBERS = 1;
//    private static final int KEYBOARD_SYMBOLS = 2;
//    // Views
//    private View keyboardView;
//    private View lettersView;
//    private View numbersView;
//    private View symbolsView;
//    private LinearLayout suggestionRow;
//    private Button suggestionButton1;
//    private Button suggestionButton2;
//    private Button suggestionButton3;
//    // Current keyboard layout
//    private int currentKeyboardLayout = KEYBOARD_LETTERS;
//    private boolean isCapsLockOn = false;
//    private boolean isSymbolsShown = false;
//    // Keyboard preferences
//    private KeyboardPreferences preferences;
//    // Handler for UI updates
//    private final Handler mainHandler = new Handler(Looper.getMainLooper());
//    private final Executor backgroundExecutor = Executors.newSingleThreadExecutor();
//    private List<TemplateModel> templates = new ArrayList<>();
//    private String activeTemplateId = "";
//    private BroadcastReceiver receiver;
//    // Template popup related fields
//    private View templatePopupView;
//    private WindowManager popupWindowManager;
//    private WindowManager windowManager;
//    private boolean isTemplatePopupShowing = false;
//    private GridView templateGridView;
//    private TextView noTemplatesText;
//    private TemplateGridAdapter templateGridAdapter;
//    private boolean autoCorrect = true;
//    private boolean quickPredictionInsert = true;
//    private boolean showNumberRow = false;
//    private boolean accentedCharacters = true;
//    private boolean longPressAccents = false;
//    private String currentWord = "";
//
//    @Override
//    public void onCreate() {
//        super.onCreate();
//        Log.d(TAG, "onCreate: Initializing keyboard service");
//        try {
//            preferences = new KeyboardPreferences(this);
//            backgroundExecutor.execute(this::loadTemplates);
//            loadActiveTemplateId();
//            loadSettings();
//            windowManager = (WindowManager) getSystemService(WINDOW_SERVICE);
//            IntentFilter filter = new IntentFilter();
//            filter.addAction(ACTION_THEME_CHANGED);
//            filter.addAction(ACTION_TEMPLATES_CHANGED);
//            filter.addAction(ACTION_TEMPLATE_SELECTED);
//            filter.addAction(ACTION_SETTINGS_CHANGED);
//            filter.addAction(ACTION_FORCE_REFRESH);
//            filter.addAction("com.example.custom_keyboard.REFRESH_THEME");
//            receiver = new BroadcastReceiver() {
//                @Override
//                public void onReceive(Context context, Intent intent) {
//                    String action = intent.getAction();
//                    Log.d(TAG, "onReceive: Received action: " + action);
//                    if (action != null) {
//                        if (action.equals("com.example.custom_keyboard.REFRESH_THEME")) {
//                            Log.d(TAG, "onReceive: Theme change broadcast received");
//                            mainHandler.post(() -> refreshTheme());
//                        } else {
//                            switch (action) {
//                                case ACTION_THEME_CHANGED:
//                                    Log.d(TAG, "onReceive: Theme changed, reloading preferences");
//                                    mainHandler.post(() -> {
//                                        preferences = new KeyboardPreferences(CustomKeyboardService.this);
//                                        if (keyboardView != null) {
//                                            applyTheme();
//                                        }
//                                    });
//                                    break;
//                                case ACTION_TEMPLATES_CHANGED:
//                                    Log.d(TAG, "onReceive: Templates changed, reloading templates");
//                                    backgroundExecutor.execute(() -> {
//                                        loadTemplates();
//                                        if (isTemplatePopupShowing) {
//                                            mainHandler.post(() -> updateTemplatePopup());
//                                        }
//                                    });
//                                    break;
//                                case ACTION_TEMPLATE_SELECTED:
//                                    Log.d(TAG, "onReceive: Template selected");
//                                    String templateId = intent.getStringExtra("templateId");
//                                    if (templateId != null) {
//                                        activeTemplateId = templateId;
//                                        saveActiveTemplateId();
//                                    }
//                                    break;
//                                case ACTION_SETTINGS_CHANGED:
//                                    Log.d(TAG, "onReceive: Settings changed, reloading settings");
//                                    mainHandler.post(() -> {
//                                        loadSettings();
//                                        updateKeyboardLayout();
//                                    });
//                                    break;
//                                case ACTION_FORCE_REFRESH:
//                                    Log.d(TAG, "onReceive: Force refresh requested");
//                                    mainHandler.post(() -> {
//                                        preferences = new KeyboardPreferences(CustomKeyboardService.this);
//                                        backgroundExecutor.execute(() -> loadTemplates());
//                                        loadActiveTemplateId();
//                                        loadSettings();
//                                        if (keyboardView != null) {
//                                            applyTheme();
//                                            updateKeyboardLayout();
//                                        }
//                                    });
//                                    break;
//                            }
//                        }
//                    }
//                }
//            };
//            registerReceiver(receiver, filter);
//            Log.d(TAG, "onCreate: Keyboard service initialized successfully");
//        } catch (Exception e) {
//            Log.e(TAG, "onCreate: Error initializing keyboard service", e);
//        }
//    }
//
//    @Override
//    public void onDestroy() {
//        try {
//            if (isTemplatePopupShowing) {
//                hideTemplatePopup();
//            }
//            if (receiver != null) {
//                try {
//                    unregisterReceiver(receiver);
//                } catch (Exception e) {
//                    Log.e(TAG, "onDestroy: Error unregistering receiver", e);
//                }
//            }
//        } catch (Exception e) {
//            Log.e(TAG, "onDestroy: Error during cleanup", e);
//        }
//        super.onDestroy();
//    }
//
//    @Override
//    public void onClick(View view) {
//        try {
//            InputConnection inputConnection = getCurrentInputConnection();
//            if (inputConnection == null) return;
//            int id = view.getId();
//            String resourceName = "";
//            try {
//                resourceName = getResources().getResourceEntryName(id);
//                Log.d(TAG, "onClick: Button clicked with resource name: " + resourceName);
//            } catch (Exception e) {
//                Log.e(TAG, "onClick: Could not get resource name for id: " + id, e);
//            }
//            updateKeyPressStats();
//
//            // Handle suggestion button clicks
//            if (resourceName != null && resourceName.contains("suggestion_button")) {
//                Button button = (Button) view;
//                String suggestion = button.getText().toString();
//                if (!suggestion.isEmpty()) {
//                    // Delete the current word and insert the suggestion
//                    if (!currentWord.isEmpty()) {
//                        inputConnection.deleteSurroundingText(currentWord.length(), 0);
//                    }
//                    inputConnection.commitText(suggestion + " ", 1);
//                    currentWord = "";
//                    updateSuggestions("");
//                }
//                return;
//            }
//
//            if (resourceName.contains("key_backspace")) {
//                inputConnection.deleteSurroundingText(1, 0);
//                updateCurrentWord(inputConnection);
//                return;
//            } else if (resourceName.contains("key_enter")) {
//                inputConnection.sendKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER));
//                currentWord = "";
//                updateSuggestions("");
//                return;
//            } else if (resourceName.contains("key_space")) {
//                CharSequence textBeforeCursor = inputConnection.getTextBeforeCursor(100, 0);
//                String currentWord = "";
//                if (textBeforeCursor != null) {
//                    String[] words = textBeforeCursor.toString().split("\\s+");
//                    if (words.length > 0) {
//                        currentWord = words[words.length - 1];
//                    }
//                }
//                if (!currentWord.isEmpty()) {
//                    // userWordDatabase.addWord(currentWord); // Commented out until implemented
//                }
//                if (autoCorrect && !currentWord.isEmpty()) {
//                    String correctedWord = KeyboardUtils.autoCorrectWord(currentWord, this);
//                    if (!correctedWord.equals(currentWord) && !correctedWord.equals(" ")) {
//                        inputConnection.deleteSurroundingText(currentWord.length(), 0);
//                        inputConnection.commitText(correctedWord + " ", 1);
//                        this.currentWord = "";
//                        updateSuggestions("");
//                        return;
//                    }
//                }
//                if (quickPredictionInsert && !currentWord.isEmpty()) {
//                    String predictedWord = KeyboardUtils.getMiddlePrediction(currentWord, this);
//                    if (!predictedWord.equals(" ")) {
//                        inputConnection.deleteSurroundingText(currentWord.length(), 0);
//                        inputConnection.commitText(predictedWord + " ", 1);
//                    } else {
//                        inputConnection.commitText(" ", 1);
//                    }
//                } else {
//                    inputConnection.commitText(" ", 1);
//                }
//                this.currentWord = "";
//                updateSuggestions("");
//                return;
//            } else if (resourceName.equals("key_shift")) {
//                isCapsLockOn = !isCapsLockOn;
//                updateKeyboardCase();
//                return;
//            } else if (resourceName.equals("key_numbers")) {
//                Log.d(TAG, "onClick: Switching to numbers layout with number row");
//                switchKeyboardLayout(KEYBOARD_NUMBERS);
//                suggestionRow.setVisibility(View.GONE);
//                return;
//            } else if (resourceName.equals("key_symbols")) {
//                Log.d(TAG, "onClick: Switching to symbols layout");
//                switchKeyboardLayout(KEYBOARD_SYMBOLS);
//                suggestionRow.setVisibility(View.GONE);
//                return;
//            } else if (resourceName.equals("key_abc")) {
//                Log.d(TAG, "onClick: Switching to ABC (letters) layout");
//                switchKeyboardLayout(KEYBOARD_LETTERS);
//                suggestionRow.setVisibility(View.VISIBLE);
//                return;
//            } else if (resourceName.equals("key_123")) {
//                Log.d(TAG, "onClick: Switching to numbers layout");
//                switchKeyboardLayout(KEYBOARD_NUMBERS);
//                suggestionRow.setVisibility(View.GONE);
//                return;
//            } else if (resourceName.equals("key_template") || resourceName.equals("key_tpl")) {
//                Log.d(TAG, "onClick: Template button clicked, showing template popup");
//                showTemplatePopup();
//                return;
//            }
//            Button button = (Button) view;
//            String text = button.getText().toString();
//            if ("TPL".equals(text)) {
//                Log.d(TAG, "onClick: TPL button clicked by text, showing template popup");
//                showTemplatePopup();
//                return;
//            }
//            if (currentKeyboardLayout == KEYBOARD_LETTERS && !isCapsLockOn) {
//                text = text.toLowerCase();
//            }
//            inputConnection.commitText(text, 1);
//            updateCurrentWord(inputConnection);
//        } catch (Exception e) {
//            Log.e(TAG, "onClick: Error handling click event", e);
//        }
//    }
//
//    @Override
//    public View onCreateInputView() {
//        Log.d(TAG, "onCreateInputView: Creating input view");
//        try {
//            LinearLayout container = new LinearLayout(this);
//            container.setLayoutParams(new LinearLayout.LayoutParams(
//                    LinearLayout.LayoutParams.MATCH_PARENT,
//                    LinearLayout.LayoutParams.WRAP_CONTENT
//            ));
//            container.setOrientation(LinearLayout.VERTICAL);
//            container.setPadding(0, 0, 0, 0);
//
//            // Add suggestion row
//            suggestionRow = new LinearLayout(this);
//            suggestionRow.setLayoutParams(new LinearLayout.LayoutParams(
//                    LinearLayout.LayoutParams.MATCH_PARENT,
//                    LinearLayout.LayoutParams.WRAP_CONTENT
//            ));
//            suggestionRow.setOrientation(LinearLayout.HORIZONTAL);
//            suggestionRow.setPadding(8, 4, 8, 4);
//            suggestionRow.setBackgroundColor(Color.LTGRAY);
//
//            suggestionButton1 = new Button(this);
//            suggestionButton2 = new Button(this);
//            suggestionButton3 = new Button(this);
//
//            for (Button button : new Button[]{suggestionButton1, suggestionButton2, suggestionButton3}) {
//                LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(
//                        0, LinearLayout.LayoutParams.WRAP_CONTENT, 1.0f
//                );
//                params.setMargins(4, 0, 4, 0);
//                button.setLayoutParams(params);
//                button.setText("");
//                button.setBackgroundColor(Color.WHITE);
//                button.setTextColor(Color.BLACK);
//                button.setOnClickListener(this);
//                suggestionRow.addView(button);
//            }
//
//            suggestionButton1.setId(getResources().getIdentifier("suggestion_button1", "id", getPackageName()));
//            suggestionButton2.setId(getResources().getIdentifier("suggestion_button2", "id", getPackageName()));
//            suggestionButton3.setId(getResources().getIdentifier("suggestion_button3", "id", getPackageName()));
//
//            container.addView(suggestionRow);
//
//            try {
//                int keyboardLayoutId = getResourceId("keyboard_layout", "layout");
//                int keyboardLayoutNumbersId = getResourceId("keyboard_layout_numbers", "layout");
//                int keyboardLayoutSymbolsId = getResourceId("keyboard_layout_symbols", "layout");
//
//                if (keyboardLayoutId != 0) {
//                    lettersView = LayoutInflater.from(this).inflate(keyboardLayoutId, container, false);
//                } else {
//                    Log.e(TAG, "onCreateInputView: Could not find keyboard_layout resource");
//                    lettersView = new LinearLayout(this);
//                }
//
//                if (keyboardLayoutNumbersId != 0) {
//                    numbersView = LayoutInflater.from(this).inflate(keyboardLayoutNumbersId, container, false);
//                } else {
//                    Log.e(TAG, "onCreateInputView: Could not find keyboard_layout_numbers resource");
//                    numbersView = new LinearLayout(this);
//                }
//
//                if (keyboardLayoutSymbolsId != 0) {
//                    symbolsView = LayoutInflater.from(this).inflate(keyboardLayoutSymbolsId, container, false);
//                } else {
//                    Log.e(TAG, "onCreateInputView: Could not find keyboard_layout_symbols resource");
//                    symbolsView = new LinearLayout(this);
//                }
//
//                Log.d(TAG, "onCreateInputView: Layouts inflated successfully");
//            } catch (Exception e) {
//                Log.e(TAG, "onCreateInputView: Error inflating layouts", e);
//                lettersView = new LinearLayout(this);
//                numbersView = new LinearLayout(this);
//                symbolsView = new LinearLayout(this);
//            }
//
//            setLettersKeyClickListeners();
//            setNumbersKeyClickListeners();
//            setSymbolsKeyClickListeners();
//
//            applyThemeToView(lettersView);
//            applyThemeToView(numbersView);
//            applyThemeToView(symbolsView);
//
//            keyboardView = getCurrentKeyboardView();
//
//            if (currentKeyboardLayout != KEYBOARD_NUMBERS && showNumberRow) {
//                View numberRow = createNumberRow();
//                if (numberRow != null) {
//                    container.addView(numberRow);
//                    setNumberRowKeyClickListeners(numberRow);
//                    Log.d(TAG, "onCreateInputView: Added and configured number row");
//                }
//            }
//
//            container.addView(keyboardView);
//
//            // Initially hide suggestion row for non-letters layouts
//            suggestionRow.setVisibility(currentKeyboardLayout == KEYBOARD_LETTERS ? View.VISIBLE : View.GONE);
//
//            return container;
//        } catch (Exception e) {
//            Log.e(TAG, "onCreateInputView: Error creating input view", e);
//            LinearLayout fallbackView = new LinearLayout(this);
//            fallbackView.setLayoutParams(new LinearLayout.LayoutParams(
//                    LinearLayout.LayoutParams.MATCH_PARENT,
//                    LinearLayout.LayoutParams.WRAP_CONTENT
//            ));
//            return fallbackView;
//        }
//    }
//
//    @Override
//    public void onUpdateSelection(int oldSelStart, int oldSelEnd, int newSelStart, int newSelEnd, int candidatesStart, int candidatesEnd) {
//        super.onUpdateSelection(oldSelStart, oldSelEnd, newSelStart, newSelEnd, candidatesStart, candidatesEnd);
//        updateCurrentWord(getCurrentInputConnection());
//    }
//
//    private void updateCurrentWord(InputConnection inputConnection) {
//        if (inputConnection == null || currentKeyboardLayout != KEYBOARD_LETTERS) {
//            currentWord = "";
//            updateSuggestions("");
//            return;
//        }
//        CharSequence textBeforeCursor = inputConnection.getTextBeforeCursor(100, 0);
//        if (textBeforeCursor != null) {
//            String[] words = textBeforeCursor.toString().split("\\s+");
//            currentWord = words.length > 0 ? words[words.length - 1] : "";
//        } else {
//            currentWord = "";
//        }
//        updateSuggestions(currentWord);
//    }
//
//    private void updateSuggestions(String word) {
//        if (word.isEmpty() || currentKeyboardLayout != KEYBOARD_LETTERS) {
//            suggestionButton1.setText("");
//            suggestionButton2.setText("");
//            suggestionButton3.setText("");
//            return;
//        }
//        List<String> suggestions = KeyboardUtils.getWordSuggestions(word, this);
//        suggestionButton1.setText(suggestions.size() > 0 ? suggestions.get(0) : "");
//        suggestionButton2.setText(suggestions.size() > 1 ? suggestions.get(1) : "");
//        suggestionButton3.setText(suggestions.size() > 2 ? suggestions.get(2) : "");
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
//        try {
//            resetLayoutState();
//            if (currentKeyboardLayout == layout) {
//                return;
//            }
//            currentKeyboardLayout = layout;
//
//            LinearLayout container = new LinearLayout(this);
//            container.setLayoutParams(new LinearLayout.LayoutParams(
//                    LinearLayout.LayoutParams.MATCH_PARENT,
//                    LinearLayout.LayoutParams.WRAP_CONTENT
//            ));
//            container.setOrientation(LinearLayout.VERTICAL);
//            container.setPadding(0, 0, 0, 0);
//
//            container.addView(suggestionRow);
//
//            if (layout != KEYBOARD_NUMBERS && showNumberRow) {
//                View numberRow = createNumberRow();
//                if (numberRow != null) {
//                    container.addView(numberRow);
//                    setNumberRowKeyClickListeners(numberRow);
//                    Log.d(TAG, "switchKeyboardLayout: Added number row to container for non-numbers layout");
//                }
//            }
//
//            if (keyboardView != null && keyboardView.getParent() != null) {
//                ((ViewGroup) keyboardView.getParent()).removeView(keyboardView);
//            }
//            keyboardView = getCurrentKeyboardView();
//
//            container.addView(keyboardView);
//            applyThemeToView(container);
//            setInputView(container);
//            container.requestLayout();
//
//            suggestionRow.setVisibility(layout == KEYBOARD_LETTERS ? View.VISIBLE : View.GONE);
//            if (layout == KEYBOARD_LETTERS) {
//                updateCurrentWord(getCurrentInputConnection());
//            }
//
//            if (showNumberRow && layout == KEYBOARD_LETTERS) {
//                Button numbersButton = lettersView.findViewById(getResourceId("key_123", "id"));
//                if (numbersButton != null) {
//                    numbersButton.setOnClickListener(null);
//                    Log.d(TAG, "switchKeyboardLayout: Disabled '123' button action due to visible number row");
//                }
//            } else if (layout == KEYBOARD_LETTERS) {
//                Button numbersButton = lettersView.findViewById(getResourceId("key_123", "id"));
//                if (numbersButton != null) {
//                    numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
//                    Log.d(TAG, "switchKeyboardLayout: Re-enabled '123' button action");
//                }
//            }
//
//            Log.d(TAG, "switchKeyboardLayout: Successfully switched to layout " + layout);
//        } catch (Exception e) {
//            Log.e(TAG, "switchKeyboardLayout: Error switching layout", e);
//        }
//    }
//
//    private View createNumberRow() {
//        try {
//            int numberRowLayoutId = getResourceId("number_row", "layout");
//            if (numberRowLayoutId == 0) {
//                Log.e(TAG, "createNumberRow: Could not find number_row resource");
//                return null;
//            }
//            View numberRow = LayoutInflater.from(this).inflate(numberRowLayoutId, null);
//            setNumberRowKeyClickListeners(numberRow);
//            return numberRow;
//        } catch (Exception e) {
//            Log.e(TAG, "createNumberRow: Error creating number row", e);
//            return null;
//        }
//    }
//
//    private void setNumberRowKeyClickListeners(View numberRow) {
//        try {
//            for (int i = 0; i <= 9; i++) {
//                int resId = getResources().getIdentifier("key_" + i, "id", getPackageName());
//                setButtonClickListener(numberRow, resId);
//            }
//            Log.d(TAG, "setNumberRowKeyClickListeners: Listeners set successfully");
//        } catch (Exception e) {
//            Log.e(TAG, "setNumberRowKeyClickListeners: Error setting listeners", e);
//        }
//    }
//
//    private void setNumbersKeyClickListeners() {
//        try {
//            for (int i = 0; i <= 9; i++) {
//                int resId = getResources().getIdentifier("key_" + i, "id", getPackageName());
//                setButtonClickListener(numbersView, resId);
//            }
//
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
//            Button abcButton = numbersView.findViewById(getResourceId("key_abc", "id"));
//            if (abcButton != null) {
//                abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
//            }
//
//            Button symbolsButton = numbersView.findViewById(getResourceId("key_symbols", "id"));
//            if (symbolsButton != null) {
//                symbolsButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_SYMBOLS));
//            }
//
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
//            Button abcButton = symbolsView.findViewById(getResourceId("key_abc_sym", "id"));
//            if (abcButton != null) {
//                abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
//            }
//            Button numbersButton = symbolsView.findViewById(getResourceId("key_123", "id"));
//            if (numbersButton != null) {
//                numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
//            }
//            setButtonClickListener(symbolsView, getResourceId("key_space_sym", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_backspace_sym", "id"));
//            setButtonClickListener(symbolsView, getResourceId("key_enter_sym", "id"));
//            Log.d(TAG, "setSymbolsKeyClickListeners: Listeners set successfully");
//        } catch (Exception e) {
//            Log.e(TAG, "setSymbolsKeyClickListeners: Error setting listeners", e);
//        }
//    }
//
//    private int getResourceId(String name, String type) {
//        try {
//            return getResources().getIdentifier(name, type, getPackageName());
//            Kenneth e) {
//                Log.e(TAG, "getResourceId: Error getting resource ID for " + name, e);
//                return 0;
//            }
//        }
//
//        private void updateKeyboardLayout() {
//            try {
//                if (lettersView != null && lettersView instanceof ViewGroup) {
//                    ViewGroup parent = (ViewGroup) lettersView;
//                    if (parent.getChildCount() > 0) {
//                        View numberRowContainer = parent.getChildAt(0);
//                        if (numberRowContainer != null) {
//                            Log.d(TAG, "updateKeyboardLayout: Setting number row visibility: " + (showNumberRow ? "VISIBLE" : "GONE"));
//                            numberRowContainer.setVisibility(showNumberRow ? View.VISIBLE : View.GONE);
//                        }
//                    }
//                }
//                switchKeyboardLayout(currentKeyboardLayout);
//            } catch (Exception e) {
//                Log.e(TAG, "updateKeyboardLayout: Error updating keyboard layout", e);
//            }
//        }
//
//        private void loadSettings() {
//            try {
//                SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//                String settingsJson = prefs.getString("keyboardSettings", null);
//                if (settingsJson != null) {
//                    try {
//                        JSONObject json = new JSONObject(settingsJson);
//                        autoCorrect = json.optBoolean("autoCorrect", true);
//                        quickPredictionInsert = json.optBoolean("quickPredictionInsert", true);
//                        showNumberRow = json.optBoolean("showNumberRow", false);
//                        accentedCharacters = json.optBoolean("accentedCharacters", true);
//                        longPressAccents = json.optBoolean("longPressAccents", false);
//                        Log.d(TAG, "loadSettings: Settings loaded - showNumberRow: " + showNumberRow);
//                    } catch (JSONException e) {
//                        Log.e(TAG, "loadSettings: Error parsing settings JSON", e);
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "loadSettings: Error loading settings", e);
//            }
//        }
//
//        public static class KeyboardUtils {
//            private static final String TAG = "KeyboardUtils";
//            private static final String WORD_LIST_FILE = "word_list";
//            private static Set<String> wordSet = new HashSet<>();
//            private static Map<String, String> prefixMap = new HashMap<>();
//
//            public static void initialize(Context context) {
//                if (wordSet.isEmpty()) {
//                    loadWordList(context);
//                    buildPrefixMap();
//                }
//            }
//
//            private static void loadWordList(Context context) {
//                try (InputStream inputStream = context.getResources().openRawResource(R.raw.word_list);
//                     BufferedReader reader = new BufferedReader(new InputStreamReader(inputStream))) {
//                    String line;
//                    while ((line = reader.readLine()) != null) {
//                        String word = line.trim().toLowerCase();
//                        if (!word.isEmpty()) {
//                            wordSet.add(word);
//                        }
//                    }
//                    Log.d(TAG, "Loaded " + wordSet.size() + " words from word_list");
//                } catch (IOException e) {
//                    Log.e(TAG, "Failed to load word list", e);
//                }
//            }
//
//            private static void buildPrefixMap() {
//                for (String word : wordSet) {
//                    for (int i = 1; i <= word.length(); i++) {
//                        String prefix = word.substring(0, i);
//                        if (!prefixMap.containsKey(prefix) || word.length() < prefixMap.get(prefix).length()) {
//                            prefixMap.put(prefix, word);
//                        }
//                    }
//                }
//            }
//
//            private static int calculateLevenshteinDistance(String s1, String s2) {
//                int[][] dp = new int[s1.length() + 1][s2.length() + 1];
//                for (int i = 0; i <= s1.length(); i++) {
//                    for (int j = 0; j <= s2.length(); j++) {
//                        if (i == 0) {
//                            dp[i][j] = j;
//                        } else if (j == 0) {
//                            dp[i][j] = i;
//                        } else {
//                            dp[i][j] = s1.charAt(i - 1) == s2.charAt(j - 1)
//                                    ? dp[i - 1][j - 1]
//                                    : 1 + Math.min(Math.min(dp[i - 1][j], dp[i][j - 1]), dp[i - 1][j - 1]);
//                        }
//                    }
//                }
//                return dp[s1.length()][s2.length()];
//            }
//
//            public static String autoCorrectWord(String word, Context context) {
//                if (word == null || word.isEmpty()) {
//                    Log.d(TAG, "autoCorrectWord: Input is null or empty, returning space");
//                    return " ";
//                }
//
//                String lowerWord = word.toLowerCase();
//                Log.d(TAG, "autoCorrectWord: Processing word: " + word + " (lowercase: " + lowerWord);
//
//                if (wordSet.isEmpty()) {
//                    Log.d(TAG, "autoCorrectWord: Initializing wordSet");
//                    initialize(context);
//                }
//
//                if (wordSet.contains(lowerWord)) {
//                    Log.d(TAG, "autoCorrectWord: Exact match found, returning original word: " + word);
//                    return word;
//                }
//
//                String closestWord = null;
//                int minDistance = Integer.MAX_VALUE;
//                for (String validWord : wordSet) {
//                    int distance = calculateLevenshteinDistance(lowerWord, validWord);
//                    if (distance < minDistance) {
//                        minDistance = distance;
//                        closestWord = validWord;
//                    }
//                }
//
//                if (minDistance <= 2 && closestWord != null) {
//                    Log.d(TAG, "autoCorrectWord: Corrected " + word + " to " + closestWord + " (distance: " + minDistance + ")");
//                    return closestWord;
//                } else {
//                    Log.d(TAG, "autoCorrectWord: No close match found for " + word + ", returning space");
//                    return " ";
//                }
//            }
//
//            public static List<String> getWordSuggestions(String word, Context context) {
//                List<String> suggestions = new ArrayList<>();
//                if (word == null || word.isEmpty()) {
//                    return suggestions;
//                }
//
//                String lowerWord = word.toLowerCase();
//                if (wordSet.isEmpty()) {
//                    initialize(context);
//                }
//
//                // If the word is already correct, include it as the first suggestion
//                if (wordSet.contains(lowerWord)) {
//                    suggestions.add(word);
//                }
//
//                // Find the closest words using Levenshtein distance
//                List<WordDistance> wordDistances = new ArrayList<>();
//                for (String validWord : wordSet) {
//                    if (validWord.equals(lowerWord)) continue; // Skip the exact match
//                    int distance = calculateLevenshteinDistance(lowerWord, validWord);
//                    if (distance <= 3) { // Threshold for suggestions
//                        wordDistances.add(new WordDistance(validWord, distance));
//                    }
//                }
//
//                // Sort by distance
//                wordDistances.sort((a, b) -> Integer.compare(a.distance, b.distance));
//
//                // Add up to 3 suggestions
//                for (int i = 0; i < Math.min(3 - suggestions.size(), wordDistances.size()); i++) {
//                    suggestions.add(wordDistances.get(i).word);
//                }
//
//                // If we don't have enough suggestions, try prefix-based predictions
//                if (suggestions.size() < 3 && !prefixMap.isEmpty()) {
//                    String prediction = prefixMap.getOrDefault(lowerWord, null);
//                    if (prediction != null && prediction.startsWith(lowerWord) && !suggestions.contains(prediction)) {
//                        suggestions.add(prediction);
//                    }
//                }
//
//                // Fill remaining slots with empty strings if needed
//                while (suggestions.size() < 3) {
//                    suggestions.add("");
//                }
//
//                return suggestions;
//            }
//
//            public static String getMiddlePrediction(String currentWord, Context context) {
//                if (currentWord == null || currentWord.isEmpty()) {
//                    return " ";
//                }
//                if (prefixMap.isEmpty()) {
//                    initialize(context);
//                }
//                String lowerWord = currentWord.toLowerCase();
//                String prediction = prefixMap.\ngetOrDefault(lowerWord, " ");
//                return prediction.startsWith(lowerWord) ? prediction : " ";
//            }
//
//            private static class WordDistance {
//                String word;
//                int distance;
//
//                WordDistance(String word, int distance) {
//                    this.word = word;
//                    this.distance = distance;
//                }
//            }
//        }
//
//        private void removeAllViews(ViewGroup viewGroup) {
//            if (viewGroup != null) {
//                viewGroup.removeAllViews();
//            }
//        }
//
//        private void resetLayoutState() {
//            isCapsLockOn = false;
//            isSymbolsShown = false;
//        }
//
//        private void setLettersKeyClickListeners() {
//            try {
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_q", "id"), "q", "qQ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_w", "id"), "w", "wW");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_e", "id"), "e", "eéèêëEÉÈÊË");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_r", "id"), "r", "rR");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_t", "id"), "t", "tT");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_y", "id"), "y", "yY");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_u", "id"), "u", "uúùûüUÚÙÛÜ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_i", "id"), "i", "iíìîïIÍÌÎÏ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_o", "id"), "o", "oóòôöOÓÒÔÖ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_p", "id"), "p", "pP");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_a", "id"), "a", "aáàâäAÁÀÂÄ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_s", "id"), "s", "sS");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_d", "id"), "d", "dD");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_f", "id"), "f", "fF");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_g", "id"), "g", "gG");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_h", "id"), "h", "hH");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_j", "id"), "j", "jJ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_k", "id"), "k", "kK");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_l", "id"), "l", "lL");
//                setButtonClickListener(lettersView, getResourceId("key_shift", "id"));
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_z", "id"), "z", "zZ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_x", "id"), "x", "xX");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_c", "id"), "c", "cçCÇ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_v", "id"), "v", "vV");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_b", "id"), "b", "bB");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_n", "id"), "n", "nñNÑ");
//                setButtonClickListenerWithLongPress(lettersView, getResourceId("key_m", "id"), "m", "mM");
//                setButtonClickListener(lettersView, getResourceId("key_backspace", "id"));
//                setButtonClickListener(lettersView, getResourceId("key_numbers", "id"));
//                Button numbersButton = lettersView.findViewById(getResourceId("key_123", "id"));
//                if (numbersButton != null) {
//                    numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
//                }
//                setButtonClickListener(lettersView, getResourceId("key_space", "id"));
//                setButtonClickListener(lettersView, getResourceId("key_enter", "id"));
//                setButtonClickListener(lettersView, getResourceId("key_template", "id"));
//                setButtonClickListener(lettersView, getResourceId("key_tpl", "id"));
//                findAndSetTPLButtonListener(lettersView);
//                Log.d(TAG, "setLettersKeyClickListeners: Listeners set successfully");
//            } catch (Exception e) {
//                Log.e(TAG, "setLettersKeyClickListeners: Error setting listeners", e);
//            }
//        }
//
//        private void setButtonClickListenerWithLongPress(View parentView, int buttonId, String baseChar, String accentedChars) {
//            try {
//                if (buttonId == 0) return;
//                Button button = parentView.findViewById(buttonId);
//                if (button != null) {
//                    button.setOnClickListener(this);
//                    if (longPressAccents) {
//                        button.setOnLongClickListener(v -> {
//                            Log.d(TAG, "Long press detected on key: " + baseChar);
//                            showAccentedCharactersPopup(baseChar, accentedChars);
//                            return true;
//                        });
//                    }
//                    String resourceName = getResources().getResourceEntryName(buttonId);
//                    Log.d(TAG, "setButtonClickListenerWithLongPress: Resource name for button ID " + buttonId + " is " + resourceName);
//                    if (resourceName != null && resourceName.contains("key_backspace")) {
//                        setBackspaceLongPressListener(button);
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "setButtonClickListenerWithLongPress: Error setting listener for button ID: " + buttonId, e);
//            }
//        }
//
//        private void showAccentedCharactersPopup(String baseChar, String accentedChars) {
//            if (!isAccentedCharactersEnabled()) {
//                Log.d(TAG, "Accented characters disabled");
//                return;
//            }
//            try {
//                Log.d(TAG, "Showing accented characters popup for base char: " + baseChar);
//                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
//                    Log.w(TAG, "Overlay permission not granted, using fallback");
//                    if (accentedChars.length() > 1) {
//                        InputConnection inputConnection = getCurrentInputConnection();
//                        if (inputConnection != null) {
//                            inputConnection.commitText(String.valueOf(accentedChars.charAt(1)), 1);
//                        }
//                    }
//                    return;
//                }
//                int windowType = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ?
//                        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY : WindowManager.LayoutParams.TYPE_PHONE;
//                final WindowManager.LayoutParams params = new WindowManager.LayoutParams(
//                        WindowManager.LayoutParams.WRAP_CONTENT,
//                        WindowManager.LayoutParams.WRAP_CONTENT,
//                        windowType,
//                        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
//                        PixelFormat.TRANSLUCENT);
//                params.gravity = Gravity.CENTER;
//                LinearLayout popupLayout = new LinearLayout(this);
//                popupLayout.setOrientation(LinearLayout.HORIZONTAL);
//                popupLayout.setBackgroundColor(Color.WHITE);
//                popupLayout.setPadding(10, 10, 10, 10);
//                1036            for (char c : accentedChars.toCharArray()) {
//                    Button charButton = new Button(this);
//                    charButton.setText(String.valueOf(c));
//                    charButton.setOnClickListener(v -> {
//                        InputConnection inputConnection = getCurrentInputConnection();
//                        if (inputConnection != null) {
//                            inputConnection.commitText(String.valueOf(c), 1);
//                        }
//                        windowManager.removeView(popupLayout);
//                    });
//                    popupLayout.addView(charButton);
//                }
//                windowManager.addView(popupLayout, params);
//                new Handler(Looper.getMainLooper()).postDelayed(() -> {
//                    try {
//                        windowManager.removeView(popupLayout);
//                    } catch (Exception e) {
//                        Log.e(TAG, "showAccentedCharactersPopup: Error removing popup", e);
//                    }
//                }, 5000);
//            } catch (Exception e) {
//                Log.e(TAG, "showAccentedCharactersPopup: Error showing accented characters", e);
//                if (accentedChars.length() > 1) {
//                    InputConnection inputConnection = getCurrentInputConnection();
//                    if (inputConnection != null) {
//                        inputConnection.commitText(String.valueOf(accentedChars.charAt(1)), 1);
//                    }
//                }
//            }
//        }
//
//        private boolean isAccentedCharactersEnabled() {
//            return accentedCharacters && longPressAccents;
//        }
//
//        private void findAndSetTPLButtonListener(View parentView) {
//            try {
//                if (parentView instanceof ViewGroup) {
//                    ViewGroup viewGroup = (ViewGroup) parentView;
//                    for (int i = 0; i < viewGroup.getChildCount(); i++) {
//                        View child = viewGroup.getChildAt(i);
//                        if (child instanceof Button) {
//                            Button button = (Button) child;
//                            if ("TPL".equals(button.getText().toString())) {
//                                Log.d(TAG, "findAndSetTPLButtonListener: Found TPL button by text");
//                                button.setOnClickListener(this);
//                            }
//                        } else if (child instanceof ViewGroup) {
//                            findAndSetTPLButtonListener(child);
//                        }
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "findAndSetTPLButtonListener: Error finding TPL button", e);
//            }
//        }
//
//        private void loadTemplates() {
//            try {
//                List<TemplateModel> loadedTemplates = new ArrayList<>();
//                SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
//                String templatesJson = prefs.getString("templates", "[]");
//                JSONArray jsonArray = new JSONArray(templatesJson);
//                Log.d(TAG, "loadTemplates: Loading " + jsonArray.length() + " templates");
//                for (int i = 0; i < jsonArray.length(); i++) {
//                    JSONObject json = jsonArray.getJSONObject(i);
//                    TemplateModel template = new TemplateModel(
//                            json.getString("id"),
//                            json.getString("name"),
//                            json.getString("description"),
//                            json.getString("created_at")
//                    );
//                    loadedTemplates.add(template);
//                    Log.d(TAG, "loadTemplates: Loaded template: " + template.name);
//                }
//                mainHandler.post(() -> {
//                    templates.clear();
//                    templates.addAll(loadedTemplates);
//                    Log.d(TAG, "loadTemplates: Updated templates list with " + templates.size() + " templates");
//                });
//            } catch (JSONException e) {
//                Log.e(TAG, "loadTemplates: Error parsing templates JSON", e);
//            } catch (Exception e) {
//                Log.e(TAG, "loadTemplates: Unexpected error loading templates", e);
//            }
//        }
//
//        private void loadActiveTemplateId() {
//            try {
//                SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
//                activeTemplateId = prefs.getString("activeTemplate", "");
//                Log.d(TAG, "loadActiveTemplateId: Active template ID: " + activeTemplateId);
//            } catch (Exception e) {
//                Log.e(TAG, "loadActiveTemplateId: Error loading active template ID", e);
//                activeTemplateId = "";
//            }
//        }
//
//        private void saveActiveTemplateId() {
//            try {
//                SharedPreferences prefs = getSharedPreferences("TemplatePrefs", Context.MODE_PRIVATE);
//                SharedPreferences.Editor editor = prefs.edit();
//                editor.putString("activeTemplate", activeTemplateId);
//                editor.apply();
//                Log.d(TAG, "saveActiveTemplateId: Saved active template ID: " + activeTemplateId);
//            } catch (Exception e) {
//                Log.e(TAG, "saveActiveTemplateId: Error saving active template ID", e);
//            }
//        }
//
//        private void applyBackgroundToView(View view) {
//            if (view == null) return;
//            try {
//                if (view instanceof ViewGroup) {
//                    ViewGroup viewGroup = (ViewGroup) view;
//                    if (preferences.hasBackgroundImage()) {
//                        Drawable background = preferences.getBackgroundImage();
//                        if (background != null) {
//                            viewGroup.setBackground(background);
//                        }
//                    } else {
//                        viewGroup.setBackgroundColor(preferences.getBackgroundColor());
//                    }
//                    for (int i = 0; i < viewGroup.getChildCount(); i++) {
//                        View child = viewGroup.getChildAt(i);
//                        if (child instanceof Button) {
//                            boolean isSpecial = isSpecialKey((Button) child);
//                            applyThemeToButton((Button) child, isSpecial);
//                        } else if (child instanceof ViewGroup) {
//                            applyThemeToKeysInView(child);
//                        }
//                    }
//                } else {
//                    if (preferences.hasBackgroundImage()) {
//                        Drawable background = preferences.getBackgroundImage();
//                        if (background != null) {
//                            view.setBackground(background);
//                        }
//                    } else {
//                        view.setBackgroundColor(preferences.getBackgroundColor());
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "applyBackgroundToView: Error applying background", e);
//            }
//        }
//
//        private void applyThemeToKeysInView(View keyboardView) {
//            try {
//                if (keyboardView instanceof ViewGroup) {
//                    ViewGroup viewGroup = (ViewGroup) keyboardView;
//                    for (int i = 0; i < viewGroup.getChildCount(); i++) {
//                        View child = viewGroup.getChildAt(i);
//                        if (child instanceof Button) {
//                            boolean isSpecial = isSpecialKey((Button) child);
//                            applyThemeToButton((Button) child, isSpecial);
//                        } else if (child instanceof ViewGroup) {
//                            applyThemeToKeysInView(child);
//                        }
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "applyThemeToKeysInView: Error applying theme to keys", e);
//            }
//        }
//
//        private boolean isSpecialKey(Button button) {
//            try {
//                String id = getResources().getResourceEntryName(button.getId());
//                return id.contains("shift") || id.contains("backspace") ||
//                        id.contains("numbers") || id.contains("symbols") ||
//                        id.contains("abc") || id.contains("enter") ||
//                        id.contains("123") || id.contains("template") ||
//                        id.contains("suggestion_button");
//            } catch (Exception e) {
//                try {
//                    String text = button.getText().toString();
//                    return "TPL".equals(text);
//                } catch (Exception ex) {
//                    return false;
//                }
//            }
//        }
//
//        private void applyThemeToButton(Button button, boolean isSpecial) {
//            try {
//                if (isSpecial) {
//                    button.setBackgroundColor(preferences.getSpecialKeyColor());
//                    button.setTextColor(preferences.getSpecialKeyTextColor());
//                } else {
//                    button.setBackgroundColor(preferences.getKeyColor());
//                    button.setTextColor(preferences.getTextColor());
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "applyThemeToButton: Error applying theme to button", e);
//            }
//        }
//
//        private void setButtonClickListener(View parentView, int buttonId) {
//            try {
//                if (buttonId == 0) return;
//                Button button = parentView.findViewById(buttonId);
//                if (button != null) {
//                    button.setOnClickListener(this);
//                    String resourceName = getResources().getResourceEntryName(buttonId);
//                    Log.d(TAG, "setButtonClickListener: Resource name for button ID " + buttonId + " is " + resourceName);
//                    if (resourceName != null && resourceName.contains("key_backspace")) {
//                        setBackspaceLongPressListener(button);
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "setButtonClickListener: Error setting listener for button ID: " + buttonId, e);
//            }
//        }
//
//        private void setBackspaceLongPressListener(Button backspaceButton) {
//            final Handler handler = new Handler();
//            final Runnable backspaceRunnable = new Runnable() {
//                @Override
//                public void run() {
//                    InputConnection inputConnection = getCurrentInputConnection();
//                    if (inputConnection != null) {
//                        inputConnection.deleteSurroundingText(1, 0);
//                        handler.postDelayed(this, 50);
//                    }
//                }
//            };
//            backspaceButton.setOnLongClickListener(v -> {
//                handler.post(backspaceRunnable);
//                return true;
//            });
//            backspaceButton.setOnTouchListener((v, event) -> {
//                if (event.getAction() == MotionEvent.ACTION_UP || event.getAction() == MotionEvent.ACTION_CANCEL) {
//                    handler.removeCallbacks(backspaceRunnable);
//                    Log.d(TAG, "Backspace long press released, stopping continuous deletion");
//                }
//                return false;
//            });
//        }
//
//        private void refreshTheme() {
//            Log.d(TAG, "refreshTheme: Refreshing theme");
//            try {
//                preferences = new KeyboardPreferences(this);
//                applyThemeToView(lettersView);
//                applyThemeToView(numbersView);
//                applyThemeToView(symbolsView);
//                applyThemeToView(suggestionRow);
//                View currentView = getCurrentKeyboardView();
//                LinearLayout container = new LinearLayout(this);
//                container.setLayoutParams(new LinearLayout.LayoutParams(
//                        LinearLayout.LayoutParams.MATCH_PARENT,
//                        LinearLayout.LayoutParams.WRAP_CONTENT
//                ));
//                container.setOrientation(LinearLayout.VERTICAL);
//                container.addView(suggestionRow);
//                container.addView(currentView);
//                setInputView(container);
//                Log.d(TAG, "refreshTheme: Theme refreshed and applied");
//            } catch (Exception e) {
//                Log.e(TAG, "refreshTheme: Error refreshing theme", e);
//            }
//        }
//
//        private void applyTheme() {
//            Log.d(TAG, "applyTheme: Applying theme to all views");
//            try {
//                applyThemeToView(lettersView);
//                applyThemeToView(numbersView);
//                applyThemeToView(symbolsView);
//                applyThemeToView(suggestionRow);
//            } catch (Exception e) {
//                Log.e(TAG, "applyTheme: Error applying theme", e);
//            }
//        }
//
//        private void applyThemeToView(View keyboardView) {
//            if (keyboardView == null) {
//                Log.e(TAG, "applyThemeToView: View is null");
//                return;
//            }
//            try {
//                if (keyboardView.getLayoutParams() == null) {
//                    keyboardView.setLayoutParams(new LinearLayout.LayoutParams(
//                            LinearLayout.LayoutParams.MATCH_PARENT,
//                            LinearLayout.LayoutParams.WRAP_CONTENT
//                    ));
//                }
//                int backgroundColor = preferences.getBackgroundColor();
//                Log.d(TAG, "applyThemeToView: Setting background color: " + backgroundColor);
//                keyboardView.setBackgroundColor(backgroundColor);
//                if (preferences.hasBackgroundImage()) {
//                    try {
//                        Log.d(TAG, "applyThemeToView: Setting background image");
//                        Drawable background = preferences.getBackgroundImage();
//                        if (background != null) {
//                            keyboardView.setBackground(background);
//                            keyboardView.post(() -> {
//                                Log.d(TAG, "applyThemeToView: Keyboard view dimensions: " +
//                                        keyboardView.getWidth() + "x" + keyboardView.getHeight());
//                            });
//                        }
//                    } catch (Exception e) {
//                        Log.e(TAG, "applyThemeToView: Error setting background image", e);
//                    }
//                }
//                if (keyboardView instanceof ViewGroup) {
//                    ViewGroup viewGroup = (ViewGroup) keyboardView;
//                    for (int i = 0; i < viewGroup.getChildCount(); i++) {
//                        View child = viewGroup.getChildAt(i);
//                        if (child instanceof Button) {
//                            boolean isSpecial = isSpecialKey((Button) child);
//                            applyThemeToButton((Button) child, isSpecial);
//                        } else if (child instanceof ViewGroup) {
//                            applyThemeToKeysInView(child);
//                        }
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "applyThemeToView: Error applying theme", e);
//            }
//        }
//
//        private void showTemplatePopup() {
//            Log.d(TAG, "showTemplatePopup: Attempting to show template popup");
//
//            if (isTemplatePopupShowing) {
//                Log.d(TAG, "showTemplatePopup: Popup already showing, hiding it");
//                hideTemplatePopup();
//                return;
//            }
//
//            try {
//                int windowType;
//                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
//                    windowType = WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY;
//                } else {
//                    windowType = WindowManager.LayoutParams.TYPE_PHONE;
//                }
//
//                final WindowManager.LayoutParams params = new WindowManager.LayoutParams(
//                        WindowManager.LayoutParams.MATCH_PARENT,
//                        WindowManager.LayoutParams.WRAP_CONTENT,
//                        windowType,
//                        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
//                        PixelFormat.TRANSLUCENT);
//
//                params.gravity = Gravity.BOTTOM;
//                params.y = 0;
//
//                LayoutInflater inflater = LayoutInflater.from(this);
//                int templatePopupLayoutId = getResourceId("template_popup_layout", "layout");
//
//                if (templatePopupLayoutId == 0) {
//                    Log.e(TAG, "showTemplatePopup: Could not find template_popup_layout resource");
//                    return;
//                }
//
//                templatePopupView = inflater.inflate(templatePopupLayoutId, null);
//                Log.d(TAG, "showTemplatePopup: Inflated template popup layout");
//
//                int templateGridViewId = getResourceId("template_grid_view", "id");
//                int noTemplatesTextId = getResourceId("no_templates_text", "id");
//                int btnCloseId = getResourceId("btn_close", "id");
//
//                if (templateGridViewId == 0 || noTemplatesTextId == 0) {
//                    Log.e(TAG, "showTemplatePopup: Could not find required view IDs");
//                    return;
//                }
//
//                templateGridView = templatePopupView.findViewById(templateGridViewId);
//                noTemplatesText = templatePopupView.findViewById(noTemplatesTextId);
//                View closeButton = templatePopupView.findViewById(btnCloseId);
//
//                if (templateGridView == null || noTemplatesText == null) {
//                    Log.e(TAG, "showTemplatePopup: Could not find required views");
//                    return;
//                }
//
//                if (closeButton != null) {
//                    closeButton.setOnClickListener(v -> hideTemplatePopup());
//                    Log.d(TAG, "showTemplatePopup: Set click listener for close button");
//                }
//
//                final List<TemplateModel> templatesCopy = new ArrayList<>(templates);
//
//                templateGridAdapter = new TemplateGridAdapter(this, templatesCopy);
//                templateGridView.setAdapter(templateGridAdapter);
//
//                templateGridView.setOnItemClickListener(new AdapterView.OnItemClickListener() {
//                    @Override
//                    public void onItemClick(AdapterView<?> parent, View view, int position, long id) {
//                        if (position < templatesCopy.size()) {
//                            TemplateModel template = templatesCopy.get(position);
//                            insertTemplate(template);
//                        }
//                    }
//                });
//
//                noTemplatesText.setVisibility(templatesCopy.isEmpty() ? View.VISIBLE : View.GONE);
//                templateGridView.setVisibility(templatesCopy.isEmpty() ? View.GONE : View.VISIBLE);
//
//                windowManager.addView(templatePopupView, params);
//                isTemplatePopupShowing = true;
//                Log.d(TAG, "showTemplatePopup: Added popup to window manager");
//
//                Log.d(TAG, "showTemplatePopup: Template popup shown with " + templatesCopy.size() + " templates");
//            } catch (Exception e) {
//                Log.e(TAG, "showTemplatePopup: Error showing template popup", e);
//                if (templatePopupView != null && isTemplatePopupShowing) {
//                    try {
//                        windowManager.removeView(templatePopupView);
//                    } catch (Exception ex) {
//                        Log.e(TAG, "showTemplatePopup: Error cleaning up after failure", ex);
//                    }
//                    isTemplatePopupShowing = false;
//                }
//            }
//        }
//
//        private void updateTemplatePopup() {
//            if (!isTemplatePopupShowing || templateGridAdapter == null || templateGridView == null) {
//                return;
//            }
//            try {
//                final List<TemplateModel> templatesCopy = new ArrayList<>(templates);
//                templateGridAdapter = new TemplateGridAdapter(this, templatesCopy);
//                templateGridView.setAdapter(templateGridAdapter);
//                if (noTemplatesText != null) {
//                    noTemplatesText.setVisibility(templatesCopy.isEmpty() ? View.VISIBLE : View.GONE);
//                    templateGridView.setVisibility(templatesCopy.isEmpty() ? View.GONE : View.VISIBLE);
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "updateTemplatePopup: Error updating template popup", e);
//            }
//        }
//
//        private void hideTemplatePopup() {
//            if (templatePopupView != null && isTemplatePopupShowing) {
//                try {
//                    windowManager.removeView(templatePopupView);
//                    isTemplatePopupShowing = false;
//                    Log.d(TAG, "hideTemplatePopup: Template popup hidden");
//                } catch (Exception e) {
//                    Log.e(TAG, "hideTemplatePopup: Error hiding template popup", e);
//                    isTemplatePopupShowing = false;
//                }
//            }
//        }
//
//        private void insertTemplate(TemplateModel template) {
//            try {
//                InputConnection inputConnection = getCurrentInputConnection();
//                if (inputConnection != null) {
//                    inputConnection.commitText(template.description, 1);
//                    SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//                    SharedPreferences.Editor editor = prefs.edit();
//                    long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
//                    editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
//                    editor.apply();
//                    hideTemplatePopup();
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "insertTemplate: Error inserting template", e);
//            }
//        }
//
//        private void updateKeyPressStats() {
//            try {
//                SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//                SharedPreferences.Editor editor = prefs.edit();
//                long totalKeyPresses = prefs.getLong("totalKeyPresses", 0);
//                editor.putLong("totalKeyPresses", totalKeyPresses + 1);
//                editor.putLong("lastUsed", System.currentTimeMillis());
//                editor.apply();
//            } catch (Exception e) {
//                Log.e(TAG, "updateKeyPressStats: Error updating key press stats", e);
//            }
//        }
//
//        private void insertActiveTemplate(InputConnection inputConnection) {
//            if (activeTemplateId.isEmpty() || inputConnection == null) {
//                return;
//            }
//            try {
//                for (TemplateModel template : templates) {
//                    if (template.id.equals(activeTemplateId)) {
//                        inputConnection.commitText(template.description, 1);
//                        SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
//                        SharedPreferences.Editor editor = prefs.edit();
//                        long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
//                        editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
//                        editor.apply();
//                        break;
//                    }
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "insertActiveTemplate: Error inserting active template", e);
//            }
//        }
//
//        private void updateKeyboardCase() {
//            try {
//                updateKeyCase(lettersView, getResourceId("key_q", "id"), "Q");
//                updateKeyCase(lettersView, getResourceId("key_w", "id"), "W");
//                updateKeyCase(lettersView, getResourceId("key_e", "id"), "E");
//                updateKeyCase(lettersView, getResourceId("key_r", "id"), "R");
//                updateKeyCase(lettersView, getResourceId("key_t", "id"), "T");
//                updateKeyCase(lettersView, getResourceId("key_y", "id"), "Y");
//                updateKeyCase(lettersView, getResourceId("key_u", "id"), "U");
//                updateKeyCase(lettersView, getResourceId("key_i", "id"), "I");
//                updateKeyCase(lettersView, getResourceId("key_o", "id"), "O");
//                updateKeyCase(lettersView, getResourceId("key_p", "id"), "P");
//                updateKeyCase(lettersView, getResourceId("key_a", "id"), "A");
//                updateKeyCase(lettersView, getResourceId("key_s", "id"), "S");
//                updateKeyCase(lettersView, getResourceId("key_d", "id"), "D");
//                updateKeyCase(lettersView, getResourceId("key_f", "id"), "F");
//                updateKeyCase(lettersView, getResourceId("key_g", "id"), "G");
//                updateKeyCase(lettersView, getResourceId("key_h", "id"), "H");
//                updateKeyCase(lettersView, getResourceId("key_j", "id"), "J");
//                updateKeyCase(lettersView, getResourceId("key_k", "id"), "K");
//                updateKeyCase(lettersView, getResourceId("key_l", "id"), "L");
//                updateKeyCase(lettersView, getResourceId("key_z", "id"), "Z");
//                updateKeyCase(lettersView, getResourceId("key_x", "id"), "X");
//                updateKeyCase(lettersView, getResourceId("key_c", "id"), "C");
//                updateKeyCase(lettersView, getResourceId("key_v", "id"), "V");
//                updateKeyCase(lettersView, getResourceId("key_b", "id"), "B");
//                updateKeyCase(lettersView, getResourceId("key_n", "id"), "N");
//                updateKeyCase(lettersView, getResourceId("key_m", "id"), "M");
//            } catch (Exception e) {
//                Log.e(TAG, "updateKeyboardCase: Error updating keyboard case", e);
//            }
//        }
//
//        private void updateKeyCase(View parentView, int keyId, String upperCaseText) {
//            try {
//                if (keyId == 0) return;
//                Button button = parentView.findViewById(keyId);
//                if (button != null) {
//                    button.setText(isCapsLockOn ? upperCaseText : upperCaseText.toLowerCase());
//                }
//            } catch (Exception e) {
//                Log.e(TAG, "updateKeyCase: Error updating key case for ID: " + keyId, e);
//            }
//        }
//    }
//
//
//
//
//
//
//




package com.example.custom_keyboard.keyboard_java;

import java.io.BufferedReader;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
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
import android.widget.Button;
import android.widget.GridView;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;
import android.widget.AdapterView;
import android.provider.Settings;
import android.content.SharedPreferences;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;
import android.util.DisplayMetrics;
import android.view.ViewTreeObserver;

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
    private WindowManager popupWindowManager;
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
            backgroundExecutor.execute(this::loadTemplates);
            loadActiveTemplateId();
            loadSettings();
            windowManager = (WindowManager) getSystemService(WINDOW_SERVICE);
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
                                    Log.d(TAG, "onReceive: Theme changed, reloading preferences");
                                    mainHandler.post(() -> {
                                        preferences = new KeyboardPreferences(CustomKeyboardService.this);
                                        if (keyboardView != null) {
                                            applyTheme();
                                        }
                                    });
                                    break;
                                case ACTION_TEMPLATES_CHANGED:
                                    Log.d(TAG, "onReceive: Templates changed, reloading templates");
                                    backgroundExecutor.execute(() -> {
                                        loadTemplates();
                                        if (isTemplatePopupShowing) {
                                            mainHandler.post(() -> updateTemplatePopup());
                                        }
                                    });
                                    break;
                                case ACTION_TEMPLATE_SELECTED:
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
                                        updateKeyboardLayout();
                                    });
                                    break;
                                case ACTION_FORCE_REFRESH:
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
            updateKeyPressStats();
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
                if (!currentWord.isEmpty()) {
                    // userWordDatabase.addWord(currentWord); // Commented out until implemented
                }
                if (autoCorrect && !currentWord.isEmpty()) {
                    String correctedWord = KeyboardUtils.autoCorrectWord(currentWord, this);
                    if (!correctedWord.equals(currentWord)) {
                        inputConnection.deleteSurroundingText(currentWord.length(), 0);
                        inputConnection.commitText(correctedWord + " ", 1);
                        return;
                    }
                }
                if (quickPredictionInsert && !currentWord.isEmpty()) {
                    String predictedWord = KeyboardUtils.getMiddlePrediction(currentWord, this);
                    inputConnection.deleteSurroundingText(currentWord.length(), 0);
                    inputConnection.commitText(predictedWord + " ", 1);
                } else {
                    inputConnection.commitText(" ", 1);
                }
                return;
            } else if (resourceName.equals("key_shift")) {
                isCapsLockOn = !isCapsLockOn;
                updateKeyboardCase();
                return;
            } else if (resourceName.equals("key_numbers")) {
                Log.d(TAG, "onClick: Switching to numbers layout with number row");
                switchKeyboardLayout(KEYBOARD_NUMBERS); // Always show number row when 123 is pressed
                return;

            } else if (resourceName.equals("key_symbols")) {
                Log.d(TAG, "onClick: Switching to symbols layout");
                switchKeyboardLayout(KEYBOARD_SYMBOLS);
                return;
            } else if (resourceName.equals("key_abc")) {
                Log.d(TAG, "onClick: Switching to ABC (letters) layout");
                switchKeyboardLayout(KEYBOARD_LETTERS);
                return;
            }else if (resourceName.equals("key_123")) {
                Log.d(TAG, "onClick: Switching to numbers layout");
                switchKeyboardLayout(KEYBOARD_NUMBERS);
                return;
            } else if (resourceName.equals("key_template") || resourceName.equals("key_tpl")) {
                Log.d(TAG, "onClick: Template button clicked, showing template popup");
                showTemplatePopup();
                return;
            }
            Button button = (Button) view;
            String text = button.getText().toString();
            if ("TPL".equals(text)) {
                Log.d(TAG, "onClick: TPL button clicked by text, showing template popup");
                showTemplatePopup();
                return;
            }
            if (currentKeyboardLayout == KEYBOARD_LETTERS && !isCapsLockOn) {
                text = text.toLowerCase();
            }
            inputConnection.commitText(text, 1);
        } catch (Exception e) {
            Log.e(TAG, "onClick: Error handling click event", e);
        }
    }
    @Override
    public View onCreateInputView() {
        Log.d(TAG, "onCreateInputView: Creating input view");
        try {
            LinearLayout container = new LinearLayout(this);
            container.setLayoutParams(new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT // Ensure height wraps content
            ));
            container.setOrientation(LinearLayout.VERTICAL);
            container.setPadding(0, 0, 0, 0); // Remove any default padding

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

            // Add number row only for non-numbers layouts if showNumberRow is true
            if (currentKeyboardLayout != KEYBOARD_NUMBERS && showNumberRow) {
                View numberRow = createNumberRow();
                if (numberRow != null) {
                    container.addView(numberRow);
                    // Ensure all number keys have listeners
                    setNumberRowKeyClickListeners(numberRow);
                    Log.d(TAG, "onCreateInputView: Added and configured number row");
                }
            }

            container.addView(keyboardView);

            return container;
        } catch (Exception e) {
            Log.e(TAG, "onCreateInputView: Error creating input view", e);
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
    private void switchKeyboardLayout(int layout) {
        Log.d(TAG, "switchKeyboardLayout: Switching to layout: " + layout);
        try {
            resetLayoutState();
            if (currentKeyboardLayout == layout) {
                return;
            }
            currentKeyboardLayout = layout;

            // Create a new container for the layout
            LinearLayout container = new LinearLayout(this);
            container.setLayoutParams(new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT // Ensure height wraps content
            ));
            container.setOrientation(LinearLayout.VERTICAL);
            container.setPadding(0, 0, 0, 0); // Remove any default padding

            // Add number row only for non-numbers layouts if showNumberRow is true
            if (layout != KEYBOARD_NUMBERS && showNumberRow) {
                View numberRow = createNumberRow();
                if (numberRow != null) {
                    container.addView(numberRow);
                    setNumberRowKeyClickListeners(numberRow); // Ensure click listeners are set
                    Log.d(TAG, "switchKeyboardLayout: Added number row to container for non-numbers layout");
                }
            }

            // Remove the current keyboard view from its parent if it exists
            if (keyboardView != null && keyboardView.getParent() != null) {
                ((ViewGroup) keyboardView.getParent()).removeView(keyboardView);
            }
            keyboardView = getCurrentKeyboardView();

            container.addView(keyboardView);
            applyThemeToView(container);
            setInputView(container);
            container.requestLayout();

            // Disable "123" button action if number row is already visible
            if (showNumberRow && layout == KEYBOARD_LETTERS) {
                Button numbersButton = lettersView.findViewById(getResourceId("key_123", "id"));
                if (numbersButton != null) {
                    numbersButton.setOnClickListener(null); // Disable the switch to numbers layout
                    Log.d(TAG, "switchKeyboardLayout: Disabled '123' button action due to visible number row");
                }
            } else if (layout == KEYBOARD_LETTERS) {
                // Re-enable "123" button action if number row is not visible
                Button numbersButton = lettersView.findViewById(getResourceId("key_123", "id"));
                if (numbersButton != null) {
                    numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
                    Log.d(TAG, "switchKeyboardLayout: Re-enabled '123' button action");
                }
            }

            Log.d(TAG, "switchKeyboardLayout: Successfully switched to layout " + layout);
        } catch (Exception e) {
            Log.e(TAG, "switchKeyboardLayout: Error switching layout", e);
        }
    }
    private View createNumberRow() {
        try {
            int numberRowLayoutId = getResourceId("number_row", "layout");
            if (numberRowLayoutId == 0) {
                Log.e(TAG, "createNumberRow: Could not find number_row resource");
                return null;
            }
            View numberRow = LayoutInflater.from(this).inflate(numberRowLayoutId, null);
            setNumberRowKeyClickListeners(numberRow);
            return numberRow;
        } catch (Exception e) {
            Log.e(TAG, "createNumberRow: Error creating number row", e);
            return null;
        }
    }
    private void setNumberRowKeyClickListeners(View numberRow) {
        try {
            for (int i = 0; i <= 9; i++) {
                int resId = getResources().getIdentifier("key_" + i, "id", getPackageName());
                setButtonClickListener(numberRow, resId);
            }
            Log.d(TAG, "setNumberRowKeyClickListeners: Listeners set successfully");
        } catch (Exception e) {
            Log.e(TAG, "setNumberRowKeyClickListeners: Error setting listeners", e);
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
            Button abcButton = symbolsView.findViewById(getResourceId("key_abc_sym", "id"));
            if (abcButton != null) {
                abcButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_LETTERS));
            }
            Button numbersButton = symbolsView.findViewById(getResourceId("key_123", "id"));
            if (numbersButton != null) {
                numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
            }
            setButtonClickListener(symbolsView, getResourceId("key_space_sym", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_backspace_sym", "id"));
            setButtonClickListener(symbolsView, getResourceId("key_enter_sym", "id"));
            Log.d(TAG, "setSymbolsKeyClickListeners: Listeners set successfully");
        } catch (Exception e) {
            Log.e(TAG, "setSymbolsKeyClickListeners: Error setting listeners", e);
        }
    }
    private int getResourceId(String name, String type) {
        try {
            return getResources().getIdentifier(name, type, getPackageName());
        } catch (Exception e) {
            Log.e(TAG, "getResourceId: Error getting resource ID for " + name, e);
            return 0;
        }
    }
    private void updateKeyboardLayout() {
        try {
            if (lettersView != null && lettersView instanceof ViewGroup) {
                ViewGroup parent = (ViewGroup) lettersView;
                if (parent.getChildCount() > 0) {
                    View numberRowContainer = parent.getChildAt(0);
                    if (numberRowContainer != null) {
                        Log.d(TAG, "updateKeyboardLayout: Setting number row visibility: " + (showNumberRow ? "VISIBLE" : "GONE"));
                        numberRowContainer.setVisibility(showNumberRow ? View.VISIBLE : View.GONE);
                    }
                }
            }
            switchKeyboardLayout(currentKeyboardLayout);
        } catch (Exception e) {
            Log.e(TAG, "updateKeyboardLayout: Error updating keyboard layout", e);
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
    public static class KeyboardUtils {
        private static final String TAG = "KeyboardUtils";
        private static final String WORD_LIST_FILE = "word_list";
        private static Set<String> wordSet = new HashSet<>();
        private static Map<String, String> prefixMap = new HashMap<>();

        public static void initialize(Context context) {
            if (wordSet.isEmpty()) {
                loadWordList(context);
                buildPrefixMap();
            }
        }

        private static void loadWordList(Context context) {
            try (InputStream inputStream = context.getResources().openRawResource(R.raw.word_list);
                 BufferedReader reader = new BufferedReader(new InputStreamReader(inputStream))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    String word = line.trim().toLowerCase();
                    if (!word.isEmpty()) {
                        wordSet.add(word);
                    }
                }
                Log.d(TAG, "Loaded " + wordSet.size() + " words from word_list");
            } catch (IOException e) {
                Log.e(TAG, "Failed to load word list", e);
            }
        }

        private static void buildPrefixMap() {
            for (String word : wordSet) {
                for (int i = 1; i <= word.length(); i++) {
                    String prefix = word.substring(0, i);
                    if (!prefixMap.containsKey(prefix) || word.length() < prefixMap.get(prefix).length()) {
                        prefixMap.put(prefix, word);
                    }
                }
            }
        }

        private static int calculateLevenshteinDistance(String s1, String s2) {
            int[][] dp = new int[s1.length() + 1][s2.length() + 1];
            for (int i = 0; i <= s1.length(); i++) {
                for (int j = 0; j <= s2.length(); j++) {
                    if (i == 0) {
                        dp[i][j] = j;
                    } else if (j == 0) {
                        dp[i][j] = i;
                    } else {
                        dp[i][j] = s1.charAt(i - 1) == s2.charAt(j - 1)
                                ? dp[i - 1][j - 1]
                                : 1 + Math.min(Math.min(dp[i - 1][j], dp[i][j - 1]), dp[i - 1][j - 1]);
                    }
                }
            }
            return dp[s1.length()][s2.length()];
        }

//        public static String autoCorrectWord(String word, Context context) {
//            if (word == null || word.isEmpty()) return word;
//            String lowerWord = word.toLowerCase();
//            if (wordSet.isEmpty()) {
//                initialize(context);
//            }
//            if (wordSet.contains(lowerWord)) {
//                return word;
//            }
//            String closestWord = lowerWord;
//            int minDistance = Integer.MAX_VALUE;
//            for (String validWord : wordSet) {
//                int distance = calculateLevenshteinDistance(lowerWord, validWord);
//                if (distance < minDistance) {
//                    minDistance = distance;
//                    closestWord = validWord;
//                }
//            }
//            return minDistance <= 2 ? closestWord : word;
//        }
public static String autoCorrectWord(String word, Context context) {
    // Return a space for null or empty input, per your requirement
    if (word == null || word.isEmpty()) {
        Log.d(TAG, "autoCorrectWord: Input is null or empty, returning space");
        return " ";
    }

    // Convert to lowercase for comparison
    String lowerWord = word.toLowerCase();
    Log.d(TAG, "autoCorrectWord: Processing word: " + word + " (lowercase: " + lowerWord);

    // Ensure wordSet is initialized
    if (wordSet.isEmpty()) {
        Log.d(TAG, "autoCorrectWord: Initializing wordSet");
        initialize(context);
    }

    // Check for exact match (case-insensitive)
    if (wordSet.contains(lowerWord)) {
        Log.d(TAG, "autoCorrectWord: Exact match found, returning original word: " + word);
        return word;
    }

    // Find closest word using Levenshtein distance
    String closestWord = null;
    int minDistance = Integer.MAX_VALUE;
    for (String validWord : wordSet) {
        int distance = calculateLevenshteinDistance(lowerWord, validWord);
        if (distance < minDistance) {
            minDistance = distance;
            closestWord = validWord;
        }
    }

    // Return the closest word if within threshold, otherwise a space
    if (minDistance <= 2 && closestWord != null) {
        Log.d(TAG, "autoCorrectWord: Corrected " + word + " to " + closestWord + " (distance: " + minDistance + ")");
        return closestWord;
    } else {
        Log.d(TAG, "autoCorrectWord: No close match found for " + word + ", returning space");
        return " ";
    }
}

        public static String getMiddlePrediction(String currentWord, Context context) {
            if (currentWord == null || currentWord.isEmpty()) {
                return " "; // Return space for null or empty input
            }
            if (prefixMap.isEmpty()) {
                initialize(context);
            }
            String lowerWord = currentWord.toLowerCase();
            String prediction = prefixMap.getOrDefault(lowerWord, " "); // Return space if no prediction found
            return prediction.startsWith(lowerWord) ? prediction : " "; // Return space if prediction doesn't start with currentWord
        }
    }
    private void removeAllViews(ViewGroup viewGroup) {
        if (viewGroup != null) {
            viewGroup.removeAllViews();
        }
    }
    private void resetLayoutState() {
        isCapsLockOn = false;
        isSymbolsShown = false;
    }
    private void setLettersKeyClickListeners() {
        try {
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
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_a", "id"), "a", "aáàâäAÁÀÂÄ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_s", "id"), "s", "sS");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_d", "id"), "d", "dD");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_f", "id"), "f", "fF");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_g", "id"), "g", "gG");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_h", "id"), "h", "hH");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_j", "id"), "j", "jJ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_k", "id"), "k", "kK");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_l", "id"), "l", "lL");
            setButtonClickListener(lettersView, getResourceId("key_shift", "id"));
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_z", "id"), "z", "zZ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_x", "id"), "x", "xX");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_c", "id"), "c", "cçCÇ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_v", "id"), "v", "vV");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_b", "id"), "b", "bB");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_n", "id"), "n", "nñNÑ");
            setButtonClickListenerWithLongPress(lettersView, getResourceId("key_m", "id"), "m", "mM");
            setButtonClickListener(lettersView, getResourceId("key_backspace", "id"));
            setButtonClickListener(lettersView, getResourceId("key_numbers", "id"));
            Button numbersButton = lettersView.findViewById(getResourceId("key_123", "id"));
            if (numbersButton != null) {
                numbersButton.setOnClickListener(v -> switchKeyboardLayout(KEYBOARD_NUMBERS));
            }
            setButtonClickListener(lettersView, getResourceId("key_space", "id"));
            setButtonClickListener(lettersView, getResourceId("key_enter", "id"));
            setButtonClickListener(lettersView, getResourceId("key_template", "id"));
            setButtonClickListener(lettersView, getResourceId("key_tpl", "id"));
            findAndSetTPLButtonListener(lettersView);
            Log.d(TAG, "setLettersKeyClickListeners: Listeners set successfully");
        } catch (Exception e) {
            Log.e(TAG, "setLettersKeyClickListeners: Error setting listeners", e);
        }
    }
    private void setButtonClickListenerWithLongPress(View parentView, int buttonId, String baseChar, String accentedChars) {
        try {
            if (buttonId == 0) return;
            Button button = parentView.findViewById(buttonId);
            if (button != null) {
                button.setOnClickListener(this);
                if (longPressAccents) {
                    button.setOnLongClickListener(v -> {
                        Log.d(TAG, "Long press detected on key: " + baseChar);
                        showAccentedCharactersPopup(baseChar, accentedChars);
                        return true;
                    });
                }
                String resourceName = getResources().getResourceEntryName(buttonId);
                Log.d(TAG, "setButtonClickListenerWithLongPress: Resource name for button ID " + buttonId + " is " + resourceName);
                if (resourceName != null && resourceName.contains("key_backspace")) {
                    setBackspaceLongPressListener(button);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "setButtonClickListenerWithLongPress: Error setting listener for button ID: " + buttonId, e);
        }
    }
    private void showAccentedCharactersPopup(String baseChar, String accentedChars) {
        if (!isAccentedCharactersEnabled()) {
            Log.d(TAG, "Accented characters disabled");
            return;
        }
        try {
            Log.d(TAG, "Showing accented characters popup for base char: " + baseChar);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
                Log.w(TAG, "Overlay permission not granted, using fallback");
                if (accentedChars.length() > 1) {
                    InputConnection inputConnection = getCurrentInputConnection();
                    if (inputConnection != null) {
                        inputConnection.commitText(String.valueOf(accentedChars.charAt(1)), 1);
                    }
                }
                return;
            }
            int windowType = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ?
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY : WindowManager.LayoutParams.TYPE_PHONE;
            final WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    windowType,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
                    PixelFormat.TRANSLUCENT);
            params.gravity = Gravity.CENTER;
            LinearLayout popupLayout = new LinearLayout(this);
            popupLayout.setOrientation(LinearLayout.HORIZONTAL);
            popupLayout.setBackgroundColor(Color.WHITE);
            popupLayout.setPadding(10, 10, 10, 10);
            for (char c : accentedChars.toCharArray()) {
                Button charButton = new Button(this);
                charButton.setText(String.valueOf(c));
                charButton.setOnClickListener(v -> {
                    InputConnection inputConnection = getCurrentInputConnection();
                    if (inputConnection != null) {
                        inputConnection.commitText(String.valueOf(c), 1);
                    }
                    windowManager.removeView(popupLayout);
                });
                popupLayout.addView(charButton);
            }
            windowManager.addView(popupLayout, params);
            new Handler(Looper.getMainLooper()).postDelayed(() -> {
                try {
                    windowManager.removeView(popupLayout);
                } catch (Exception e) {
                    Log.e(TAG, "showAccentedCharactersPopup: Error removing popup", e);
                }
            }, 5000);
        } catch (Exception e) {
            Log.e(TAG, "showAccentedCharactersPopup: Error showing accented characters", e);
            if (accentedChars.length() > 1) {
                InputConnection inputConnection = getCurrentInputConnection();
                if (inputConnection != null) {
                    inputConnection.commitText(String.valueOf(accentedChars.charAt(1)), 1);
                }
            }
        }
    }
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
            if (view instanceof ViewGroup) {
                ViewGroup viewGroup = (ViewGroup) view;
                if (preferences.hasBackgroundImage()) {
                    Drawable background = preferences.getBackgroundImage();
                    if (background != null) {
                        viewGroup.setBackground(background);
                    }
                } else {
                    viewGroup.setBackgroundColor(preferences.getBackgroundColor());
                }
                for (int i = 0; i < viewGroup.getChildCount(); i++) {
                    View child = viewGroup.getChildAt(i);
                    if (child instanceof Button) {
                        boolean isSpecial = isSpecialKey((Button) child);
                        applyThemeToButton((Button) child, isSpecial);
                    } else if (child instanceof ViewGroup) {
                        applyThemeToKeysInView(child);
                    }
                }
            } else {
                if (preferences.hasBackgroundImage()) {
                    Drawable background = preferences.getBackgroundImage();
                    if (background != null) {
                        view.setBackground(background);
                    }
                } else {
                    view.setBackgroundColor(preferences.getBackgroundColor());
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "applyBackgroundToView: Error applying background", e);
        }
    }
    private void applyThemeToKeysInView(View keyboardView) {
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
        try {
            String id = getResources().getResourceEntryName(button.getId());
            return id.contains("shift") || id.contains("backspace") ||
                    id.contains("numbers") || id.contains("symbols") ||
                    id.contains("abc") || id.contains("enter") ||
                    id.contains("123") || id.contains("template");
        } catch (Exception e) {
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
    private void setButtonClickListener(View parentView, int buttonId) {
        try {
            if (buttonId == 0) return;
            Button button = parentView.findViewById(buttonId);
            if (button != null) {
                button.setOnClickListener(this);
                String resourceName = getResources().getResourceEntryName(buttonId);
                Log.d(TAG, "setButtonClickListener: Resource name for button ID " + buttonId + " is " + resourceName);
                if (resourceName != null && resourceName.contains("key_backspace")) {
                    setBackspaceLongPressListener(button);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "setButtonClickListener: Error setting listener for button ID: " + buttonId, e);
        }
    }
    private void setBackspaceLongPressListener(Button backspaceButton) {
        final Handler handler = new Handler();
        final Runnable backspaceRunnable = new Runnable() {
            @Override
            public void run() {
                InputConnection inputConnection = getCurrentInputConnection();
                if (inputConnection != null) {
                    inputConnection.deleteSurroundingText(1, 0);
                    handler.postDelayed(this, 50);
                }
            }
        };
        backspaceButton.setOnLongClickListener(v -> {
            handler.post(backspaceRunnable);
            return true;
        });
        backspaceButton.setOnTouchListener((v, event) -> {
            if (event.getAction() == MotionEvent.ACTION_UP || event.getAction() == MotionEvent.ACTION_CANCEL) {
                handler.removeCallbacks(backspaceRunnable);
                Log.d(TAG, "Backspace long press released, stopping continuous deletion");
            }
            return false;
        });
    }
    private void refreshTheme() {
        Log.d(TAG, "refreshTheme: Refreshing theme");
        try {
            preferences = new KeyboardPreferences(this);
            applyThemeToView(lettersView);
            applyThemeToView(numbersView);
            applyThemeToView(symbolsView);
            View currentView = getCurrentKeyboardView();
            LinearLayout container = new LinearLayout(this);
            container.setLayoutParams(new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
            ));
            container.setOrientation(LinearLayout.VERTICAL);
            container.addView(currentView);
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
            if (keyboardView.getLayoutParams() == null) {
                keyboardView.setLayoutParams(new LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                ));
            }
            int backgroundColor = preferences.getBackgroundColor();
            Log.d(TAG, "applyThemeToView: Setting background color: " + backgroundColor);
            keyboardView.setBackgroundColor(backgroundColor);
            if (preferences.hasBackgroundImage()) {
                try {
                    Log.d(TAG, "applyThemeToView: Setting background image");
                    Drawable background = preferences.getBackgroundImage();
                    if (background != null) {
                        keyboardView.setBackground(background);
                        keyboardView.post(() -> {
                            Log.d(TAG, "applyThemeToView: Keyboard view dimensions: " +
                                    keyboardView.getWidth() + "x" + keyboardView.getHeight());
                        });
                    }
                } catch (Exception e) {
                    Log.e(TAG, "applyThemeToView: Error setting background image", e);
                }
            }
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
            Log.e(TAG, "applyThemeToView: Error applying theme", e);
        }
    }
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
                    WindowManager.LayoutParams.WRAP_CONTENT, // Allows GridView to handle scrolling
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
            final List<TemplateModel> templatesCopy = new ArrayList<>(templates);
            templateGridAdapter = new TemplateGridAdapter(this, templatesCopy);
            templateGridView.setAdapter(templateGridAdapter);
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
    private void insertTemplate(TemplateModel template) {
        try {
            InputConnection inputConnection = getCurrentInputConnection();
            if (inputConnection != null) {
                inputConnection.commitText(template.description, 1);
                SharedPreferences prefs = getSharedPreferences("KeyboardPrefs", Context.MODE_PRIVATE);
                SharedPreferences.Editor editor = prefs.edit();
                long totalTemplatesUsed = prefs.getLong("totalTemplatesUsed", 0);
                editor.putLong("totalTemplatesUsed", totalTemplatesUsed + 1);
                editor.apply();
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
            long totalKeyPresses = prefs.getLong("totalKeyPresses", 0);
            editor.putLong("totalKeyPresses", totalKeyPresses + 1);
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
            for (TemplateModel template : templates) {
                if (template.id.equals(activeTemplateId)) {
                    inputConnection.commitText(template.description, 1);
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
            if (keyId == 0) return;
            Button button = parentView.findViewById(keyId);
            if (button != null) {
                button.setText(isCapsLockOn ? upperCaseText : upperCaseText.toLowerCase());
            }
        } catch (Exception e) {
            Log.e(TAG, "updateKeyCase: Error updating key case for ID: " + keyId, e);
        }
    }
}