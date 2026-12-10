#!/usr/bin/env bash
# Labo TP-04 : rejoue les six tests attendus, un par famille de defauts.
#
# Sortie 0 : les six tests passent, l'arborescence est corrigee.
# Sortie 1 : au moins un test echoue, et son nom est affiche.
# Sortie 2 : l'arborescence applicative est introuvable.
#
# Le labo ne s'execute pas dans le depot de cours : il se pose a la racine d'un
# clone du socle, au tag tp-04, et le script se lance depuis cette racine.
#
#   git clone https://github.com/DiginamicAcademy/socle-api-reservations.git socle
#   cd socle
#   git checkout tp-04
#   cp -r /chemin/vers/le/labo ./labo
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
    echo "" >&2
    echo "Ce dossier porte les fautes, pas l'application : il se copie dans un" >&2
    echo "clone du socle, au tag tp-04, et le script se lance depuis la racine." >&2
    echo "" >&2
    echo "  git clone https://github.com/DiginamicAcademy/socle-api-reservations.git socle" >&2
    echo "  cd socle" >&2
    echo "  git checkout tp-04" >&2
    echo "  cp -r /chemin/vers/le/labo ./labo" >&2
    echo "  ./labo/verifier.sh" >&2
    exit 2
fi

PYTHON="${LABO_PYTHON:-python3}"
export PYTHONPATH="$RACINE${LABO_DEPS:+:$LABO_DEPS}${PYTHONPATH:+:$PYTHONPATH}"

"$PYTHON" -m pytest -q -p no:randomly -p no:cacheprovider "$LABO/tests/test_labo_tp04.py"
SORTIE=$?

if [ "$SORTIE" -eq 0 ]; then
    echo "Les six familles tiennent : les fautes sont refermees."
else
    echo "Au moins une famille tient encore une faute : la ligne FAILED la nomme." >&2
fi
exit "$SORTIE"
