package com.example.custom_keyboard.keyboard_java;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;

import java.util.List;

public class TemplateAdapter extends RecyclerView.Adapter<TemplateAdapter.ViewHolder> {
    private List<TemplateModel> templates;
    private TemplateClickListener listener;

    public interface TemplateClickListener {
        void onCreate();

        void onDestroy();

        View onCreateInputView();

        void onClick(View view);

        void onTemplateClick(TemplateModel template);
    }

    public TemplateAdapter(List<TemplateModel> templates, TemplateClickListener listener) {
        this.templates = templates;
        this.listener = listener;
    }

    public void updateTemplates(List<TemplateModel> newTemplates) {
        this.templates = newTemplates;
        notifyDataSetChanged();
    }

    @NonNull
    @Override
    public ViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        // You'll need to create a template_item.xml layout
        View view = LayoutInflater.from(parent.getContext())
                .inflate(R.layout.template_item, parent, false);
        return new ViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ViewHolder holder, int position) {
        TemplateModel template = templates.get(position);
        holder.nameTextView.setText(template.name);
        holder.descriptionTextView.setText(template.description);

        holder.itemView.setOnClickListener(v -> {
            if (listener != null) {
                listener.onTemplateClick(template);
            }
        });
    }

    @Override
    public int getItemCount() {
        return templates.size();
    }

    static class ViewHolder extends RecyclerView.ViewHolder {
        TextView nameTextView;
        TextView descriptionTextView;

        ViewHolder(View itemView) {
            super(itemView);
            // Replace these with your actual view IDs
            nameTextView = itemView.findViewById(R.id.template_name);
            descriptionTextView = itemView.findViewById(R.id.template_description);
        }
    }
}
