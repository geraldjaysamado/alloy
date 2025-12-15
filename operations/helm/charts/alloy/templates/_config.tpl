{{/*
ConfigMap name.
*/}}
{{- define "alloy.config-map.name" -}}
{{- $values := (mustMergeOverwrite .Values.alloy (or .Values.agent dict)) -}}
{{- default (include "alloy.fullname" .) $values.configMap.name -}}
{{- end -}}

{{/*
ConfigMap key (file name).
*/}}
{{- define "alloy.config-map.key" -}}
{{- $values := (mustMergeOverwrite .Values.alloy (or .Values.agent dict)) -}}
{{- default "config.alloy" $values.configMap.key -}}
{{- end -}}

{{/*
Render the final Alloy config content.

Priority:
1) configMap.fragments (concatenate in order)
2) configMap.content
3) config/example.alloy (chart fallback)
*/}}
{{- define "alloy.config-map.content" -}}
{{- $root := . -}}
{{- $values := (mustMergeOverwrite .Values.alloy (or .Values.agent dict)) -}}
{{- $hasFragments := and $values.configMap.fragments (gt (len $values.configMap.fragments) 0) -}}

{{- if $hasFragments -}}
{{- range $i, $f := $values.configMap.fragments -}}
{{- if $i }}{{ "\n" }}{{ end -}}
{{- if $f.name }}// ---- fragment: {{ $f.name }} ----{{ "\n" }}{{ end -}}
{{- tpl ($f.content | default "") $root -}}
{{- end -}}

{{- else if $values.configMap.content -}}
{{- tpl ($values.configMap.content | default "") $root -}}

{{- else -}}
{{- $root.Files.Get "config/example.alloy" | trim -}}
{{- end -}}
{{- end -}}
