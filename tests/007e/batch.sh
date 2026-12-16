cd "/c/Game Dev/Order of the Od"
G=/c/Tools/Godot_v4.8-stable_win64_console.exe
run(){ name=$1; shift; out=$(timeout 900 $G "$@" 2>&1); code=$?; echo "== $name $code"; echo "$out" | grep -E "PASS|FAIL|SCRIPT ERROR|Parse Error" | head -6; }
run import --headless --path . --import
for t in order progression keeps mastery007b roots curios explore navigation loops route walk seeds; do run $t --headless --path . -s tests/$t.gd; done
for t in kits007b kits007c kits007d tree007d build007e fit play look007e; do run $t --path . -s tests/$t.gd; done
run art --path . -s tests/art.gd -- check
echo BATCH DONE
