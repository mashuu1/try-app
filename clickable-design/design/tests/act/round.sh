# Follow every round with deep.sh S (hidden things + crash test).
# round.sh S patch sheet cols width : patch, build + start-up check, then (never more than 3 windows at once: memory is the limit) all lists, picture sheets + hidden things, crash test.
S="$1";P="$PWD/iphone-design.html";R="$S/act/run";mkdir -p "$R"
[ "$2" = - ] || python -X utf8 "$S/act/$2.py" || exit 1
rm -f "$S"/act/lost*.txt
python -X utf8 design/build.py >/dev/null & python -X utf8 "$S/act/why.py" "$S" shot-visualizer.html > "$S/act/why.txt" & wait
head -1 "$S/act/why.txt" | grep -q "onclick\|^ok\|^none" || { echo Error; head -3 "$S/act/why.txt" | cut -c1-300; exit 1; }
C="$S/act/corpus";g(){ local a=(); for c in "$@"; do [ -f "$C$c.txt" ] && a+=("$C$c.txt"); done; python -X utf8 "$S/act/lost.py" "$S" "${a[@]}"; }
(g "" 6 8 10 2 5 9 11 19 20 21) & (g 3 4 7 12 13 14 15 16 17 18 22 23) &
(for t in $3; do python -X utf8 "$S/act/lst.py" "$S/act/$t.txt" | python -X utf8 "$S/act/sheet.py" "$S" "$S/act/$t.png" $4 $5 1.7778 "$P" >/dev/null; done) & wait
for c in "" $(seq 2 23); do [ -f "$C$c.txt" ] && { [ -f "$S/act/lost$c.txt" ] && tail -1 "$S/act/lost$c.txt" || echo "LIST $c DID NOT RUN"; }; done | tee "$S/act/all.txt" | awk '/fully/{a+=$1;b+=$3;printf "%s/%s ",$1,$3;next}{print}END{print "= "a"/"b}'
