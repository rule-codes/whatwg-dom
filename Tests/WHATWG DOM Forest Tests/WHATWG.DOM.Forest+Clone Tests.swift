#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Clone Tests` {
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

        @Test func `a shallow clone copies the node and its attributes and nothing below`() throws {
            var made = Fixture()
            let a = try made.element("a", [try made.element("b")])
            try made.forest.set("x", to: "1", of: a)
            let copy = made.forest.clone(a)
            #expect(copy != a)
            #expect(made.children(copy).isEmpty)
            #expect(made.forest.attribute("x", of: copy) == "1")
            try made.forest.set("x", to: "2", of: copy)
            #expect(made.forest.attribute("x", of: a) == "1")
            #expect(made.forest.parent(of: copy) == nil)
            #expect(made.forest.document(of: copy) == made.document)
        }

        @Test func `a deep clone has the same shape and new nodes`() throws {
            var made = Fixture()
            let t = made.forest.create(text: "t", in: made.document)
            let c = try made.element("c", [t])
            let b = try made.element("b", [c, try made.element("d")])
            let a = try made.element("a", [b, try made.element("e")])
            _ = try made.element("p", [a, try made.element("z")])
            let copy = made.forest.clone(a, subtree: .included)
            let originals = Array(made.forest.descendants(of: a))
            let copies = Array(made.forest.descendants(of: copy))
            #expect(copies.count == 5)
            #expect(Set(copies).isDisjoint(with: originals))
            #expect(made.forest.text(of: copy) == "t")
            #expect(made.children(copy).count == 2)
            for (original, copy) in zip(originals, copies) {
                #expect(made.children(original).count == made.children(copy).count)
            }
        }

        @Test func `the clone of a document is the document of its own nodes`() throws {
            var made = Fixture()
            let html = try made.element("html", [try made.element("body")])
            try made.forest.append(html, to: made.document)
            made.forest.set(.quirks, of: made.document)
            let copy = made.forest.clone(made.document, subtree: .included)
            #expect(made.forest.document(of: copy) == copy)
            #expect(made.forest.descendants(of: copy).allSatisfy { made.forest.document(of: $0) == copy })
            guard case .document(let properties) = made.forest[copy] else {
                Issue.record("the clone is no document")
                return
            }
            #expect(properties.kind == .html)
            #expect(properties.mode == .quirks)
        }

        @Test func `a node is imported into another document and from another forest`() throws {
            var made = Fixture()
            let a = try made.element("a", [try made.element("b")])
            let other = made.forest.create(WHATWG.DOM.Document())
            let near = try made.forest.clone(a, subtree: .included, into: other)
            #expect(made.forest.document(of: near) == other)
            #expect(made.children(near).allSatisfy { made.forest.document(of: $0) == other })
            #expect(throws: WHATWG.DOM.Error.notSupported) { try made.forest.clone(other, into: made.document) }

            var forest = WHATWG.DOM.Forest()
            let document = forest.create(WHATWG.DOM.Document())
            let far = try forest.clone(a, of: made.forest, subtree: .included, into: document)
            #expect(forest.children(of: far).allSatisfy { forest.document(of: $0) == document })
            #expect(Array(forest.descendants(of: far)).count == 1)
            #expect(throws: WHATWG.DOM.Error.notSupported) {
                try forest.clone(made.document, of: made.forest, into: document)
            }
        }

        @Test func `a tree of great depth is walked, cloned, moved and freed`() throws {
            let depth = 100_000
            var made = Fixture()
            let top = try made.element()
            var bottom = top
            for _ in 1..<depth {
                let next = try made.element()
                try made.forest.append(next, to: bottom)
                bottom = next
            }
            let text = made.forest.create(text: "deep", in: made.document)
            try made.forest.append(text, to: bottom)
            #expect(made.forest.descendants(of: top).reduce(0) { count, _ in count + 1 } == depth)
            #expect(made.forest.preceding(text).reduce(0) { count, _ in count + 1 } == depth)
            #expect(made.forest.root(of: text) == top)
            #expect(made.forest.text(of: top) == "deep")
            made.forest.normalize(top)
            let copy = made.forest.clone(top, subtree: .included)
            #expect(made.forest.text(of: copy) == "deep")
            let other = made.forest.create(WHATWG.DOM.Document())
            try made.forest.adopt(top, into: other)
            #expect(made.forest.document(of: text) == other)
            made.forest = WHATWG.DOM.Forest()
        }
    }
#endif
