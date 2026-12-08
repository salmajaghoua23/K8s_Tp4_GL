#!/usr/bin/env bash
# A lancer depuis le dossier du TP
set -e
cat > deny.yaml <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny-ingress, namespace: dev }
spec:
  podSelector: {}
  policyTypes: ["Ingress"]
EOF

cat > allow.yaml <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: postgres-depuis-api, namespace: dev }
spec:
  podSelector: { matchLabels: { app: postgres } }
  policyTypes: ["Ingress"]
  ingress:
    - from: [{ podSelector: { matchLabels: { app: api } } }]
      ports: [{ protocol: TCP, port: 5432 }]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: api-depuis-gateway, namespace: dev }
spec:
  podSelector: { matchLabels: { app: api } }
  policyTypes: ["Ingress"]
  ingress:
    - from:
        - namespaceSelector:
            matchLabels: { kubernetes.io/metadata.name: envoy-gateway-system }
      ports: [{ protocol: TCP, port: 8000 }]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: frontend-depuis-gateway, namespace: dev }
spec:
  podSelector: { matchLabels: { app: frontend } }
  policyTypes: ["Ingress"]
  ingress:
    - from:
        - namespaceSelector:
            matchLabels: { kubernetes.io/metadata.name: envoy-gateway-system }
      ports: [{ protocol: TCP, port: 8080 }]
EOF

cat > egress-api.yaml <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: api-egress, namespace: dev }
spec:
  podSelector: { matchLabels: { app: api } }
  policyTypes: ["Egress"]
  egress:
    - to:
        - namespaceSelector: { matchLabels: { kubernetes.io/metadata.name: kube-system } }
          podSelector: { matchLabels: { k8s-app: kube-dns } }
      ports:
        - { protocol: UDP, port: 53 }
        - { protocol: TCP, port: 53 }
    - to: [{ podSelector: { matchLabels: { app: postgres } } }]
      ports: [{ protocol: TCP, port: 5432 }]
EOF

cat > ensah-app/values.schema.json <<'EOF'
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["api"],
  "properties": {
    "api": {
      "type": "object",
      "required": ["replicas", "image"],
      "properties": {
        "replicas": { "type": "integer", "minimum": 1 },
        "image": {
          "type": "object",
          "required": ["tag"],
          "properties": { "tag": { "type": "string", "minLength": 1 } }
        }
      }
    }
  }
}
EOF

cat > reponses.md <<'EOF'
# Reponses TP 7

1. Role / RoleBinding sont limites a un namespace. ClusterRole / ClusterRoleBinding
   portent sur tout le cluster, y compris les ressources hors namespace (nodes,
   PersistentVolumes). Un RoleBinding peut referencer un ClusterRole : les droits
   sont alors limites au namespace du RoleBinding.

2. readOnlyRootFilesystem interdit d'ecrire dans le systeme de fichiers du conteneur.
   Une application qui ecrit des fichiers temporaires, des caches ou des logs echoue
   avec "Read-only file system". On monte un emptyDir sur les dossiers necessaires
   (/tmp) : il est inscriptible et disparait avec le Pod.

3. Non. Sans Egress, les sorties restent libres (sauf si une autre politique egress
   selectionne le Pod). La politique egress-api.yaml autorise seulement le DNS
   (port 53) et PostgreSQL (port 5432).
EOF
echo "Partie C prete."