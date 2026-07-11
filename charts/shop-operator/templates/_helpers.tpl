{{/*
Ime charta, koristi nameOverride pa ako je prayna uyme ga iy chart.zaml, 
takodje skrati na 63 jer kubernete imena ne smeju biti pre 63 karaktera,
takodje ako skracivanje ostavi crticu na kraju mora da je sklonis
*/}}
{{- define "shop-operator.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Puno ime resursa, izbegava dupliranje imena ako je isto, da ne bude dva puta shop-operator
*/}}
{{- define "shop-operator.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Standardne labele
*/}}
{{- define "shop-operator.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
app.kubernetes.io/name: {{ include "shop-operator.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/component: operator
{{- end -}}

{{/*
Selektor labele se odvajaju, kad se jednom postave ne moze da se menja, on je immutable,
selektor zato sadrzi samo stabilan podskup, name + instance
*/}}
{{- define "shop-operator.selectorLabels" -}}
app.kubernetes.io/name: {{ include "shop-operator.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Bira ime service accounta, ako chart pravi svoj SA koristi generisano ime a ne defaultno
*/}}
{{- define "shop-operator.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
{{- default (include "shop-operator.fullname" .) .Values.serviceAccount.name -}}
{{- else -}}
{{- default "default" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}
