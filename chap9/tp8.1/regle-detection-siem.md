# Règle de détection SIEM — blocage RPZ et tunneling DNS

- **Source** : journaux Unbound (`programname == 'unbound'`), transférés par rsyslog vers `10.10.99.30:514`.
- **Filtre** : lignes contenant `rpz: applied [rpz-camtrust]`.
- **Seuil** : plus de 50 requêtes bloquées par la RPZ en 5 minutes depuis une même IP source.
- **Critère complémentaire** : plus de 30 sous-domaines distincts du même domaine parent (ex. `*.tunnel-c2.example`) → indice de tunneling DNS / C2.
- **Action** : alerte haute priorité, isolement de la machine source (le blocage RPZ est déjà en place), notification de l'équipe SOC.
