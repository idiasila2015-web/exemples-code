#!/bin/sh
# Prérequis : Java (JDK) 11 ou plus récent.
cd "$(dirname "$0")" || exit 1
javac -encoding UTF-8 -d classes ComparerChaines.java && java -Dstdout.encoding=UTF-8 -Dfile.encoding=UTF-8 -cp classes ComparerChaines
