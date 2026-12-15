# Projet IaC – Terraform + GitHub Actions sur AWS

Déploiement automatisé d'une infrastructure AWS (VPC, sous-réseaux publics/privés, NAT, EC2 Nginx) sur trois environnements : dev, staging, prod.

## Fiche 1 – Préparation

Outils : Terraform (`terraform version`), AWS CLI v2 (`aws --version`), Git Bash.

### Buckets d'état Terraform (us-east-1)

Les noms `heh-tfstate-<env>` étaient déjà pris (les noms S3 sont uniques au niveau mondial).
Le suffixe **`-fp26`** est donc ajouté partout (script, backends, variables) :

| Environnement | Bucket |
|---|---|
| dev | `heh-tfstate-dev-fp26` |
| staging | `heh-tfstate-staging-fp26` |
| prod | `heh-tfstate-prod-fp26` |

Création (une seule fois, avant le premier `terraform init`) : `bash scripts/create_bucket.sh`

Chaque bucket est privé (accès public bloqué), versionné et chiffré (SSE-S3 / AES256).
C'est la seule ressource créée en dehors de Terraform : le backend doit exister avant `terraform init`.

## Fiche 2 – Déploiement dev

```
cd terraform/environments/dev/network && terraform init && terraform apply
cd ../application && terraform init && terraform apply
```
Destruction dans l'ordre inverse : application puis network.
## Fiche 4 � Limites des workflows statiques
Pour ajouter staging, il a fallu modifier � la main : la matrice du CI (2 chemins), le CD (2 jobs), cr�er les dossiers environments/staging (backend + tfvars), et bootstrapper le network staging � la main (le plan d'application lit son remote_state). Chaque nouvel environnement = m�mes modifications : limite � d�passer en fiche 5 (workflow dynamique).
