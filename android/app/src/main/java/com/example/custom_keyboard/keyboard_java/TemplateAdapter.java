package com.example.custom_keyboard.keyboard_java;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;

import java.util.List;

public class TemplateAdapter extends RecyclerView.Adapter<TemplateAdapter.TemplateViewHolder> {

    private List<TemplateModel> templates;
    private TemplateClickListener listener;
    private Context context;

    public interface TemplateClickListener {
        void onCreate();

        void onDestroy();

        View onCreateInputView();

        void onTemplateClick(TemplateModel template);
    }

    public TemplateAdapter(List<TemplateModel> templates, TemplateClickListener listener) {
        this.templates = templates;
        this.listener = listener;
    }

    @NonNull
    @Override
    public TemplateViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        context = parent.getContext();
        // Use resource IDs directly instead of R class
        int templateItemLayoutId = context.getResources().getIdentifier("template_item_layout", "layout", context.getPackageName());
        View view = LayoutInflater.from(context).inflate(templateItemLayoutId, parent, false);
        return new TemplateViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull TemplateViewHolder holder, int position) {
        TemplateModel template = templates.get(position);
        holder.bind(template);
    }

    @Override
    public int getItemCount() {
        return templates == null ? 0 : templates.size();
    }

    public void updateTemplates(List<TemplateModel> newTemplates) {
        this.templates = newTemplates;
        notifyDataSetChanged();
    }

    class TemplateViewHolder extends RecyclerView.ViewHolder {
        private TextView templateName;
        private TextView templatePreview;

        public TemplateViewHolder(@NonNull View itemView) {
            super(itemView);
            // Use resource IDs directly instead of R class
            int templateNameId = context.getResources().getIdentifier("template_name", "id", context.getPackageName());
            int templatePreviewId = context.getResources().getIdentifier("template_preview", "id", context.getPackageName());

            templateName = itemView.findViewById(templateNameId);
            templatePreview = itemView.findViewById(templatePreviewId);

            itemView.setOnClickListener(v -> {
                int position = getAdapterPosition();
                if (position != RecyclerView.NO_POSITION && listener != null) {
                    listener.onTemplateClick(templates.get(position));
                }
            });
        }

        public void bind(TemplateModel template) {
            templateName.setText(template.name);

            // Preview the description (which contains the template text)
            String previewText = template.description;
            if (previewText != null && !previewText.isEmpty()) {
                templatePreview.setText(previewText);
                templatePreview.setVisibility(View.VISIBLE);
            } else {
                templatePreview.setVisibility(View.GONE);
            }
        }
    }
}
