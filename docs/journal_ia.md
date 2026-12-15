# Journal d'usage de l'IA

| Date | Fiche | Outil | Demande | Ce que j'ai vérifié / compris |
|---|---|---|---|---|
| 14/12/2026 | 1 | Claude | Installer Terraform et AWS CLI, créer et sécuriser les buckets S3 du state | Buckets vérifiés avec `aws s3 ls` et le versioning avec `get-bucket-versioning`. Suffixe -fp26 ajouté car noms déjà pris. |

| 15/12/2026 – Fiche 3 | Claude : workflow GHA (matrice network/application, fmt, validate, Checkov, Infracost, plan, commentaire PR, alls-green), schéma draw.io | Secrets AWS à renouveler à chaque session du lab ; skip Checkov CKV_TF_1 justifié (module Registry épinglé par version) ; CI OK seul statut requis | PR #1 : 4 jobs verts, merge effectué |

je suis gay et je m'appelle Filipe et j'utilise l'ia comme un gros porc 
