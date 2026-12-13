type Operation = Add(Int) | Reflect(Int)
type Guard = Always | Less(Int) | Greater(Int)

let operation = pattern {
    "acc = acc + " x=int => Add(x);
    "acc = " x=int " - acc" => Reflect(x);
}

let guard = pattern {
    " if acc < " y=int => Less(y);
    " if acc > " y=int => Greater(y);
}

let instruction = pattern {
    op=operation test=guard => (op, test);
    op=operation => (op, Always);
}

let program = #resource("input/day11.txt").parse { lines { instruction } }

let step = { (acc, (op, test)) =>
    let run = match test {
        Always => true;
        Less(y) => acc < y;
        Greater(y) => acc > y;
    }
    if run {
        match op {
            Add(x) => acc + x;
            Reflect(x) => x - acc;
        }
    } else { acc }
}

fn interpret(initial: Map<Text, Int>, program) {
    var state = initial
    state["acc"] = program.fold(initial["acc"], step)
    state
}

var initial = {}
initial["acc"] = 2026
part 1 = interpret(initial, program)["acc"]

let inverse = match {
    Add(x) => Add(-x);
    Reflect(x) => Reflect(x);
}

let invert = { program =>
    program.reversed().map { ((op, test)) => (inverse(op), test) }
}

fn transform(ranges, op) {
    match op {
        Add(x) => ranges.map { ((lo, hi)) => (lo + x, hi + x) };
        Reflect(x) => ranges.reversed().map { ((lo, hi)) => (x - hi, x - lo) };
    }
}

fn combine(lower, upper, cut) {
    var ranges = []
    for (lo, hi) in lower {
        if lo >= cut { break }
        ranges.push((lo, if hi < cut { hi } else { cut - 1 }))
    }

    for (lo, hi) in upper {
        if hi < cut { continue }
        let start = if lo < cut { cut } else { lo }
        let last = ranges.len() - 1
        if last >= 0 and ranges[last][1] + 1 == start {
            ranges[last] = (ranges[last][0], hi)
        } else {
            ranges.push((start, hi))
        }
    }
    ranges
}

let undo = { (ranges, (op, test)) =>
    let taken = transform(ranges, op)
    match test {
        Always => taken;
        Less(y) => combine(taken, ranges, y);
        Greater(y) => combine(ranges, taken, y + 1);
    }
}

fn count_starting_values(target, program) {
    let ranges = program.fold([(target, target)], undo)
    ranges.map { ((lo, hi)) => hi - lo + 1 } |> sum
}

part 2 = program |> invert |> { count_starting_values(2026, $0) }
