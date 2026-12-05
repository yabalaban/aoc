fn roll(input: List<Int>) -> Int { input.fold(0, { 10 * $0 + $1 }) }
fn unroll(input: Int) -> List<Int> { choose(input, input.unfold( { choose($0, Some(($0 mod 10, $0 div 10)), None) }).reversed(), [0]) }
let numeric_op = { (screen, op) => screen |> roll |> op |> unroll }
let oct = { if $0 == 0 { 0 } else { 10 * oct($0 div 8) + $0 mod 8 } }

let rule = pattern {
    "[" n=int "]"               => { $0.appending(n) };
    "[*" n=int "]"              => { numeric_op($0, { $0 * n }) };
    "[/" n=int "]"              => { numeric_op($0, { $0 div n }) };
    "[" a=int "->" b=int "]"    => { $0.map { choose($0 == a, b, $0) } };
    "[oct]"                     => { numeric_op($0, { oct($0) }) };
    "[bksp]"                    => { $0.drop_last() };
}

let buttons = #resource("input/day5.txt").parse { line { sep(" ") { rule } } }

fn click(values, acc = false, keep = { _ => true }) {
    let next = values.flat_map { value =>
        buttons.map { press => roll(press(unroll(value))) }
    }.filter(keep).to_set();
    choose(acc, values.union(next), next)
}

let max_depth_3 = { (it, _, _) => it == 3 }
part 1 = sum(repeat(set([0]), { click($0) }, stop: max_depth_3))

let value_limiter = { $0 <= 9999 }
let until_no_update = { (_, prev, next) => prev.len() == next.len() }
part 2 = sum(repeat(set([0]), { click($0, true, value_limiter) }, stop: until_no_update))
