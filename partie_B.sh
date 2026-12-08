#!/usr/bin/env bash
# A lancer depuis le dossier Kubernetes_Tp4
set -e
cat > rbac.yaml <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata: { name: lecteur, namespace: dev }
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: { name: lecture-pods, namespace: dev }
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: { name: lecteur-lecture-pods, namespace: dev }
subjects:
  - kind: ServiceAccount
    name: lecteur
    namespace: dev
roleRef:
  kind: Role
  name: lecture-pods
  apiGroup: rbac.authorization.k8s.io
EOF

python3 - <<'EOF'
def modifier(fichier, changements):
    chemin = "ensah-app/templates/" + fichier
    texte = open(chemin).read().replace("\r\n", "\n")
    if "securityContext" in texte:
        print(fichier, ": deja durci"); return
    for ancien, nouveau in changements:
        assert ancien in texte, fichier + " : ligne introuvable : " + ancien
        texte = texte.replace(ancien, nouveau, 1)
    open(chemin, "w").write(texte)
    print(fichier, ": OK")

def pod(uid):
    return ("    spec:\n"
            "      securityContext:\n"
            "        runAsNonRoot: true\n"
            f"        runAsUser: {uid}\n"
            f"        runAsGroup: {uid}\n"
            f"        fsGroup: {uid}\n"
            "        seccompProfile: { type: RuntimeDefault }\n"
            "      containers:\n")

SIMPLE = ("          securityContext:\n"
          "            allowPrivilegeEscalation: false\n"
          '            capabilities: { drop: ["ALL"] }\n')

AVANT = "    spec:\n      containers:\n"

modifier("api.yaml", [
    (AVANT, pod(10001)),
    ("          imagePullPolicy: IfNotPresent\n",
     "          imagePullPolicy: IfNotPresent\n"
     "          securityContext:\n"
     "            runAsNonRoot: true\n"
     "            allowPrivilegeEscalation: false\n"
     "            readOnlyRootFilesystem: true\n"
     '            capabilities: { drop: ["ALL"] }\n'
     "          volumeMounts:\n"
     "            - { name: tmp, mountPath: /tmp }\n"),
])
with open("ensah-app/templates/api.yaml") as f:
    t = f.read()
if "emptyDir" not in t:
    open("ensah-app/templates/api.yaml", "w").write(
        t.rstrip() + "\n      volumes:\n        - { name: tmp, emptyDir: {} }\n")

modifier("frontend.yaml", [
    (AVANT, pod(101)),
    ("          ports: [{ containerPort: 80 }]\n",
     "          ports: [{ containerPort: 8080 }]\n" + SIMPLE),
    ("targetPort: 80 }", "targetPort: 8080 }"),
])

modifier("postgres.yaml", [
    (AVANT, pod(999)),
    ("          ports: [{ containerPort: 5432 }]\n",
     "          ports: [{ containerPort: 5432 }]\n" + SIMPLE),
])

v = open("ensah-app/values.yaml").read()
v = v.replace('repository: nginx, tag', 'repository: nginxinc/nginx-unprivileged, tag')
open("ensah-app/values.yaml", "w").write(v)
EOF
echo "Partie B prete."