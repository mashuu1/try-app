# Tests for the storyboard drawing

Sentences and tools used to check that a drawing follows the words. Run them from the folder that holds `iphone-design.html`, with `S` set to the full path of this folder:

    S="$PWD/design/tests"
    bash "$S/act/round.sh" "$S" - "" 6 290   # builds the page, then counts the words that are not drawn in all lists
    bash "$S/act/deep.sh" "$S"               # hidden drawings and crash test
    python -X utf8 "$S/act/said.py" "$S"     # reads every line of “How to film it”
    python -X utf8 "$S/act/plural.py" "$S"   # the same action by one person and by two
    python -X utf8 "$S/act/link.py" "$S"     # shared links
    python -X utf8 "$S/act/fuzz.py" "$S"     # random sentences
    python -X utf8 "$S/act/advise.py" "$S" 0 # suggestions, parts 0 to 8

- `act/corpus*.txt`: 23 lists, 2391 sentences. Start a new round with a new list, `corpus24.txt`, and add its number in `round.sh`.
- `act/boards*.txt`: whole storyboards for the suggestions.
- `quick`, `fix9`, `calmwave`, `review`: tests of the screens.

The tools open hidden windows of Microsoft Edge or Google Chrome, never more than three at once. They have only been used on Windows so far. The picture sheets need `pip install pillow`.

## Tests for the iPhone's copy of the rules

    python -X utf8 design/tests/iphone/same.py "$S" 0 2      # every sentence: design against iPhone numbers, dot by dot (then 1 2)
    python -X utf8 design/tests/iphone/smart.py "$S"         # what Apple Intelligence may decide
    python -X utf8 design/tests/iphone/speed.py "$S" slow    # milliseconds for each question and drawing
    python -X utf8 design/tests/iphone/expected.py "$S"      # writes the app's Tests/expected.json for the tests on GitHub's Macs
