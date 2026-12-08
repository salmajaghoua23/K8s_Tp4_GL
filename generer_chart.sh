#!/usr/bin/env bash
# A lancer depuis le dossier Kubernetes_Tp4
set -e
mkdir -p ensah-app/templates ensah-app/files
rm -f ensah-app/templates/*.yaml

cat > ensah-app/values.yaml <<'EOF'
api:
  image: { repository: ensah/api, tag: "1.0" }
  replicas: 1
  resources:
    requests: { cpu: 100m, memory: 128Mi }
    limits: { cpu: 500m, memory: 256Mi }
frontend:
  image: { repository: nginx, tag: "1.27-alpine" }
  replicas: 1
postgres:
  image: postgres:17
  storage: 1Gi
  database: ensah
  user: ensah
  password: changeme-tp7
EOF

cat > values-dev.yaml <<'EOF'
api:
  replicas: 1
postgres:
  storage: 1Gi
EOF

cat > values-prod.yaml <<'EOF'
api:
  replicas: 3
  resources:
    requests: { cpu: 200m, memory: 256Mi }
    limits: { cpu: "1", memory: 512Mi }
postgres:
  storage: 5Gi
EOF

cat > ensah-app/files/index.html <<'EOF'
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <title>TP7 Kubernetes</title>
</head>
<body>
  <h1>Application 3-tiers : TP 7</h1>
  <button onclick="charger()">Appeler l'API</button>
  <pre id="resultat">Chargement...</pre>
  <script>
    function charger() {
      fetch('/api/visites')
        .then(r => r.json())
        .then(d => {
          document.getElementById('resultat').textContent =
            'Pod : ' + d.pod + '\nVisites : ' + d.visites;
        })
        .catch(e => {
          document.getElementById('resultat').textContent = 'Erreur : ' + e;
        });
    }
    charger();
  </script>
</body>
</html>
EOF

cat > ensah-app/templates/postgres.yaml <<'EOF'
apiVersion: v1
kind: Secret
metadata:
  name: {{ .Release.Name }}-db
stringData:
  POSTGRES_DB: {{ .Values.postgres.database | quote }}
  POSTGRES_USER: {{ .Values.postgres.user | quote }}
  POSTGRES_PASSWORD: {{ .Values.postgres.password | quote }}
---
apiVersion: v1
kind: Service
metadata:
  name: postgres
spec:
  clusterIP: None
  selector: { app: postgres }
  ports: [{ port: 5432 }]
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
spec:
  serviceName: postgres
  replicas: 1
  selector:
    matchLabels: { app: postgres }
  template:
    metadata:
      labels: { app: postgres }
    spec:
      containers:
        - name: postgres
          image: {{ .Values.postgres.image }}
          ports: [{ containerPort: 5432 }]
          env:
            - { name: PGDATA, value: /var/lib/postgresql/data/pgdata }
          envFrom:
            - secretRef:
                name: {{ .Release.Name }}-db
          volumeMounts:
            - { name: data, mountPath: /var/lib/postgresql/data }
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: {{ .Values.postgres.storage }}
EOF

cat > ensah-app/templates/api.yaml <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: api
spec:
  selector: { app: api }
  ports: [{ port: 8000, targetPort: 8000 }]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  replicas: {{ .Values.api.replicas }}
  selector:
    matchLabels: { app: api }
  template:
    metadata:
      labels: { app: api }
    spec:
      containers:
        - name: api
          image: "{{ .Values.api.image.repository }}:{{ .Values.api.image.tag }}"
          imagePullPolicy: IfNotPresent
          ports: [{ containerPort: 8000 }]
          env:
            - { name: DB_HOST, value: postgres }
          envFrom:
            - secretRef:
                name: {{ .Release.Name }}-db
          readinessProbe:
            httpGet: { path: /api/health, port: 8000 }
            periodSeconds: 5
          livenessProbe:
            httpGet: { path: /api/health, port: 8000 }
            initialDelaySeconds: 10
            periodSeconds: 10
          resources:
            {{- toYaml .Values.api.resources | nindent 12 }}
EOF

cat > ensah-app/templates/frontend.yaml <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: frontend-html
data:
  index.html: |-
    {{- .Files.Get "files/index.html" | nindent 4 }}
---
apiVersion: v1
kind: Service
metadata:
  name: frontend
spec:
  selector: { app: frontend }
  ports: [{ port: 80, targetPort: 80 }]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
spec:
  replicas: {{ .Values.frontend.replicas }}
  selector:
    matchLabels: { app: frontend }
  template:
    metadata:
      labels: { app: frontend }
    spec:
      containers:
        - name: nginx
          image: "{{ .Values.frontend.image.repository }}:{{ .Values.frontend.image.tag }}"
          ports: [{ containerPort: 80 }]
          volumeMounts:
            - { name: html, mountPath: /usr/share/nginx/html }
      volumes:
        - name: html
          configMap:
            name: frontend-html
EOF

cat > ensah-app/templates/httproute.yaml <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: {{ .Release.Name }}-gateway
spec:
  gatewayClassName: eg
  listeners:
    - { name: http, protocol: HTTP, port: 80 }
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: {{ .Release.Name }}-route
spec:
  parentRefs:
    - name: {{ .Release.Name }}-gateway
  rules:
    - matches: [{ path: { type: PathPrefix, value: /api } }]
      backendRefs: [{ name: api, port: 8000 }]
    - matches: [{ path: { type: PathPrefix, value: / } }]
      backendRefs: [{ name: frontend, port: 80 }]
EOF
echo "Chart genere."