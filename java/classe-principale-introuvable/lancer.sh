#!/bin/sh
# Prérequis : un JDK 17 ou plus récent.
cd "$(dirname "$0")" || exit 1
javac -encoding UTF-8 -d classes ClassePrincipale.java && java -Dstdout.encoding=UTF-8 -Dfile.encoding=UTF-8 -cp classes ClassePrincipale
