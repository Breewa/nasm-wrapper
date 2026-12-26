#!/bin/bash

nasm="$(which /usr/bin/nasm 2>/dev/null)"
keep="false"
format="empty"
i=0
args=("$@")

if [ -z "$nasm" ]; then
	echo "Error, nasm not found on /usr/bin/"
	exit 1
fi

if [[ -z "${args[i]}" ]]; then
	echo "Error, no parameters set"
	exit 1
fi

if [ "${args[i]}" == "--keep" ]; then
	keep="true"
	(( i+=1 ))
fi

if [[ "${args[i+3]}" != "-o" ]];  then
	echo "Error, invalid flag ${args[i+3]}"
	exit 1
fi

/usr/bin/nasm "${args[i]}" "${args[i+1]}" "${args[i+2]}" -o "${args[i+2]}.o"

if [ "$?" != 0 ]; then
	exit 1
fi

ld "${args[i+2]}.o" -o "${args[i+4]}"
if [ "$keep" != "true" ]; then
	rm "${args[i+2]}.o"
fi
