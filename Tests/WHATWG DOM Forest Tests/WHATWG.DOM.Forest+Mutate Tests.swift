#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Mutate Tests` {
        private struct Fixture {
            var forest = WHATWG.DOM.Forest()
            let document: WHATWG.DOM.Node

            init(_ kind: WHATWG.DOM.Document.Kind = .html) {
                document = forest.create(WHATWG.DOM.Document(kind))
            }

            mutating func element(_ local: String = "a", _ children: [WHATWG.DOM.Node] = []) throws -> WHATWG.DOM.Node {
                let element = try forest.create(element: local, in: document)
                for child in children { try forest.append(child, to: element) }
                return element
            }

            func children(_ node: WHATWG.DOM.Node) -> [WHATWG.DOM.Node] {
                let forward = Array(forest.children(of: node))
                var backward: [WHATWG.DOM.Node] = []
                var current = forest.last(in: node)
                while let node = current {
                    backward.append(node)
                    current = forest.previous(before: node)
                }
                #expect(forward == backward.reversed())
                #expect(forward.allSatisfy { forest.parent(of: $0) == node })
                return forward
            }
        }

        @Test func `insert before puts a node at its place and moves it from its old parent`() throws {
            var made = Fixture()
            let x = try made.element("x")
            let y = try made.element("y")
            let z = try made.element("z")
            let a = try made.element("a", [x, y])
            let b = try made.element("b", [z])
            try made.forest.insert(z, before: y, in: a)
            #expect(made.children(a) == [x, z, y])
            #expect(made.children(b).isEmpty)
            try made.forest.insert(x, before: nil, in: a)
            #expect(made.children(a) == [z, y, x])
        }

        @Test func `a node inserted before itself stays where it is`() throws {
            var made = Fixture()
            let x = try made.element("x")
            let y = try made.element("y")
            let a = try made.element("a", [x, y])
            try made.forest.insert(x, before: x, in: a)
            #expect(made.children(a) == [x, y])
            try made.forest.insert(y, before: y, in: a)
            #expect(made.children(a) == [x, y])
        }

        @Test func `a fragment gives its children and stays empty`() throws {
            var made = Fixture()
            let x = try made.element("x")
            let y = try made.element("y")
            let z = try made.element("z")
            let a = try made.element("a", [z])
            let fragment = made.forest.create(fragmentIn: made.document)
            try made.forest.append(x, to: fragment)
            try made.forest.append(y, to: fragment)
            try made.forest.insert(fragment, before: z, in: a)
            #expect(made.children(a) == [x, y, z])
            #expect(made.children(fragment).isEmpty)
            #expect(made.forest.parent(of: fragment) == nil)
            try made.forest.append(fragment, to: a)
            #expect(made.children(a) == [x, y, z])
        }

        @Test func `replace puts the node where the child was`() throws {
            var made = Fixture()
            let x = try made.element("x")
            let y = try made.element("y")
            let z = try made.element("z")
            let a = try made.element("a", [x, y, z])
            let n = try made.element("n")
            try made.forest.replace(y, with: n, in: a)
            #expect(made.children(a) == [x, n, z])
            #expect(made.forest.parent(of: y) == nil)
            try made.forest.replace(x, with: n, in: a)
            #expect(made.children(a) == [n, z])
            try made.forest.replace(z, with: n, in: a)
            #expect(made.children(a) == [n])
            try made.forest.replace(n, with: n, in: a)
            #expect(made.children(a) == [n])
            let fragment = made.forest.create(fragmentIn: made.document)
            try made.forest.append(x, to: fragment)
            try made.forest.append(y, to: fragment)
            try made.forest.replace(n, with: fragment, in: a)
            #expect(made.children(a) == [x, y])
        }

        @Test func `remove takes a child from its parent only`() throws {
            var made = Fixture()
            let x = try made.element("x")
            let y = try made.element("y")
            let a = try made.element("a", [x, y])
            #expect(throws: WHATWG.DOM.Error.notFound) { try made.forest.remove(a, from: x) }
            try made.forest.remove(x, from: a)
            #expect(made.children(a) == [y])
            #expect(made.forest.next(after: x) == nil)
            #expect(throws: WHATWG.DOM.Error.notFound) { try made.forest.remove(x, from: a) }
            made.forest.remove(x)
            made.forest.remove(y)
            #expect(made.children(a).isEmpty)
        }

        @Test func `adoption moves a whole subtree and keeps the identity of each node`() throws {
            var made = Fixture()
            let x = try made.element("x")
            let a = try made.element("a", [x])
            let parent = try made.element("p", [a])
            let other = made.forest.create(WHATWG.DOM.Document(.html))
            try made.forest.adopt(a, into: other)
            #expect(made.forest.parent(of: a) == nil)
            #expect(made.children(parent).isEmpty)
            #expect(made.children(a) == [x])
            #expect(made.forest.document(of: a) == other)
            #expect(made.forest.document(of: x) == other)
            #expect(throws: WHATWG.DOM.Error.notSupported) { try made.forest.adopt(other, into: made.document) }
            try made.forest.append(a, to: parent)
            #expect(made.forest.document(of: x) == made.document)
            let fragment = made.forest.create(fragmentIn: other)
            try made.forest.append(a, to: fragment)
            try made.forest.append(fragment, to: parent)
            #expect(made.forest.document(of: x) == made.document)
            #expect(made.forest.document(of: fragment) == other)
        }
    }
#endif
