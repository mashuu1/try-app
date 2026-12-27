# deep.sh S : the hidden-things check, then the crash test, on a copy of the page as it is now.
S="$1";D="$S/act/run/deep";mkdir -p "$D";cp iphone-design.html "$D/";cd "$D" || exit 1
python -X utf8 "$S/act/seen.py" "$S" | cut -c1-110 | grep -v "^0\|^13"; python -X utf8 "$S/act/crash.py" "$S" | cut -c1-260 | grep -v "Cut to black"
