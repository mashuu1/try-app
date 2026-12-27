S="$1"; C="$S/act/corpus"; rm -f "$S"/act/lost*.txt
python -X utf8 design/build.py & python -X utf8 "$S/act/why.py" "$S" shot-visualizer.html > "$S/act/why.txt" & wait
if ! head -1 "$S/act/why.txt" | grep -q "onclick\|^ok\|^none"; then echo "Error"; head -3 "$S/act/why.txt" | cut -c1-300; exit 1; fi
g(){ local a=(); for c in "$@"; do [ -f "$C$c.txt" ] && a+=("$C$c.txt"); done; python -X utf8 "$S/act/lost.py" "$S" "${a[@]}"; }
g "" 6 8 10 & g 2 5 9 11 & g 3 4 7 12 & wait; g 13 14 & g 15 16 & g 17 18 & wait
for c in "" 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18; do [ -f "$S/act/lost$c.txt" ] && { tail -1 "$S/act/lost$c.txt" | cut -c1-160; grep -A1 "^X" "$S/act/lost$c.txt" | grep -v '^--'; }; done; true
