type Tile = Path | Crystal | RobotStart | Shelter

let tile = pattern {
    "." => Path;
    "#" => Crystal;
    "@" => RobotStart;
    "S" => Shelter;
}

let regions = #resource("input/day10.txt").parse {
    sections { lines { many { tile } } }
}.map { $0.grid() }

fn shortest(routes, used) {
    let robot = used.len()
    if robot == routes.len() { return 0 }
    routes[robot].select {
        (shelter, distance) where not (shelter in used) =>
            distance + shortest(routes, used.appending(shelter))
    }.min()
}

let score = { grid => 
    let neighbors = { pos => grid.neighbor_positions(pos) { $0 != Crystal } }
    let shelters = grid.positions { $0 == Shelter }
    let routes = grid.positions { $0 == RobotStart }.map { robot =>
        let paths = bfs(robot, neighbors)
        shelters.filter_map { shelter =>
            paths.distance_to(shelter).map { distance => (shelter, distance) }
        }
    }
    shortest(routes, [])
}

part 1 = regions.map(score).fold(1, { $0 * $1 })
