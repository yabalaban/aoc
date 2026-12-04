let barcodes = #resource("input/day4.txt").parse { lines { rest } }

fn min_cycle(barcode: Text) -> Int {
    let known = barcode.indices().filter({ barcode[$0] != '?' })

    fn cycles(i, step) {
        let later = cycled(i, next: { $0 + step }, stop: { $0 >= barcode.len() })
        let next_known = later.find { barcode[$0] != '?' }
        barcode[i] == barcode[next_known.unwrap_or(i)]
    }

    cycled(0, next: { $0 + 1 }).find { step =>
        all i in known where cycles(i, step)
    }!
}

part 1 = sum(barcodes.map(min_cycle))
part 2 = min_cycle(barcodes.join(""))