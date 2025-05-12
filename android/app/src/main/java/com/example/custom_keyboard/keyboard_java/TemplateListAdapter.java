package com.example.custom_keyboard.keyboard_java;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.TextView;

import java.util.List;

public class TemplateListAdapter extends ArrayAdapter<TemplateModel> {
    private final Context context;
    private final List<TemplateModel> templates;

    public TemplateListAdapter(Context context, List<TemplateModel> templates) {
        super(context, android.R.layout.simple_list_item_2, templates);
        this.context = context;
        this.templates = templates;
    }

    @Override
    public View getView(int position, View convertView, ViewGroup parent) {
        View view = convertView;

        if (view == null) {
            LayoutInflater inflater = (LayoutInflater) context.getSystemService(Context.LAYOUT_INFLATER_SERVICE);
            view = inflater.inflate(android.R.layout.simple_list_item_2, parent, false);
        }

        TemplateModel template = templates.get(position);

        TextView text1 = view.findViewById(android.R.id.text1);
        TextView text2 = view.findViewById(android.R.id.text2);

        text1.setText(template.name);
        text2.setText(template.description);

        return view;
    }
}
