type Tile = Tree | Ground
let tile = pattern {
    "#" => Tree;
    "." => Ground;
}

let maze = #resource("input/day3.txt").parse { lines { many { tile } } }.grid()
let trees = maze.enumerate { tile => tile == Tree }.map { ((pos, _)) => pos }
let forest = trees.to_set()

fn is_square((x, y), (u, v)) {
    if u <= x { return false }
    let offset = (y - v, u - x)
    (x, y) + offset in forest and (u, v) + offset in forest
}

fn squares(rotations: Bool) {
    let row = match { (_, y) => y; }
    let candidates = if rotations { trees.pairs() } else { trees.pairs(by: row) }
    count (a, b) in candidates where is_square(a, b)
}

part 1 = squares(rotations: false)
part 2 = squares(rotations: true)
