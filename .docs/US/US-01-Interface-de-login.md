---
id: US#1
mvp: true
---

# [MVP] Interface de login

En tant qu’utilisateur, je souhaite pouvoir me connecter à l’application afin d’accéder à la page suivante.

## Critères d’acceptation

- [x] Au lancement, une interface de login est proposée. Elle comprend une barre d’en-tête contenant le nom de l’application, deux champs et un bouton.
- [x] Les champs de saisie sont « Login » et « Password ».
- [x] Le champ du mot de passe masque sa saisie.
- [x] Le bouton porte le libellé « Se connecter ».
- [x] Au clic sur « Se connecter », l’utilisateur est recherché en base. S’il existe, il est redirigé vers la page suivante. Sinon, un log est affiché au minimum dans la console et l’application reste fonctionnelle.
- [x] Si les deux champs sont vides au clic sur « Se connecter », l’application reste fonctionnelle.

## Source

Sujet du TP, page 4. Le sujet conseille le tutoriel Firebase pour Flutter et présente un modèle de données en illustration.
