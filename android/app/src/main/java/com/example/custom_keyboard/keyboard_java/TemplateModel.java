package com.example.custom_keyboard.keyboard_java;

public class TemplateModel {
    public String id;
    public String name;
    public String description;
    public String created_at;

    public TemplateModel(String id, String name, String description, String created_at) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.created_at = created_at;
    }
}
