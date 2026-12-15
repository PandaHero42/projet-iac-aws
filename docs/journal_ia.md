# Journal d'usage de l'IA

| Date | Fiche | Outil | Demande | Ce que j'ai vÃ©rifiÃ© / compris |
|---|---|---|---|---|
| 14/12/2026 | 1 | Claude | Installer Terraform et AWS CLI, crÃ©er et sÃ©curiser les buckets S3 du state | Buckets vÃ©rifiÃ©s avec `aws s3 ls` et le versioning avec `get-bucket-versioning`. Suffixe -fp26 ajoutÃ© car noms dÃ©jÃ  pris. |

| 15/12/2026 â€“ Fiche 3 | Claude : workflow GHA (matrice network/application, fmt, validate, Checkov, Infracost, plan, commentaire PR, alls-green), schÃ©ma draw.io | Secrets AWS Ã  renouveler Ã  chaque session du lab ; skip Checkov CKV_TF_1 justifiÃ© (module Registry Ã©pinglÃ© par version) ; CI OK seul statut requis | PR #1 : 4 jobs verts, merge effectuÃ© |
| 15/12/2026 – Fiche 4 | Claude : workflow CD réutilisable (plan -out, artefact, trstringer/manual-approval, apply du plan), staging, ruleset | Bootstrap manuel du network staging (remote_state) ; approbation testée en forçant dev ; décisions de sécurité (permissions issues:write, secrets, approbateur) justifiées avec la doc GitHub | CD #1 et #2 Success, push direct sur main refusé (GH013), destroy effectué |
| 15/12/2026 – Fiche 5 | Claude : script de détection (git diff vers JSON), CI/CD dynamiques à 2 matrices (network puis application), workflows réutilisables, data aws_s3_objects pour un environnement sans state | Règle d'unité et ordre network ? application choisis et vérifiés ; marqueur ok-<env>-network pour isoler les environnements ; approbation auto si env = prod | PR 5 : seules les applications modifiées testées (network skipped) ; PR 6 : prod détecté sans modifier les workflows ; CD prod approuvé (2 issues), page heh - prod OK, destroy effectué |
