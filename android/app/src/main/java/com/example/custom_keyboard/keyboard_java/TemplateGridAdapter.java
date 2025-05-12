package com.example.custom_keyboard.keyboard_java;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.TextView;

import java.util.List;

public class TemplateGridAdapter extends BaseAdapter {
    private final Context context;
    private final List<TemplateModel> templates;
    private final LayoutInflater inflater;

    public TemplateGridAdapter(CustomKeyboardService context, List<TemplateModel> templates) {
        this.context = context;
        this.templates = templates;
        this.inflater = LayoutInflater.from(context);
    }

    @Override
    public int getCount() {
        return templates.size();
    }

    @Override
    public TemplateModel getItem(int position) {
        return templates.get(position);
    }

    @Override
    public long getItemId(int position) {
        return position;
    }

    @Override
    public View getView(int position, View convertView, ViewGroup parent) {
        ViewHolder holder;

        if (convertView == null) {
            convertView = inflater.inflate(context.getResources().getIdentifier(
                    "template_grid_item", "layout", context.getPackageName()), parent, false);

            holder = new ViewHolder();
            holder.templateText = convertView.findViewById(context.getResources().getIdentifier(
                    "template_text", "id", context.getPackageName()));
            holder.templateDescription = convertView.findViewById(context.getResources().getIdentifier(
                    "template_description", "id", context.getPackageName()));

            convertView.setTag(holder);
        } else {
            holder = (ViewHolder) convertView.getTag();
        }

        TemplateModel template = templates.get(position);

        // Set the template name as the main text (not the content)
        String displayText = template.name;
        if (displayText.length() > 30) {
            displayText = displayText.substring(0, 27) + "...";
        }
        holder.templateText.setText(displayText);

        // Set "Tap to use" as the description
        holder.templateDescription.setText("Tap to use");

        return convertView;
    }

    private static class ViewHolder {
        TextView templateText;
        TextView templateDescription;
    }
}
