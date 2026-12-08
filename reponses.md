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
