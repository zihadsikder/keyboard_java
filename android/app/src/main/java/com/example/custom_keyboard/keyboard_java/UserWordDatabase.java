package com.example.custom_keyboard.keyboard_java;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;

import java.util.ArrayList;
import java.util.List;

public class UserWordDatabase extends SQLiteOpenHelper {
    private static final String DATABASE_NAME = "UserWordDatabase.db";
    private static final int DATABASE_VERSION = 1;
    private static final String TABLE_WORDS = "words";
    private static final String COLUMN_ID = "id";
    private static final String COLUMN_WORD = "word";
    private static final String COLUMN_FREQUENCY = "frequency";

    public UserWordDatabase(Context context) {
        super(context, DATABASE_NAME, null, DATABASE_VERSION);
    }

    @Override
    public void onCreate(SQLiteDatabase db) {
        String createTable = "CREATE TABLE " + TABLE_WORDS + " (" +
                COLUMN_ID + " INTEGER PRIMARY KEY AUTOINCREMENT, " +
                COLUMN_WORD + " TEXT, " +
                COLUMN_FREQUENCY + " INTEGER)";
        db.execSQL(createTable);
    }

    @Override
    public void onUpgrade(SQLiteDatabase db, int oldVersion, int newVersion) {
        db.execSQL("DROP TABLE IF EXISTS " + TABLE_WORDS);
        onCreate(db);
    }

    public void addWord(String word) {
        SQLiteDatabase db = this.getWritableDatabase();
        ContentValues values = new ContentValues();
        values.put(COLUMN_WORD, word.toLowerCase());

        // Check if word exists
        Cursor cursor = db.query(TABLE_WORDS, new String[]{COLUMN_FREQUENCY},
                COLUMN_WORD + "=?", new String[]{word.toLowerCase()},
                null, null, null);
        if (cursor.moveToFirst()) {
            int frequency = cursor.getInt(cursor.getColumnIndex(COLUMN_FREQUENCY));
            ContentValues updateValues = new ContentValues();
            updateValues.put(COLUMN_FREQUENCY, frequency + 1);
            db.update(TABLE_WORDS, updateValues, COLUMN_WORD + "=?", new String[]{word.toLowerCase()});
        } else {
            values.put(COLUMN_FREQUENCY, 1);
            db.insert(TABLE_WORDS, null, values);
        }
        cursor.close();
        db.close();
    }

    public List<String> getTopWords(int limit) {
        List<String> words = new ArrayList<>();
        SQLiteDatabase db = this.getReadableDatabase();
        Cursor cursor = db.query(TABLE_WORDS, new String[]{COLUMN_WORD},
                null, null, null, null, COLUMN_FREQUENCY + " DESC", String.valueOf(limit));
        if (cursor.moveToFirst()) {
            do {
                words.add(cursor.getString(cursor.getColumnIndex(COLUMN_WORD)));
            } while (cursor.moveToNext());
        }
        cursor.close();
        db.close();
        return words;
    }

    public List<String> getWordsStartingWith(String prefix, int limit) {
        List<String> words = new ArrayList<>();
        SQLiteDatabase db = this.getReadableDatabase();
        Cursor cursor = db.query(TABLE_WORDS, new String[]{COLUMN_WORD},
                COLUMN_WORD + " LIKE ?", new String[]{prefix.toLowerCase() + "%"},
                null, null, COLUMN_FREQUENCY + " DESC", String.valueOf(limit));
        if (cursor.moveToFirst()) {
            do {
                words.add(cursor.getString(cursor.getColumnIndex(COLUMN_WORD)));
            } while (cursor.moveToNext());
        }
        cursor.close();
        db.close();
        return words;
    }
}

