#!/bin/sh
# Prérequis : Java (JDK) 11 ou plus récent. « sh lancer.sh clavier » : saisie au clavier.
cd "$(dirname "$0")" || exit 1
javac -encoding UTF-8 -d classes ScannerNextLine.java && java -Dstdout.encoding=UTF-8 -Dfile.encoding=UTF-8 -cp classes ScannerNextLine "$@"
