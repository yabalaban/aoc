let ids = #resource("input/day1.txt").parse { lines { int } }

let counts = counter(ids)
let multiply = { (acc, (id, _)) => acc * id }
part 1 = counts.most_common(3).fold(1, multiply)
part 2 = counts.least_common(3).fold(1, multiply)
