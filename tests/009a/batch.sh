cd "/c/Game Dev/Order of the Od"
G=/c/Tools/Godot_v4.8-stable_win64_console.exe
run(){ name=$1; shift; out=$(timeout 600 $G "$@" 2>&1); code=$?; echo "== $name $code"; echo "$out" | grep -E "PASS|FAIL|^ERROR|SCRIPT ERROR|Parse Error" | head -8; }
for t in order progression keeps mastery007b roots curios explore navigation loops route walk seeds runs; do run $t --headless --path . -s tests/$t.gd; done
for t in kits007b kits007c kits007d tree007d build007e fit play; do run $t --path . -s tests/$t.gd; done
run p008 --headless --path . -s tests/008/test.gd
run art --path . -s tests/art.gd -- check
for t in world pause sheets; do flags=""; [ $t != pause ] && flags=--headless; run 009a-$t $flags --path . -s tests/009a/$t.gd; done
run 009b --headless --path . -s tests/009b/test.gd
run 009c --headless --path . -s tests/009c/test.gd
echo BATCH DONE
