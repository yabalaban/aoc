type Tile = Wall | Empty
type Room = { recursive: Grid<Char>, mundane: Grid<Tile> }

type Port = alias (Direction, Int)
type Adjacency = alias Map<Port, Map<Port, Int>>
type Routes = { size: Int, edges: Adjacency }

let tile = pattern {
    "#" => Wall;
    "." => Empty;
}

let header = pattern {
    "Room \"" name=ident "\":" => name[0];
    "Room \"" name=int "\":" => "\(name)"[0];
}

let room = pattern {
    name=section { header }
    recursive=section { lines { chars } }
    mundane=section { lines { many { tile } } } =>
        (name, Room { recursive: recursive.grid(), mundane: mundane.grid() });
}

let rooms = #resource("input/day12.txt").parse { many { room } }

let mundane_routes = { grid =>
    let size = grid.width()
    let mid = size div 2
    let doors = [(West, (0, mid)), (North, (mid, 0)),
                 (East, (size - 1, mid)), (South, (mid, size - 1))]
    let neighbors = { pos => grid.neighbor_positions(pos) { $0 == Empty } }
    var edges: Adjacency = {}

    for i in 0..(doors.len() - 1) {
        let (side, pos) = doors[i]
        let paths = bfs(pos, neighbors)
        let a = (side, mid)
        for j in (i + 1)..doors.len() {
            let (other, dest) = doors[j]
            if case Some(cost) = paths.distance_to(dest) {
                let b = (other, mid)
                edges[a, default: {}][b] = cost
                edges[b, default: {}][a] = cost
            }
        }
    }
    Routes { size: size, edges: edges }
}

fn outer_port((x, y), (side, offset), size) {
    let index = match side { West => y; East => y; _ => x; }
    (side, index * size + offset)
}

fn search(grid, routes, start) {
    var queue = [start]
    var head = 0
    var distances = {}
    var exits = {}
    distances[start] = 0

    while head < queue.len() {
        let state = queue[head]
        head += 1
        let (pos, entry) = state
        let cost = distances[state]
        let room = routes[grid[pos]]
        for (exit, distance) in room.edges[entry, default: {}] {
            let (side, offset) = exit
            let next = pos + side.step()
            let total = cost + distance
            if grid.contains_pos(next) {
                let arrival = (next, (side.right().right(), offset))
                let candidate = total + 1
                if arrival in distances and distances[arrival] <= candidate { continue }
                distances[arrival] = candidate
                queue.push(arrival)
            } else {
                let port = outer_port(pos, exit, room.size)
                if not (port in exits) or total < exits[port] { exits[port] = total }
            }
        }
    }
    exits
}

fn compose(grid, routes) {
    let first = routes[grid[(0, 0)]]
    if grid.width() == 1 { return first }

    var edges: Adjacency = {}
    for (pos, name) in grid.enumerate() {
        let room = routes[name]
        for (port, _) in room.edges {
            if grid.contains_pos(pos + port[0].step()) { continue }
            let source = outer_port(pos, port, room.size)
            var exits = search(grid, routes, (pos, port))
            exits.remove(source)
            if exits.len() > 0 { edges[source] = exits }
        }
    }
    Routes { size: grid.width() * first.size, edges: edges }
}

fn map_rooms(build) {
    var routes: Map<Char, Routes> = {}
    for (name, room) in rooms { routes[name] = build(room) }
    routes
}

let mundane = map_rooms { mundane_routes($0.mundane) }

fn resolve(grid, expansions = 0) {
    var routes = mundane
    for _ in 0..expansions {
        let previous = routes
        routes = map_rooms { compose($0.recursive, previous) }
    }
    compose(grid, routes)
}

let shortest_crossing = { routes =>
    collect {
        for case ((West, _), exits) in routes.edges {
            for case ((East, _), cost) in exits { yield cost }
        }
    }.min()
}

part 1 = resolve([['T']].grid(), 9) |> shortest_crossing
