#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Relations Tests` {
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

        @Test func `the relations of a tree follow from parent and order`() throws {
            var made = Fixture()
            let c = try made.element("c")
            let d = try made.element("d")
            let b = try made.element("b", [c, d])
            let e = try made.element("e")
            let a = try made.element("a", [b, e])
            try made.forest.append(a, to: made.document)
            let forest = made.forest
            #expect(made.children(a) == [b, e])
            #expect(forest.first(in: a) == b)
            #expect(forest.last(in: a) == e)
            #expect(forest.next(after: b) == e)
            #expect(forest.previous(before: e) == b)
            #expect(forest.next(after: e) == nil)
            #expect(forest.previous(before: b) == nil)
            #expect(forest.first(in: c) == nil)
            #expect(forest.root(of: d) == made.document)
            #expect(forest.root(of: made.document) == made.document)
            #expect(Array(forest.descendants(of: a)) == [b, c, d, e])
            #expect(Array(forest.descendants(of: b)) == [c, d])
            #expect(Array(forest.descendants(of: e)).isEmpty)
            #expect(Array(forest.ancestors(of: d)) == [b, a, made.document])
            #expect(Array(forest.following(b)) == [c, d, e])
            #expect(Array(forest.following(d)) == [e])
            #expect(Array(forest.preceding(e)) == [d, c, b, a, made.document])
            #expect(Array(forest.preceding(made.document)).isEmpty)
        }

        @Test func `a document has no owner and owns the rest`() throws {
            var made = Fixture()
            let a = try made.element()
            #expect(made.forest.owner(of: a) == made.document)
            #expect(made.forest.owner(of: made.document) == nil)
            #expect(made.forest.document(of: made.document) == made.document)
        }

        @Test func `a walk sees the tree as it was when the walk began`() throws {
            var made = Fixture()
            let a = try made.element("a", [try made.element(), try made.element()])
            var seen = 0
            for child in made.forest.children(of: a) {
                made.forest.remove(child)
                seen += 1
            }
            #expect(seen == 2)
            #expect(made.children(a).isEmpty)
        }
    }
#endif
