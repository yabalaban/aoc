let (seed, start, length) = #resource("input/day8.txt").parse {
    line { "Seed: " ident }
    line { "Password start: " int }
    line { "Password length: " int }
}

fn index(i) {
    let k = (isqrt((8 * (i - seed.len()) + 1)) - 1) div 2 // largest n that n * (n + 1) / 2 <= i
    2 * k - (i - seed.len() - k * (k + 1) div 2)
}

let char_at = { seed[repeat($0, index, stop: { (_, _, next) => next < seed.len() })] }
let roffset = { (start - 1 + $0)..(start - 1 + length + $0) }
part 1 = roffset(0).map(char_at) |> text
part 2 = roffset(100000000000000).map(char_at) |> text
