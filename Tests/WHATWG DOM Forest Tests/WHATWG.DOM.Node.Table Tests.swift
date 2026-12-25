#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Node.Table Tests` {
        private func nodes(_ count: Int) -> [WHATWG.DOM.Node] {
            var forest = WHATWG.DOM.Forest()
            return (0..<count).map { _ in forest.create(WHATWG.DOM.Document()) }
        }

        @Test func `a table holds a value for each node it was given one for`() {
            let nodes = nodes(5)
            var table = WHATWG.DOM.Node.Table<String>()
            #expect(table.isEmpty)
            table[nodes[3]] = "d"
            table[nodes[1]] = "b"
            #expect(nodes.map { table[$0] } == [nil, "b", nil, "d", nil])
            #expect(table.count == 2)
        }

        @Test func `a value is changed in place and taken away with nil`() {
            let nodes = nodes(3)
            var table = WHATWG.DOM.Node.Table<[Int]>()
            table[nodes[2]] = [1]
            table[nodes[2]]?.append(2)
            #expect(table[nodes[2]] == [1, 2])
            #expect(table.count == 1)
            table[nodes[2]] = nil
            table[nodes[0]] = nil
            #expect(table[nodes[2]] == nil)
            #expect(table.isEmpty)
        }

        @Test func `tables are equal by the values they hold, not by the places they keep`() {
            let nodes = nodes(4)
            var one = WHATWG.DOM.Node.Table<Int>()
            var other = WHATWG.DOM.Node.Table<Int>()
            one[nodes[1]] = 1
            other[nodes[3]] = 3
            other[nodes[1]] = 1
            #expect(one != other)
            other[nodes[3]] = nil
            #expect(one == other)
            #expect(Set([one, other]).count == 1)
            other[nodes[1]] = 2
            #expect(one != other)
        }
    }
#endif
