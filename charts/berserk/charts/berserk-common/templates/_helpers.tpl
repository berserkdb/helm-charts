{{/*
Expand the name of the chart.
*/}}
{{- define "berserk-common.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
For subcharts, .Chart.Name equals the subchart name (e.g., "meta", "query").
*/}}
{{- define "berserk-common.fullname" -}}
{{- .Chart.Name }}
{{- end }}

{{/*
The kind of workload a chart renders. Only query has a persistent cache, which
needs a StatefulSet's volume claims; every other chart is a Deployment.
*/}}
{{- define "berserk-common.workloadKind" -}}
{{- if and .Values.cache .Values.cache.enabled .Values.cache.persistent }}StatefulSet{{ else }}Deployment{{ end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "berserk-common.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "berserk-common.labels" -}}
helm.sh/chart: {{ include "berserk-common.chart" . }}
{{ include "berserk-common.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.Version | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "berserk-common.selectorLabels" -}}
app: {{ .Chart.Name }}
app.kubernetes.io/name: {{ include "berserk-common.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "berserk-common.imageTag" -}}
{{- .Values.image.tag | default .Values.global.imageTag | default (printf "v%s" .Chart.AppVersion) -}}
{{- end }}

{{/*
Image name. A digest pins the image; a tag set beside it is kept only as a
readable name (repo:tag@digest).
*/}}
{{- define "berserk-common.image" -}}
{{- $registry := .Values.global.imageRegistry | default "images.bzrk.dev/release" }}
{{- $repository := .Values.image.repository | default .Chart.Name }}
{{- if and .Values.image.digest .Values.image.tag }}
{{- printf "%s/%s:%s@%s" $registry $repository .Values.image.tag .Values.image.digest }}
{{- else if .Values.image.digest }}
{{- printf "%s/%s@%s" $registry $repository .Values.image.digest }}
{{- else }}
{{- $tag := include "berserk-common.imageTag" . }}
{{- printf "%s/%s:%s" $registry $repository $tag }}
{{- end }}
{{- end }}
