# MCD : Modèle Conceptuel de Données

Le MCD décrit **les données et leurs liens**, sans parler de clés étrangères.
La traduction en tables se trouve dans le [MLD](mld.md).

## Diagramme

- Rectangle : une **entité** (son identifiant est souligné).
- Forme arrondie : une **association** entre deux entités.
- Cardinalités : `minimum,maximum`. Par exemple, un prêt concerne `1,1` exemplaire, et un exemplaire peut avoir `0,n` prêts.

```mermaid
flowchart TB
    category["<b>category</b><br/><u>id</u><br/>name"]
    equipment_model["<b>equipment_model</b><br/><u>id</u><br/>name<br/>model<br/>brand<br/>manual_path"]
    equipment["<b>equipment</b><br/><u>id</u><br/>serial_number<br/>purchase_date<br/>status<br/>is_archived"]
    beneficiary_type["<b>beneficiary_type</b><br/><u>id</u><br/>name"]
    beneficiary["<b>beneficiary</b><br/><u>id</u><br/>name<br/>email<br/>phone<br/>address"]
    loan["<b>loan</b><br/><u>id</u><br/>start_date<br/>expected_end_date<br/>actual_return_date<br/>price"]
    return_inspection["<b>return_inspection</b><br/><u>id</u><br/>hygiene_status<br/>observations<br/>wear_level<br/>decision<br/>inspection_date"]
    app_user["<b>app_user</b><br/><u>id</u><br/>first_name<br/>last_name<br/>email<br/>password_hash"]
    role["<b>role</b><br/><u>id</u><br/>name"]

    classer([classer])
    decliner([décliner])
    concerner([concerner])
    typer([typer])
    emprunter([emprunter])
    controler([contrôler])
    valider([valider])
    posseder([posséder])

    category ---|"0,n"| classer
    classer ---|"1,1"| equipment_model
    equipment_model ---|"0,n"| decliner
    decliner ---|"1,1"| equipment
    equipment ---|"0,n"| concerner
    concerner ---|"1,1"| loan

    beneficiary_type ---|"0,n"| typer
    typer ---|"1,1"| beneficiary
    beneficiary ---|"0,n"| emprunter
    emprunter ---|"1,1"| loan

    loan ---|"0,1"| controler
    controler ---|"1,1"| return_inspection

    role ---|"0,n"| posseder
    posseder ---|"1,n"| app_user
    app_user ---|"0,n"| valider
    valider ---|"1,1"| return_inspection
```

## Entités

| Entité | Rôle |
| --- | --- |
| `category` | Catégorie de matériel (fauteuil roulant, lit médicalisé...). |
| `equipment_model` | Modèle de matériel : nom, modèle, marque et notice. |
| `equipment` | Exemplaire réel d'un modèle, avec son numéro de série et son état. |
| `beneficiary_type` | Type de bénéficiaire (particulier, cabinet médical, centre de soins). |
| `beneficiary` | Personne ou structure qui emprunte du matériel. |
| `loan` | Mise à disposition d'un exemplaire à un bénéficiaire (prêt gratuit ou location). |
| `return_inspection` | Fiche de contrôle remplie au retour du matériel. |
| `app_user` | Utilisateur de l'application. |
| `role` | Rôle donnant des droits (gestionnaire de parc, gestionnaire des bénéficiaires, personnel médical). |

## Associations

| Association | Lecture |
| --- | --- |
| classer | Un modèle appartient à une seule catégorie. |
| décliner | Un modèle existe en plusieurs exemplaires. |
| concerner | Un prêt porte sur un seul exemplaire, qui peut être prêté plusieurs fois. |
| typer | Un bénéficiaire a un seul type. |
| emprunter | Un prêt est fait à un seul bénéficiaire, qui peut en avoir plusieurs. |
| contrôler | Un prêt a au maximum une fiche de contrôle (aucune tant que le contrôle n'est pas fait). |
| valider | Une fiche est validée par un seul utilisateur, qui doit être « Personnel Médical ». |
| posséder | Un utilisateur a un ou plusieurs rôles. |

## Pourquoi ces choix ?

- **Modèle et exemplaire séparés** : un modèle est en rupture quand aucun de ses exemplaires encore en service n'est disponible.
- **Types et catégories dans leurs propres entités** : on peut en ajouter sans modifier la structure de la base.
- **Matériel absent de la fiche de contrôle** : on le retrouve grâce au prêt, inutile de le stocker deux fois.
- **« État » du matériel = état courant** : le cahier des charges définit l'état courant par _Disponible, En prêt, En maintenance, Réformé_. Le filtre « par état » porte donc sur `status`, qui dit si le matériel peut être prêté, et non sur son état physique. L'état physique (hygiène, usure, observations) est noté dans `return_inspection` à chaque retour.
- **Pas d'attribut pour la disponibilité** : un exemplaire est disponible si son `status` est « Disponible » et s'il n'est pas archivé. La stocker à part risquerait de créer des contradictions.
- **Un prix facultatif dans `loan`** : le cahier des charges parle de matériel « prêté ou loué ». `price` est le montant total de la location, et il reste vide pour un prêt gratuit. Un seul attribut suffit donc pour les deux cas.
- **« Réformé » et « archivé » sont deux notions différentes** : un matériel réformé est définitivement hors service (mise au rebut), alors qu'un matériel à réparer est « En maintenance ». Archiver masque la fiche des listes, mais conserve son historique de prêts.
- **Pas de niveau d'usure « neuf »** : l'usure est notée au retour d'un prêt, donc le matériel a forcément déjà servi. Un exemplaire est considéré comme neuf s'il n'a encore aucun prêt.
- **Un seul attribut `name` dans `beneficiary`** : il contient le nom et le prénom pour un particulier, ou le nom de la structure pour un cabinet médical ou un centre de soins. On évite ainsi des attributs vides selon le type.
- **Notice stockée sur le serveur** : `manual_path` contient le chemin du fichier (par exemple `manuals/fauteuil-x.pdf`), et non le fichier lui-même.
