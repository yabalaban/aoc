let step = pattern {
    "r" => 6; "o" => 1; "y" => 2; "g" => 3; "b" => 4; "v" => 5;
}
let program = #resource("input/day2.txt").parse { line { many { step } } }
let mod1 = { (a, b) => if a > 0 { a } else { a + b } }
let acc = { (n, dest) => n + mod1(dest - n % 6, 6) }
part 1 = program.fold(0, acc)
part 2 = program.sort().reversed().fold(0, acc)
