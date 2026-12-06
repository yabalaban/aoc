let edges = pattern { a=int "-" xs=sep(",") { int } => xs.map { (a, $0) }; }
let connections = #resource("input/day6.txt").parse { lines { edges } }
let manual = graph([], connections.flat_map { $0 })

let lights = manual.vertices()
let corners = lights.filter { manual.neighbors($0).len() == 2 }
let paths = corners.map { bfs($0, manual.neighbors) }
part 1 = lights.find { id => paths.count_distinct_by { $0.distance_to(id)! } == 1 }!

let coordinates = [(1, 47, 30), (2, 29, 59), (3, 56, 35)]
fn targets(target, coordinates) {
    { path =>
        let target_distance = path.distance_to(target)!
        coordinates.map({ ((id, x, y)) =>
            let d = target_distance - path.distance_to(id)!
            (x + y + d, x - y + d)
        })
    }
}
part 2 = paths.map(targets(2026, coordinates)) |> { target =>
    let u = target.find { $0.count_distinct_by { $0[0] } == 1 }![0][0]
    let v = target.find { $0.count_distinct_by { $0[1] } == 1 }![0][1]
    ((u + v) div 2, (u - v) div 2)
}
