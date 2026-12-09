type Tile = Obstruction | Damaged | Trace(Direction, Direction)

let tile = pattern {
    "#" => Obstruction;
    "." => Damaged;
    "|" => Trace(North, South);
    "-" => Trace(West, East);
    "F" => Trace(South, East);
    "7" => Trace(South, West);
    "L" => Trace(North, East);
    "J" => Trace(North, West);
}
let cost = match {
    Trace(North, South) => 2;
    Trace(West, East) => 3;
    Trace(South, East) => 5;
    Trace(South, West) => 7;
    Trace(North, East) => 11;
    Trace(North, West) => 13;
    _ => 0;
}

let rules = match {
    (n, e, s, w) => {
        let shape = { allow_damaged =>
            let connects = match {
                (Some(Trace(a, b)), toward) => a == toward or b == toward;
                (Some(Damaged), _) => allow_damaged;
                _ => false;
            }
            match (connects((n, South)), connects((e, West)), connects((s, North)), connects((w, East))) {
                (true, false, true, false) => Trace(North, South);
                (false, true, false, true) => Trace(West, East);
                (false, true, true, false) => Trace(South, East);
                (false, false, true, true) => Trace(South, West);
                (true, true, false, false) => Trace(North, East);
                (true, false, false, true) => Trace(North, West);
                _ => Damaged;
            }
        }
        match shape(false) { Damaged => shape(true); trace => trace; }
    };
}

let board = #resource("input/day9.txt").parse { lines { many { tile } } }.grid()

let damaged = { $0.positions { $0 == Damaged } }
let stable = { (_, old, new) => old.len() == new.len() }
let deduce = { 
    var grid = $0
    repeat(damaged(grid), { 
        $0.filter { pos => let tile = rules(grid.neighbors4(pos))
            if tile != Damaged { grid[pos] = tile }
            tile == Damaged
        } 
    }, stop: stable); 
    grid 
}
let msec = { 
    $0.enumerate().fold(0, { (total, ((x, y), tile)) => total + cost(tile) * (1 + y + 1000 * x)}) 
}

part 1 = board |> deduce |> msec

let trace_cells = board.positions { $0 != Obstruction }

fn at_most_one_loop(grid, start) {
    expect Trace(first, _) = grid[start]
    var dir = first
    var pos = start + dir.step()
    var length = 1
    while case Some(Trace(a, b)) = grid.lookup(pos) {
        let back = dir.right().right()
        if a != back and b != back { return false }
        if pos == start { return length == trace_cells.len() }
        dir = if a == back { b } else { a }
        pos += dir.step()
        length += 1
    }
    grid.lookup(pos) == Some(Damaged)
}

fn fill(grid, pending) {
    if pending.len() == 0 {
        if at_most_one_loop(grid, trace_cells[0]) { 
            return Some(grid) 
        } else {
            return None
        }
    }

    var board = grid
    var todo = pending
    while todo.len() > 0 {
        let pos = todo.pop_last()
        let (n, e, s, w) = board.neighbors4(pos)
        let neighbors = [(North, South, n), (East, West, e), (South, North, s), (West, East, w)]
        for case (dir, _, Some(Damaged)) in neighbors { todo.push(pos + dir.step()) }

        let shapes = [(North, South), (West, East), (South, East),
                      (South, West), (North, East), (North, West)]
        var candidates = shapes.filter { ((a, b)) =>
            all (dir, back, cell) in neighbors where match cell {
                Some(Damaged) => true;
                Some(Trace(x, y)) => (dir == a or dir == b) == (back == x or back == y);
                _ => dir != a and dir != b;
            }
        }
        if candidates.len() == 0 { return None }

        while candidates.len() > 1 {
            let (a, b) = candidates.pop_last()
            if case Some(done) = fill(board.updated(pos, Trace(a, b)), todo) { return Some(done) }
        }
        let (a, b) = candidates.pop_last()
        board[pos] = Trace(a, b)
        if case (Trace(_, _), Trace(_, _)) = (board[pos + a.step()], board[pos + b.step()]) {
            if not at_most_one_loop(board, pos) { return None }
        }
    }
    Some(board)
}

let reduced = board |> deduce
part 2 = fill(reduced, damaged(reduced))! |> msec
