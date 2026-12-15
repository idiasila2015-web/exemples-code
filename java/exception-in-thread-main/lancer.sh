#!/bin/sh
# Prérequis : Java (JDK) 11 ou plus récent. « sh lancer.sh plante » : montre un vrai plantage.
cd "$(dirname "$0")" || exit 1
javac -g -encoding UTF-8 -d classes TraceErreurs.java && java -Dstdout.encoding=UTF-8 -Dfile.encoding=UTF-8 -cp classes TraceErreurs "$@"
