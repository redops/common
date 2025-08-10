{{/* vim: set filetype=mustache: */ -}}
{{/*
Renders a value that contains a template.
Usage:
{{ include "redops.tplvalues.render" ( dict "value" .Values.path.to.the.Value
    "context" $ ) }}
*/ -}}
{{ define "redops.tplvalues.render" -}}
{{ toYaml (include "redops.tplvalues.render-dict"
    ( dict "value" .value "context" .context ) | fromYaml).value -}}
{{ end -}}

{{/*
Renders a value that contains a template as a value of the key (the key is
named "value" by default). Always outputs a dict for consumption by fromYaml.
Includes the trailing newline.
Usage:
{{ include "redops.tplvalues.render-dict" ( dict "key" "mykey"
    "value" .Values.path.to.the.Value "context" $ ) -}}
*/ -}}
{{ define "redops.tplvalues.render-dict" -}}
{{ $context := .context -}}
{{ $value := .value -}}
{{ $key := .key | default "value" -}}
{{ if kindIs "string" .value -}}
  {{ $value = tpl .value $context -}}
{{ else if kindIs "slice" .value -}}
  {{ $value = list -}}
  {{ range .value -}}
    {{ $value = append $value (include "redops.tplvalues.render-dict"
        ( dict "value" . "context" $context ) | fromYaml).value -}}
  {{ end -}}
{{ else if kindIs "map" .value -}}
  {{ $value = dict -}}
  {{ range $k, $v := .value -}}
    {{ $k = tpl $k $context -}}
    {{ $v = (include "redops.tplvalues.render-dict"
        ( dict "value" . "context" $context ) | fromYaml).value -}}
    {{ $value = mergeOverwrite $value (dict $k $v) -}}
  {{ end -}}
{{ else -}}
  {{ $value = .value -}}
{{ end -}}
{{ toYaml (dict $key $value) }}
{{ end -}}
