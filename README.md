# Projet IaC â€“ Terraform + GitHub Actions sur AWS

DÃ©ploiement automatisÃ© d'une infrastructure AWS (VPC, sous-rÃ©seaux publics/privÃ©s, NAT, EC2 Nginx) sur trois environnements : dev, staging, prod.

## Fiche 1 â€“ PrÃ©paration

Outils : Terraform (`terraform version`), AWS CLI v2 (`aws --version`), Git Bash.

### Buckets d'Ã©tat Terraform (us-east-1)

Les noms `heh-tfstate-<env>` Ã©taient dÃ©jÃ  pris (les noms S3 sont uniques au niveau mondial).
Le suffixe **`-fp26`** est donc ajoutÃ© partout (script, backends, variables) :

| Environnement | Bucket |
|---|---|
| dev | `heh-tfstate-dev-fp26` |
| staging | `heh-tfstate-staging-fp26` |
| prod | `heh-tfstate-prod-fp26` |

CrÃ©ation (une seule fois, avant le premier `terraform init`) : `bash scripts/create_bucket.sh`

Chaque bucket est privÃ© (accÃ¨s public bloquÃ©), versionnÃ© et chiffrÃ© (SSE-S3 / AES256).
C'est la seule ressource crÃ©Ã©e en dehors de Terraform : le backend doit exister avant `terraform init`.

## Fiche 2 â€“ DÃ©ploiement dev

```
cd terraform/environments/dev/network && terraform init && terraform apply
cd ../application && terraform init && terraform apply
```
Destruction dans l'ordre inverse : application puis network.
## Fiche 4 – Limites des workflows statiques
Pour ajouter staging, il a fallu modifier à la main : la matrice du CI (2 chemins), le CD (2 jobs), créer les dossiers environments/staging (backend + tfvars), et bootstrapper le network staging à la main (le plan d'application lit son remote_state). Chaque nouvel environnement = mêmes modifications : limite à dépasser en fiche 5 (workflow dynamique).

## Fiche 5 – Pipelines dynamiques
Inspiré de l'article « The only Terraform pipeline you will ever need » (Zencore), adapté à AWS et GitHub Actions.

**Règle d'unité** : un composant = un dossier `terraform/environments/<env>/<composant>/` qui contient des `.tf`. Le script `.github/scripts/detect.sh` compare les commits (`git diff`) et produit la liste JSON des composants modifiés. Les modules et la documentation ne déclenchent rien.

**Ordre** : deux matrices enchaînées. Tous les `network` d'abord, puis les autres composants (`application`). Un network réussi publie un marqueur `ok-<env>-network`. L'application d'un environnement n'attend que le network de son propre environnement, donc un échec en dev ne bloque pas staging.

**Infracost** : une seule estimation globale, lancée seulement si au moins un composant change, pour éviter un commentaire par composant.

**Prod** : l'approbation manuelle (trstringer/manual-approval) s'active automatiquement quand l'environnement déduit du chemin vaut `prod`. Aucun nom d'environnement n'est écrit dans les workflows.

**Nouvel environnement sans state** : `application` vérifie avec `aws_s3_objects` si le state de network existe avant de le lire. Sinon, il utilise des valeurs factices pour que le plan CI passe.

**Preuve** : l'ajout de prod (PR 6) n'a modifié aucun workflow. Le CI et le CD l'ont détecté et déployé seuls.
