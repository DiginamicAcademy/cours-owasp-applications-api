#!/usr/bin/env bash
# Labo TP-04 : rejoue les six tests attendus, un par famille de defauts.
#
# Sortie 0 : les six tests passent, l'arborescence est corrigee.
# Sortie 1 : au moins un test echoue, et son nom est affiche.
# Sortie 2 : l'arborescence applicative est introuvable.
#
# Lancer depuis la racine du depot applicatif :
#   ./labo/verifier.sh
#
# Quand les dependances ne sont pas dans l'environnement Python courant, le
# dossier qui les contient se declare dans LABO_DEPS :
#   LABO_DEPS=/chemin/vers/deps ./labo/verifier.sh
set -u

LABO="$(cd "$(dirname "$0")" && pwd)"
RACINE="$(cd "$LABO/.." && pwd)"

if [ ! -d "$RACINE/app" ]; then
    echo "app/ introuvable sous $RACINE." >&2
    echo "verifier.sh s'execute depuis le labo, place a la racine du depot." >&2
    exit 2
fi

TRAVAIL="$(mktemp -d)"
trap 'rm -rf "$TRAVAIL"' EXIT

cat > "$TRAVAIL/test_labo_tp04.py" <<'PYTHON'
"""Six tests, un par famille de défauts du labo TP-04.

Chaque test nomme la famille qu'il couvre et l'attente qu'il porte. Ils ne
dépendent d'aucune fixture du dépôt : ils construisent leur propre base SQLite
en mémoire et neutralisent la dépendance de session.
"""
import logging
import re
from collections.abc import Iterator
from datetime import datetime, timezone
from secrets import token_urlsafe

import pytest
from fastapi.testclient import TestClient
from sqlalchemy.pool import StaticPool
from sqlmodel import Session, SQLModel, create_engine

from app.main import app
from app.models.reservation import Reservation
from app.models.salle import Salle
from app.repositories.session import get_session
from app.securite import Appelant, creer_jeton

MOT_DE_PASSE = "mot-de-passe-de-labo"
SALLES = (("Atelier", 12), ("Grande salle", 30), ("Bureau", 6))


@pytest.fixture()
def moteur() -> Iterator[object]:
    """Une base SQLite en mémoire, partagée par toutes les sessions du test."""
    moteur = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    SQLModel.metadata.create_all(moteur)
    yield moteur
    moteur.dispose()


@pytest.fixture()
def session_test(moteur: object) -> Iterator[Session]:
    """Une session sur la base du test, pour lire l'état enregistré."""
    with Session(moteur) as session:
        yield session


@pytest.fixture()
def donnees(session_test: Session) -> dict[str, int]:
    """Trois salles, trois comptes, trois réservations. Aucune donnée réelle."""
    from app.services.comptes import creer_compte

    salles = []
    for nom, capacite in SALLES:
        salle = Salle(nom=nom, capacite=capacite)
        session_test.add(salle)
        salles.append(salle)
    session_test.commit()
    for salle in salles:
        session_test.refresh(salle)

    for identifiant, role in (("anna", "apprenant"), ("bilal", "apprenant"), ("chen", "gestionnaire")):
        creer_compte(session_test, identifiant, MOT_DE_PASSE, role)

    lignes = {
        "reservation_d_anna": Reservation(
            salle_id=salles[1].id,
            debut=datetime(2027, 3, 2, 9, tzinfo=timezone.utc),
            fin=datetime(2027, 3, 2, 11, tzinfo=timezone.utc),
            demandeur="anna",
            nom_sur_place="Anna Exemple",
            effectif=4,
            jeton_annulation=token_urlsafe(24),
        ),
        "reservation_de_bilal": Reservation(
            salle_id=salles[0].id,
            debut=datetime(2027, 1, 20, 14, tzinfo=timezone.utc),
            fin=datetime(2027, 1, 20, 16, tzinfo=timezone.utc),
            demandeur="bilal",
            nom_sur_place="Bilal Exemple",
            effectif=8,
            jeton_annulation=token_urlsafe(24),
        ),
    }
    ids: dict[str, int] = {"salle_de_bilal": salles[0].id, "salle_libre": salles[2].id}
    for cle, ligne in lignes.items():
        session_test.add(ligne)
        session_test.commit()
        session_test.refresh(ligne)
        ids[cle] = ligne.id
    return ids


@pytest.fixture()
def cliente(moteur: object) -> Iterator[TestClient]:
    """Un client HTTP dont la dépendance de session pointe sur la base du test."""

    def session_de_test() -> Iterator[Session]:
        with Session(moteur) as session:
            yield session

    app.dependency_overrides[get_session] = session_de_test
    yield TestClient(app, raise_server_exceptions=False)
    app.dependency_overrides.pop(get_session, None)


def entete(identifiant: str, role: str = "apprenant") -> dict[str, str]:
    """En-tête d'authentification pour un compte du jeu semé."""
    jeton = creer_jeton(Appelant(identifiant=identifiant, role=role))
    return {"Authorization": f"Bearer {jeton}"}


def test_famille_01_controle_acces_objet(cliente: TestClient, donnees: dict[str, int]) -> None:
    """Un compte ne lit ni ne supprime la réservation d'un autre compte."""
    cible = donnees["reservation_de_bilal"]

    lecture = cliente.get(f"/reservations/{cible}", headers=entete("anna"))
    assert lecture.status_code == 404, (
        f"lire l'objet d'autrui rend {lecture.status_code} au lieu de 404"
    )

    annulation = cliente.delete(f"/reservations/{cible}", headers=entete("anna"))
    assert annulation.status_code == 404, (
        f"supprimer l'objet d'autrui rend {annulation.status_code} au lieu de 404"
    )


def test_famille_02_proprietes_exposees(cliente: TestClient, donnees: dict[str, int]) -> None:
    """Le champ interne jeton_annulation ne sort par aucune route de lecture."""
    detail = cliente.get(
        f"/reservations/{donnees['reservation_d_anna']}",
        headers=entete("anna"),
    )
    assert detail.status_code == 200
    assert "jeton_annulation" not in detail.json(), (
        f"la lecture du détail rend des champs non déclarés : {sorted(detail.json())}"
    )

    agenda = cliente.get(
        f"/salles/{donnees['salle_de_bilal']}/reservations",
        headers=entete("anna"),
    )
    assert agenda.status_code == 200
    for ligne in agenda.json():
        assert "jeton_annulation" not in ligne, (
            f"l'agenda rend des champs non déclarés : {sorted(ligne)}"
        )


def test_famille_03_injection(cliente: TestClient, donnees: dict[str, int]) -> None:
    """Un filtre qui n'est pas un nom ne rend aucune salle, même avec une apostrophe."""
    toutes = cliente.get("/salles")
    assert toutes.status_code == 200
    assert len(toutes.json()) == len(SALLES), (
        f"le jeu seme compte {len(SALLES)} salles, la liste en rend {len(toutes.json())}"
    )

    reponse = cliente.get("/salles", params={"q": "%' OR 1=1 --"})
    assert reponse.status_code == 200
    assert reponse.json() == [], (
        f"le filtre rend {len(reponse.json())} salle(s) au lieu d'aucune : la valeur a change la requete"
    )


def test_famille_04_mot_de_passe_en_clair(session_test: Session) -> None:
    """Le mot de passe ne s'enregistre et ne se compare qu'en empreinte bcrypt."""
    from app.services.comptes import creer_compte, verifier_mot_de_passe

    compte = creer_compte(session_test, "zoe", MOT_DE_PASSE)
    assert compte.empreinte != MOT_DE_PASSE, "la colonne empreinte contient le mot de passe en clair"
    assert re.match(r"^\$2[aby]\$\d\d\$", compte.empreinte), (
        f"l'empreinte n'est pas un condensat bcrypt : {compte.empreinte[:12]}"
    )
    assert verifier_mot_de_passe(MOT_DE_PASSE, compte.empreinte), "le bon mot de passe est refuse"
    assert not verifier_mot_de_passe("autre-chose", compte.empreinte), "un faux mot de passe est accepte"


def test_famille_05_message_d_erreur_interne() -> None:
    """Une erreur interne rend l'enveloppe sans trace, ni message technique."""

    def session_en_panne() -> Iterator[Session]:
        raise RuntimeError("panne simulee de la base")

    app.dependency_overrides[get_session] = session_en_panne
    try:
        cliente = TestClient(app, raise_server_exceptions=False)
        reponse = cliente.get("/salles")
    finally:
        app.dependency_overrides.pop(get_session, None)

    assert reponse.status_code == 500, f"la panne rend {reponse.status_code} au lieu de 500"
    corps = reponse.json()
    assert set(corps) == {"code", "message"}, f"l'enveloppe porte d'autres cles : {sorted(corps)}"
    assert "panne simulee" not in corps["message"], "le message expose la cause interne"
    assert "Traceback" not in corps["message"], "le message expose la pile d'appels"
    assert not re.search(r'File "', corps["message"]), "le message expose un chemin de fichier"


def test_famille_06_donnee_personnelle_au_journal(
    cliente: TestClient,
    donnees: dict[str, int],
    caplog: pytest.LogCaptureFixture,
) -> None:
    """Un refus metier journalise la decision, jamais le nom porte par la reservation."""
    corps = {
        "salle_id": donnees["salle_de_bilal"],
        "debut": "2027-06-01T09:00:00+00:00",
        "fin": "2027-06-01T11:00:00+00:00",
        "effectif": 99,
        "nom_sur_place": "Camille Exemple",
    }
    with caplog.at_level(logging.WARNING, logger="app.securite"):
        reponse = cliente.post("/reservations", json=corps, headers=entete("anna"))

    assert reponse.status_code == 409, f"l'effectif hors capacite rend {reponse.status_code}"
    assert reponse.json()["code"] == "capacite_depassee"

    lignes = "\n".join(str(enregistrement.__dict__) for enregistrement in caplog.records)
    assert "Camille" not in lignes, (
        "le journal porte le nom saisi par le client : " + lignes[:400]
    )
PYTHON

CHEMIN="$RACINE"
if [ -n "${LABO_DEPS:-}" ]; then
    CHEMIN="$RACINE:$LABO_DEPS"
fi

echo "Labo TP-04 : six tests, un par famille de defauts"
echo "Racine applicative : $RACINE"
echo

PYTHONPATH="$CHEMIN" python3 -m pytest -q -rf --no-header -p no:cacheprovider \
    "$TRAVAIL/test_labo_tp04.py"
CODE=$?

echo
if [ "$CODE" -eq 0 ]; then
    echo "Les six tests passent : l'arborescence est corrigee."
else
    echo "Au moins un test echoue : l'arborescence est encore fautive."
    echo "La ligne FAILED ci-dessus nomme la famille a reprendre."
fi
exit "$CODE"
