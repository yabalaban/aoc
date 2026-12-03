let interval = pattern { int "-" int; }
let (ranges, ids) = #resource("input/day5.txt").parse {
    section { lines { interval } } section { lines { int } }
}

part 1 = count id in ids where any (lo, hi) in ranges where lo <= id and id <= hi

// Track the rightmost covered ID and the total width of the union.
fn add_range((right, total), (lo, hi)) {
    match right {
        None => (Some(hi), total + hi - lo + 1);
        Some(end) => if hi <= end {
            (right, total)
        } else {
            let start = if lo <= end { end + 1 } else { lo }
            (Some(hi), total + hi - start + 1)
        };
    }
}

let (_, total) = ranges.sort(key: { ((lo, _)) => lo }).fold((None, 0), add_range)
part 2 = total
