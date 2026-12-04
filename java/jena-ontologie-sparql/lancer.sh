#!/bin/sh
# Lance l'exemple SANS Maven (Linux / macOS). Prérequis : Java 21+ et Apache Jena 6 décompressé.
JENA_HOME="${JENA_HOME:-$HOME/apache-jena-6.3.0}"
mkdir -p classes
javac -proc:none -encoding UTF-8 -cp "$JENA_HOME/lib/*" -d classes src/main/java/exemple/PremierPasJena.java &&
java -cp "classes:$JENA_HOME/lib/*" exemple.PremierPasJena "$@"
