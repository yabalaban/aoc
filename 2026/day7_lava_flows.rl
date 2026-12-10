var lookup = {}
let locations = pattern { 
    loc=ident " is at " x=int "," y=int => { lookup[loc] = { (x, y) } };
    dest=ident " is " x=int "," y=int " from " orig=ident => { lookup[dest] = { let (ox, oy) = lookup[orig](); (ox + x, oy + y) } };
    dest=ident " is between " lhs=ident " and " rhs=ident => { lookup[dest] = { let (lx, ly) = lookup[lhs](); let (rx, ry) = lookup[rhs](); ((lx + rx) div 2, (ly + ry) div 2) } };
}

#resource("input/day7.txt").parse { lines { locations } }.map { $0() }
part 1 = lookup["SHOVEL"]()