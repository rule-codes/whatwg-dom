#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Text Tests` {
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

        @Test func `text content is the text below, without comments and instructions`() throws {
            var made = Fixture(.xml)
            let document = made.document
            let parts = [
                made.forest.create(text: "a", in: document),
                made.forest.create(comment: "no", in: document),
                try made.forest.create(section: "b", in: document),
                made.forest.create(try WHATWG.DOM.Instruction("p", "no"), in: document),
                try made.element("x", [made.forest.create(text: "c", in: document)]),
            ]
            let a = try made.element("a", parts)
            let doctype = made.forest.create(try WHATWG.DOM.Doctype("html"), in: document)
            #expect(made.forest.text(of: a) == "abc")
            #expect(parts.map { made.forest.text(of: $0) } == ["a", "no", "b", "no", "c"])
            #expect(made.forest.text(of: document) == nil)
            #expect(made.forest.text(of: doctype) == nil)
        }

        @Test func `text content set on an element replaces its children by one text`() throws {
            var made = Fixture()
            let old = try made.element("b")
            let a = try made.element("a", [old, try made.element("c")])
            made.forest.set(text: "new", of: a)
            #expect(made.children(a).count == 1)
            #expect(made.forest.text(of: a) == "new")
            #expect(made.forest.parent(of: old) == nil)
            made.forest.set(text: "", of: a)
            #expect(made.children(a).isEmpty)
        }

        @Test func `text content set on character data is its data, and on a document nothing`() throws {
            var made = Fixture(.xml)
            let document = made.document
            try made.forest.append(try made.element(), to: document)
            let nodes = [
                made.forest.create(text: "", in: document),
                try made.forest.create(section: "", in: document),
                made.forest.create(comment: "", in: document),
                made.forest.create(try WHATWG.DOM.Instruction("p"), in: document),
            ]
            for node in nodes {
                made.forest.set(text: "x", of: node)
                #expect(made.forest.text(of: node) == "x")
            }
            made.forest.set(text: "x", of: document)
            #expect(made.children(document).count == 1)
        }

        @Test func `normalize joins the text of descendants into the first and leaves the rest of the forest`() throws {
            var made = Fixture()
            let t = ["1", "2", "3", "4"].map { made.forest.create(text: $0, in: made.document) }
            let fragment = made.forest.create(fragmentIn: made.document)
            try made.forest.append(t[0], to: fragment)
            try made.forest.append(t[1], to: fragment)
            let x = try made.element("x", [t[2], t[3]])
            try made.forest.append(x, to: fragment)
            made.forest.normalize(made.document)
            #expect(made.children(fragment).count == 3)
            made.forest.normalize(fragment)
            #expect(made.children(fragment) == [t[0], x])
            #expect(made.children(x) == [t[2]])
            #expect(t.map { made.forest.text(of: $0) } == ["12", "2", "34", "4"])
        }

        @Test(arguments: [
            (["", "a", ""], [1]), (["", ""], []), (["a", "", "b"], [0]), (["", "", "a", "b"], [2]),
        ])
        func `normalize removes empty text`(data: [String], kept: [Int]) throws {
            var made = Fixture()
            let texts = data.map { made.forest.create(text: $0, in: made.document) }
            let a = try made.element("a", texts)
            made.forest.normalize(a)
            #expect(made.children(a) == kept.map { texts[$0] })
            #expect(made.forest.text(of: a) == data.joined())
        }

        @Test func `normalize does not join across another node, a CDATA section included`() throws {
            var made = Fixture(.xml)
            let document = made.document
            let nodes = [
                made.forest.create(text: "a", in: document),
                made.forest.create(try WHATWG.DOM.Instruction("pi"), in: document),
                made.forest.create(text: "b", in: document),
                try made.forest.create(section: "", in: document),
                made.forest.create(text: "c", in: document),
                made.forest.create(comment: "", in: document),
                made.forest.create(text: "d", in: document),
                try made.element("el"),
                made.forest.create(text: "e", in: document),
            ]
            let div = try made.element("div", nodes)
            made.forest.normalize(div)
            #expect(made.children(div) == nodes)
        }
    }
#endif
