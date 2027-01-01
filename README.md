# Orbite pour iPhone

Orbite en format paysage, à installer avec Sideloadly, sans App Store (iOS 16.4 et plus).

- `Orbite/index.html` : toute l'application, produite par `outils/iphone.py` à partir de `Orbite.html`
- `Orbite/OrbiteApp.swift` : la coque iPhone (liens, sauvegardes, copie de secours des données)
- `.github/workflows/iphone.yml` : fabrique `Orbite.ipa` sur un Mac de GitHub

Mettre à jour la page : `python3 outils/iphone.py chemin/Orbite.html`
