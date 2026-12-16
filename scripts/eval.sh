#!/usr/bin/env bash
# Runs `claude plugin eval` on the ellaworx plugin with its evals.
#
# The evals live in evals/ellaworx, outside the plugin folder, so they are not
# part of what the plugin directory reviews. `claude plugin eval` only reads
# evals from inside a plugin, so this script runs a temporary copy of the plugin
# with the evals added, copies the results back to evals/ellaworx/results/ and
# deletes the copy on exit. Arguments go to `claude plugin eval`.
#
#   scripts/eval.sh --case integrate-typescript --ablation none --allow-tools Bash Write Edit
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
copy="$(mktemp -d)"
trap 'rm -rf "$copy"' EXIT

cp -R "$root/plugins/ellaworx" "$copy/ellaworx"
cp -R "$root/evals/ellaworx" "$copy/ellaworx/evals"
rm -rf "$copy/ellaworx/evals/results"

status=0
claude plugin eval "$copy/ellaworx" "$@" || status=$?

if [ -d "$copy/ellaworx/evals/results" ]; then
	mkdir -p "$root/evals/ellaworx/results"
	cp -R "$copy/ellaworx/evals/results/." "$root/evals/ellaworx/results/"
	echo "Results copied to evals/ellaworx/results/" >&2
fi
exit "$status"
