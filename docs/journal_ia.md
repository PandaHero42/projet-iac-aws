# Journal d'usage de l'IA

| Date | Fiche | Outil | Demande | Ce que j'ai v√©rifi√© / compris |
|---|---|---|---|---|
| 14/12/2026 | 1 | Claude | Installer Terraform et AWS CLI, cr√©er et s√©curiser les buckets S3 du state | Buckets v√©rifi√©s avec `aws s3 ls` et le versioning avec `get-bucket-versioning`. Suffixe -fp26 ajout√© car noms d√©j√† pris. |

| 15/12/2026 ‚Äì Fiche 3 | Claude : workflow GHA (matrice network/application, fmt, validate, Checkov, Infracost, plan, commentaire PR, alls-green), sch√©ma draw.io | Secrets AWS √† renouveler √† chaque session du lab ; skip Checkov CKV_TF_1 justifi√© (module Registry √©pingl√© par version) ; CI OK seul statut requis | PR #1 : 4 jobs verts, merge effectu√© |
| 15/12/2026 ñ Fiche 4 | Claude : workflow CD rÈutilisable (plan -out, artefact, trstringer/manual-approval, apply du plan), staging, ruleset | Bootstrap manuel du network staging (remote_state) ; approbation testÈe en forÁant dev ; dÈcisions de sÈcuritÈ (permissions issues:write, secrets, approbateur) justifiÈes avec la doc GitHub | CD #1 et #2 Success, push direct sur main refusÈ (GH013), destroy effectuÈ |
