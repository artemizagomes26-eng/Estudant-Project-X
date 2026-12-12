#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

{
	printf -- '-- Estudant Project X v%s\n' "$(cat VERSION)"
	cat shim.lua
	printf '\n'
	grep -vx 'return Speed_Library' SpeedUI.lua
	printf '\n'
	cat hub/main.lua
	printf '\n'
	cat games/deadrails.lua
	printf '\n'
	cat hub/tail.lua
} > EstudantX.lua

printf 'Gerado EstudantX.lua (%s linhas)\n' "$(wc -l < EstudantX.lua)"
