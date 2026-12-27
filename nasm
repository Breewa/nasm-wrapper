#!/bin/bash

nasm="$(which /usr/bin/nasm 2>/dev/null)"
ld="$(which ld)"
i=0
args=("$@")
argumentos=()
object=""
output=""
keep=false

if [ -z "$nasm" ]; then
	echo "Nasm not found in /usr/bin folder"
	exit 1
fi

if [ -z "$ld" ]; then
	echo "ld linker not found"
	exit 1
fi

if [ -z "$args" ]; then
	echo "Arguments not specified"
	echo "type 'nasm --help' for details of how to use this script"
	exit 1
fi

if [ "$1" == '--keep' ]; then
	keep=true
	(( i+=1 ))
fi

if [ "$1" == '--help' ]; then
	echo "This is a small script to help assembling faster"
	echo "The correct format to use this script is: 'nasm -f <file type> <file name> -o <output file name>"
	echo "This program automatically deletes the object file"
	echo "If you want to keep the object file add '--keep' flag either at the end or start of the arguments"
	echo "This program also automatically links the object file"
	echo "By exporting a shell variable called NASM_MAIN you can set any name you want to use it as main label instead of _start"
	exit 0
fi

while [[ "${args[i]}" != '-o' ]]; do
	argumentos+=("${args[i]}")

	if [[ "${args[i]}" != '-o' && -z "${args[i+1]}" ]]; then
		echo "Error, file output not specified"
		exit 1
	fi

	(( i+=1 ))
done

if [[ "${args[i]}" == '-o' && -z "${args[i+1]}" ]]; then
	echo "Error, output file name not specified"
	exit 1
fi

output="${args[i+1]}"
object="${args[i-1]}.o"

while [[ ! -z "${args[i]}" ]]; do

	if [[ "${args[i]}" == '--keep' && "$keep" == "true" ]]; then
		echo "Error, --keep flag specified multiple times"
		exit 1
	fi

	(( i+=1 ))
done

if [[ "${args[i-1]}" == '--keep' ]]; then
	keep=true
fi

/usr/bin/nasm "${argumentos[@]}" -o "$object"
status=$?

if [ "$status" != 0 ]; then
	if [ "$keep" == "false" ]; then

		if [ -e "$object" ]; then
			rm "$object"
		fi
	fi
	exit $status
fi

if [ ! -z "$NASM_MAIN" ]; then
	ld -e "$NASM_MAIN" "$object" -o  "$output"
	status=$?

	if [ $status != 0 ]; then

		if [ "$keep" == "false" ]; then

			if [ -e "$object" ]; then
				rm "$object"
			fi
		fi
		exit $status
	fi

	if [ "$keep" == "false" ]; then

		if [ -e "$object" ]; then
			rm "$object"
		fi
	fi
	exit 0
fi

ld "$object" -o "$output"
status=$?

if [ "$status" != 0 ]; then
	if [ "$keep" == "false" ]; then
		rm "$object"
	fi
	exit $status
fi

if [ "$keep" == "false" ]; then
	rm "$object"
fi
